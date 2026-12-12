import {
  Injectable,
  Logger,
  NotFoundException,
  BadRequestException,
  ForbiddenException,
  HttpException,
  HttpStatus,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { In, Repository } from 'typeorm';
import { Notification, NotificationStatus, NotificationType } from './entities/notification.entity';
import { CreateNotificationDto } from './dto/create-notification.dto';
import { User, UserRole } from '../users/entities/user.entity';
import { ContactUnlock } from '../offers/entities/contact-unlock.entity';
import { AccessoryRequest, RequestStatus } from '../requests/entities/accessory-request.entity';
import { Offer, OfferStatus } from '../offers/entities/offer.entity';
import { FcmService } from './fcm.service';
import { displayName, requestRef } from './notification-text';

/** Links a notice to what it is about, so a tap can open it. Extra keys travel in the push data only. */
export type NotifyData = { requestId?: string; offerId?: string; [key: string]: unknown };

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);

  constructor(
    @InjectRepository(Notification)
    private readonly notificationsRepository: Repository<Notification>,
    @InjectRepository(User)
    private readonly usersRepository: Repository<User>,
    @InjectRepository(AccessoryRequest)
    private readonly requestsRepository: Repository<AccessoryRequest>,
    @InjectRepository(Offer)
    private readonly offersRepository: Repository<Offer>,
    @InjectRepository(ContactUnlock)
    private readonly unlocksRepository: Repository<ContactUnlock>,
    private readonly fcmService: FcmService,
  ) {}

  // Delivery ---------------------------------------------------------------------------------

  /**
   * The one way to tell a user something: a notice in their list + a push on their phone.
   * Never throws: a failed notice must never fail the action that caused it.
   */
  async notify(
    userId: string,
    type: NotificationType,
    title: string,
    body: string,
    data: NotifyData = {},
  ): Promise<Notification | null> {
    try {
      const user = await this.usersRepository.findOne({ where: { id: userId } });
      if (!user) return null;
      const saved = await this.notificationsRepository.save(
        this.notificationsRepository.create({
          sender: user,
          receiver: user,
          type,
          title,
          message: body,
          requestId: data.requestId,
          offerId: data.offerId,
          status: NotificationStatus.ACCEPTED,
        }),
      );
      await this.push(user, title, body, { ...data, notifId: saved.id, type });
      return saved;
    } catch (e) {
      this.logger.error(`Notice "${type}" to ${userId} failed`, e as Error);
      return null;
    }
  }

  /** Same notice to several users at once (duplicates and empty ids ignored). Returns how many. */
  async notifyMany(
    userIds: (string | null | undefined)[],
    type: NotificationType,
    title: string,
    body: string,
    data: NotifyData = {},
  ): Promise<number> {
    const ids = [...new Set(userIds.filter((id): id is string => !!id))];
    await Promise.allSettled(ids.map((id) => this.notify(id, type, title, body, data)));
    return ids.length;
  }

  /** Push only; forgets the device token when Firebase says the app is gone from that phone. */
  private async push(user: User, title: string, body: string, data: Record<string, unknown>) {
    const result = await this.fcmService.sendPushNotification(user.fcmToken, title, body, {
      requestId: '',
      offerId: '',
      ...data,
    });
    if (result === 'dead-token') {
      await this.usersRepository.update({ id: user.id, fcmToken: user.fcmToken }, { fcmToken: null as any });
    }
  }

  // Customer ↔ store match ------------------------------------------------------------------

  async create(dto: CreateNotificationDto, senderId: string): Promise<Notification> {
    const { receiverId, requestId, offerId, message } = dto;
    if (senderId === receiverId) {
      throw new BadRequestException('You cannot send a match request to yourself.');
    }

    const [sender, receiver] = await Promise.all([
      this.usersRepository.findOne({ where: { id: senderId } }),
      this.usersRepository.findOne({ where: { id: receiverId } }),
    ]);
    if (!sender || !receiver) throw new NotFoundException('Sender or Receiver not found.');

    // Paywall (client doc §3): a customer can only reach a store they unlocked.
    if (sender.role === UserRole.CUSTOMER && receiver.role === UserRole.SUPPLIER) {
      if (!(await this.unlockedStoreIds(senderId)).has(receiverId)) {
        throw new HttpException(
          { statusCode: HttpStatus.PAYMENT_REQUIRED, message: 'PAYMENT_REQUIRED' },
          HttpStatus.PAYMENT_REQUIRED,
        );
      }
    }

    // Same match already requested or already accepted: don't send it again.
    const existing = await this.notificationsRepository.findOne({
      where: {
        sender: { id: senderId },
        receiver: { id: receiverId },
        requestId,
        offerId,
        type: NotificationType.MATCH_REQUEST,
        status: In([NotificationStatus.PENDING, NotificationStatus.ACCEPTED]),
      },
    });
    if (existing) return existing;

    const ref = requestId ? ` #${requestRef(requestId)}` : '';
    const title = 'طلب تطابق جديد';
    const body = message?.trim() || `${displayName(sender)} يرغب بالتواصل معك بخصوص الطلب${ref}.`;
    const saved = await this.notificationsRepository.save(
      this.notificationsRepository.create({
        sender,
        receiver,
        requestId,
        offerId,
        type: NotificationType.MATCH_REQUEST,
        title,
        message: body,
        status: NotificationStatus.PENDING,
      }),
    );
    await this.push(receiver, title, body, {
      notifId: saved.id,
      type: NotificationType.MATCH_REQUEST,
      requestId: requestId || '',
      offerId: offerId || '',
    });
    return saved;
  }

  /**
   * Stores whose details this customer has opened. Same rule as the offers list: one unlock opens
   * every store that offered on that request (see OffersService.unlockedFor).
   */
  private async unlockedStoreIds(customerId: string): Promise<Set<string>> {
    const unlocks = await this.unlocksRepository.find({
      where: { user: { id: customerId } },
      relations: ['offer', 'offer.supplier', 'offer.request'],
    });
    const stores = new Set(unlocks.map((u) => u.offer?.supplier?.id).filter((id): id is string => !!id));
    const requestIds = [...new Set(unlocks.map((u) => u.offer?.request?.id).filter((id): id is string => !!id))];
    if (requestIds.length) {
      const offers = await this.offersRepository.find({
        where: { request: { id: In(requestIds) } },
        relations: ['supplier'],
      });
      offers.forEach((o) => o.supplier?.id && stores.add(o.supplier.id));
    }
    return stores;
  }

  private async loadMatchForReceiver(id: string, userId: string): Promise<Notification> {
    const n = await this.notificationsRepository.findOne({ where: { id }, relations: ['sender', 'receiver'] });
    if (!n) throw new NotFoundException('Notification not found.');
    if (n.receiver?.id !== userId) throw new ForbiddenException('This match request is not addressed to you.');
    if (n.type !== NotificationType.MATCH_REQUEST) throw new BadRequestException('This notice is not a match request.');
    return n;
  }

  /** Store accepts: both sides can now see each other's contact; the request moves to "matched". */
  async acceptMatch(id: string, userId: string): Promise<Notification> {
    const n = await this.loadMatchForReceiver(id, userId);
    if (n.status === NotificationStatus.ACCEPTED) return n; // double tap
    if (n.status !== NotificationStatus.PENDING) throw new BadRequestException('This match request was declined.');

    n.status = NotificationStatus.ACCEPTED;
    await this.notificationsRepository.save(n);

    // Matched, not completed: the sale is confirmed later by the customer ("تأكيد الشراء").
    if (n.requestId) {
      await this.requestsRepository.update(
        { id: n.requestId, status: RequestStatus.PENDING },
        { status: RequestStatus.MATCHED },
      );
    }
    if (n.offerId) await this.offersRepository.update(n.offerId, { status: OfferStatus.ACCEPTED });

    const ref = n.requestId ? ` #${requestRef(n.requestId)}` : '';
    const title = 'تم قبول طلب التطابق';
    const body = `${displayName(n.receiver)} وافق على طلبك${ref}. يمكنك الآن التواصل معه مباشرة.`;
    const reply = await this.notificationsRepository.save(
      this.notificationsRepository.create({
        sender: n.receiver,
        receiver: n.sender,
        requestId: n.requestId,
        offerId: n.offerId,
        type: NotificationType.MATCH_ACCEPTED,
        title,
        message: body,
        status: NotificationStatus.ACCEPTED,
      }),
    );
    await this.push(n.sender, title, body, {
      notifId: reply.id,
      type: NotificationType.MATCH_ACCEPTED,
      requestId: n.requestId || '',
      offerId: n.offerId || '',
    });
    return n;
  }

  async declineMatch(id: string, userId: string): Promise<Notification> {
    const n = await this.loadMatchForReceiver(id, userId);
    if (n.status === NotificationStatus.DECLINED) return n; // double tap
    if (n.status !== NotificationStatus.PENDING) throw new BadRequestException('This match request was already accepted.');

    n.status = NotificationStatus.DECLINED;
    const saved = await this.notificationsRepository.save(n);

    const ref = n.requestId ? ` #${requestRef(n.requestId)}` : '';
    const title = 'تم الاعتذار عن طلب التطابق';
    const body = `اعتذر ${displayName(n.receiver)} عن طلب التطابق${ref}. يمكنك اختيار عرض آخر.`;
    const reply = await this.notificationsRepository.save(
      this.notificationsRepository.create({
        sender: n.receiver,
        receiver: n.sender,
        requestId: n.requestId,
        offerId: n.offerId,
        type: NotificationType.MATCH_DECLINED,
        title,
        message: body,
        status: NotificationStatus.DECLINED,
      }),
    );
    await this.push(n.sender, title, body, {
      notifId: reply.id,
      type: NotificationType.MATCH_DECLINED,
      requestId: n.requestId || '',
      offerId: n.offerId || '',
    });
    return saved;
  }

  // Lists ------------------------------------------------------------------------------------

  async findAll(userId: string, type?: string) {
    const list = await this.notificationsRepository.find({
      where:
        type === 'all'
          ? [{ receiver: { id: userId } }, { sender: { id: userId } }]
          : { receiver: { id: userId } },
      order: { createdAt: 'DESC' },
      take: 200,
    });
    const viewer = await this.usersRepository.findOne({ where: { id: userId } });
    if (viewer?.role !== UserRole.CUSTOMER) return list;

    // Customers only see a store's identity once the store accepted the match or they unlocked it.
    const unlockedStores = await this.unlockedStoreIds(userId);
    const hide = (u: User | null, n: Notification) =>
      u && u.id !== userId && u.role === UserRole.SUPPLIER &&
      n.status !== NotificationStatus.ACCEPTED && !unlockedStores.has(u.id)
        ? { id: u.id, role: u.role, city: u.city, locked: true }
        : u;
    return list.map((n) => ({ ...n, sender: hide(n.sender, n), receiver: hide(n.receiver, n) }));
  }

  // Admin broadcast & marketplace -----------------------------------------------------------------

  async broadcast(audience: string, title: string, message: string): Promise<{ sent: number }> {
    if (!title?.trim() || !message?.trim()) throw new BadRequestException('title and message are required');
    const roles = ['customer', 'supplier', 'staff'];
    if (audience !== 'all' && !roles.includes(audience)) {
      throw new BadRequestException('audience must be all, customer, supplier or staff');
    }
    const users = await this.usersRepository.find({
      where:
        audience === 'all'
          ? roles.map((role) => ({ role: role as UserRole, isActive: true }))
          : { role: audience as UserRole, isActive: true },
      select: ['id'],
    });
    const sent = await this.notifyMany(
      users.map((u) => u.id),
      NotificationType.BROADCAST,
      title.trim(),
      message.trim(),
    );
    return { sent };
  }

  async notifyNewMarketplaceProduct(item: {
    id: string;
    titleAr?: string;
    titleEn?: string;
    make?: string;
    model?: string;
    price?: number;
    currency?: string;
    images?: string[];
  }): Promise<void> {
    const title = 'قطعة غيار جديدة متوفرة بالسوق';
    const itemTitle = item.titleAr || item.titleEn || 'قطعة غيار مميزة';
    const carInfo = [item.make, item.model].filter((x) => x && x !== 'الكل').join(' ');
    const body = `${itemTitle}${carInfo ? ` (${carInfo})` : ''} بسعر ${item.price ?? 0} ${item.currency || 'د.ل'} متوفرة الآن في سوق سبورجو`;
    const data: Record<string, string> = {
      type: NotificationType.MARKETPLACE_PRODUCT,
      itemId: String(item.id),
      title: itemTitle,
      price: String(item.price ?? 0),
      image: Array.isArray(item.images) && item.images.length > 0 ? item.images[0] : '',
      make: item.make || '',
      model: item.model || '',
    };

    try {
      const users = await this.usersRepository.find({
        where: { isActive: true },
        select: ['id', 'fcmToken'],
      });
      const tokens = [...new Set(users.map((u) => u.fcmToken).filter((t): t is string => !!t?.trim()))];
      if (tokens.length > 0) {
        const { deadTokens } = await this.fcmService.sendMulticastPushNotification(tokens, title, body, data);
        if (deadTokens.length) {
          await this.usersRepository.update({ fcmToken: In(deadTokens) }, { fcmToken: null as any });
        }
      } else {
        await this.fcmService.sendTopicPushNotification('all_users', title, body, data);
      }

      // One batch insert for everyone's list (the push above already went out in bulk).
      await this.notificationsRepository.save(
        users.map((u) =>
          this.notificationsRepository.create({
            sender: { id: u.id } as User,
            receiver: { id: u.id } as User,
            type: NotificationType.MARKETPLACE_PRODUCT,
            title,
            message: body,
            status: NotificationStatus.ACCEPTED,
          }),
        ),
        { chunk: 200 },
      );
    } catch (err) {
      this.logger.error('Marketplace product notices failed', err as Error);
    }
  }
}
