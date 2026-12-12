import {
  Injectable,
  NotFoundException,
  BadRequestException,
  OnModuleInit,
  Optional,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, Like, EntityManager, Not, IsNull, MoreThanOrEqual, MoreThan, In } from 'typeorm';
import { User, UserRole } from './entities/user.entity';
import { NotificationsService } from '../notifications/notifications.service';
import { NotificationType } from '../notifications/entities/notification.entity';
import { sanitizePermissions } from '../../common/permissions';
import { SystemConfig } from './entities/system-config.entity';
import { AdminNotification } from './entities/admin-notification.entity';
import { PointsEntry } from './entities/points-entry.entity';
import { WorkshopMessage } from './entities/workshop-message.entity';
import { AWARDS, AwardReason, DEFAULT_SETTINGS, SettingKey, Settings, sanitizeScrapyardCars } from './rules';
import {
  AccessoryRequest,
  RequestStatus,
} from '../requests/entities/accessory-request.entity';
import { Offer, OfferStatus } from '../offers/entities/offer.entity';
import { Notification } from '../notifications/entities/notification.entity';
import { RequestTarget } from '../requests/entities/request-target.entity';
import { ContactUnlock } from '../offers/entities/contact-unlock.entity';
import { PaymentTransaction, PaymentStatus } from '../payments/entities/payment-transaction.entity';
import { MarketplaceItem } from '../marketplace/entities/marketplace-item.entity';
import { MarketplaceInquiry } from '../marketplace/entities/marketplace-inquiry.entity';
import { Report } from '../reports/entities/report.entity';
import * as bcrypt from 'bcrypt';

@Injectable()
export class UsersService implements OnModuleInit {
  constructor(
    @InjectRepository(User)
    private readonly usersRepository: Repository<User>,
    @InjectRepository(SystemConfig)
    private readonly configRepository: Repository<SystemConfig>,
    @InjectRepository(AdminNotification)
    private readonly adminNotificationsRepository: Repository<AdminNotification>,
    @InjectRepository(PointsEntry)
    private readonly pointsRepository: Repository<PointsEntry>,
    @InjectRepository(WorkshopMessage)
    private readonly workshopMessagesRepository: Repository<WorkshopMessage>,
    private readonly entityManager: EntityManager,
    @Optional() private readonly notificationsService?: NotificationsService,
  ) {}

  async onModuleInit() {
    for (const [key, value] of Object.entries(DEFAULT_SETTINGS)) {
      await this.ensureConfig(key, String(value));
    }

    try {
      await this.usersRepository.query(
        `ALTER TABLE users ADD COLUMN IF NOT EXISTS "activePlan" varchar; ALTER TABLE users ADD COLUMN IF NOT EXISTS "activePlanStatus" varchar;`
      );
    } catch {
      try {
        await this.usersRepository.query(`ALTER TABLE users ADD COLUMN activePlan varchar;`);
      } catch {}
      try {
        await this.usersRepository.query(`ALTER TABLE users ADD COLUMN activePlanStatus varchar;`);
      } catch {}
    }

    const migrationKey = 'otp_migration_done';
    const migrationConfig = await this.configRepository.findOne({
      where: { key: migrationKey },
    });
    if (!migrationConfig) {
      await this.usersRepository
        .createQueryBuilder()
        .update(User)
        .set({ isEmailVerified: true })
        .execute();
      await this.configRepository.save({ key: migrationKey, value: 'true' });
    }

    const allowLoginKey = 'migration_allow_supplier_login_without_verification';
    const allowLoginConfig = await this.configRepository.findOne({
      where: { key: allowLoginKey },
    });
    if (!allowLoginConfig) {
      const suppliers = await this.usersRepository.find({
        where: { role: UserRole.SUPPLIER, isApproved: false },
      });
      if (suppliers.length > 0) {
        for (const s of suppliers) {
          s.isApproved = true;
        }
        await this.usersRepository.save(suppliers);
      }
      await this.configRepository.save({ key: allowLoginKey, value: 'true' });
    }

    await this.seedDefaultUsers();
  }

  private async seedDefaultUsers(): Promise<void> {
    const defaultPassword = 'password123';
    const hashedPassword = await bcrypt.hash(defaultPassword, 10);

    const seedList: Partial<User>[] = [
      {
        email: 'admin@spurgo.io',
        fullName: 'Admin Spurgo',
        role: UserRole.ADMIN,
        phoneNumber: '+218910000001',
        whatsapp: '+218910000001',
        points: 9999,
        isApproved: true,
        isEmailVerified: true,
      },
      {
        email: 'moderator@spurgo.io',
        fullName: 'Moderator Spurgo',
        role: UserRole.MODERATOR,
        phoneNumber: '+218910000002',
        whatsapp: '+218910000002',
        points: 5000,
        isApproved: true,
        isEmailVerified: true,
      },
      {
        email: 'staff@spurgo.io',
        fullName: 'Staff Spurgo',
        role: UserRole.STAFF,
        phoneNumber: '+218910000003',
        whatsapp: '+218910000003',
        points: 5000,
        isApproved: true,
        isEmailVerified: true,
      },
      {
        email: 'supplier@spurgo.io',
        fullName: 'Pro Auto Supplier',
        role: UserRole.SUPPLIER,
        companyName: 'Spurgo Auto Parts Co.',
        specializations: 'German, Japanese, Korean, American',
        taxId: 'TAX-SPURGO-SUPPLIER-01',
        phoneNumber: '+218910000004',
        whatsapp: '+218910000004',
        points: 2000,
        isApproved: true,
        isEmailVerified: true,
        verificationStatus: 'approved',
      },
      {
        email: 'customer@spurgo.io',
        fullName: 'Spurgo Customer',
        role: UserRole.CUSTOMER,
        phoneNumber: '+218910000005',
        whatsapp: '+218910000005',
        points: 1000,
        isApproved: true,
        isEmailVerified: true,
      },
      {
        email: 'wassim.benchaoua@gmail.com',
        fullName: 'Wassim Benchaoua',
        role: UserRole.CUSTOMER,
        phoneNumber: '+21699000001',
        whatsapp: '+21699000001',
        points: 1000,
        isApproved: true,
        isEmailVerified: true,
      },
      {
        email: 'bahaa.kafo@gmail.com',
        fullName: 'Bahaa Kafo',
        role: UserRole.CUSTOMER,
        phoneNumber: '+218910000006',
        whatsapp: '+218910000006',
        points: 1000,
        isApproved: true,
        isEmailVerified: true,
      },
    ];

    for (const item of seedList) {
      try {
        if (!item.email) continue;
        const existing = await this.usersRepository.findOne({
          where: { email: item.email },
        });
        if (!existing) {
          const user = this.usersRepository.create({
            ...item,
            password: hashedPassword,
            isActive: true,
          });
          await this.usersRepository.save(user);
        } else {
          existing.password = hashedPassword;
          existing.isApproved = true;
          existing.isEmailVerified = true;
          existing.isActive = true;
          await this.usersRepository.save(existing);
        }
      } catch (err) {
        console.error(`Failed to seed user ${item.email}:`, err);
      }
    }
  }

  private async ensureConfig(key: string, defaultValue: string): Promise<void> {
    try {
      const exists = await this.configRepository.findOne({ where: { key } });
      if (!exists) {
        const config = this.configRepository.create({
          key,
          value: defaultValue,
        });
        await this.configRepository.save(config);
      }
    } catch (e) {
      console.error(`Failed to ensure config seed for key ${key}:`, e);
    }
  }

  async findById(id: string): Promise<User> {
    const user = await this.usersRepository.findOne({ where: { id } });
    if (!user) {
      throw new NotFoundException('User not found');
    }
    return user;
  }

  /**
   * Registers this phone for the user's pushes. A phone belongs to one signed-in account, so the token
   * is taken off any other account first. An empty token (on logout) stops pushes to this account.
   */
  async updateFcmToken(userId: string, fcmToken: string | null | undefined): Promise<User> {
    const token = fcmToken?.trim() || null;
    if (token) {
      await this.usersRepository.update({ fcmToken: token, id: Not(userId) }, { fcmToken: null as any });
    }
    await this.usersRepository.update({ id: userId }, { fcmToken: token as any });
    return this.findById(userId);
  }

  async updateProfile(id: string, updateData: any): Promise<User> {
    const user = await this.findById(id);

    const allowedFields = [
      'fullName',
      'phoneNumber',
      'whatsapp',
      'region',
      'city',
      'address',
      'latitude',
      'longitude',
      'supplierType',
      'companyName',
      'taxId',
      'specializations',
      'scrapyardCarImages',
      'avatar',
      'verificationDocuments',
    ];

    for (const key of allowedFields) {
      if (updateData[key] !== undefined) {
        user[key] = updateData[key];
      }
    }
    if (updateData.scrapyardCars !== undefined) {
      user.scrapyardCars = sanitizeScrapyardCars(updateData.scrapyardCars);
    }

    return this.usersRepository.save(user);
  }

  async getSettings(): Promise<Settings> {
    const rows = await this.configRepository.find();
    const settings = { ...DEFAULT_SETTINGS };
    for (const row of rows) {
      if (row.key in settings && Number.isFinite(Number(row.value))) {
        settings[row.key as SettingKey] = Number(row.value);
      }
    }
    return settings;
  }

  async updateSettings(partial: Record<string, any>): Promise<Settings> {
    for (const key of Object.keys(DEFAULT_SETTINGS)) {
      if (partial?.[key] === undefined || partial[key] === null || partial[key] === '') continue;
      const value = Number(partial[key]);
      if (!Number.isFinite(value) || value < 0) {
        throw new BadRequestException(`${key} must be a non-negative number`);
      }
      await this.configRepository.save({ key, value: String(value) });
    }
    return this.getSettings();
  }

  async getCustomTexts(lang = 'ar'): Promise<Record<string, Record<string, string>>> {
    const row = await this.configRepository.findOne({ where: { key: `admin.custom_texts.${lang}` } });
    if (!row || !row.value) return {};
    try {
      return JSON.parse(row.value);
    } catch {
      return {};
    }
  }

  async updateCustomTexts(texts: Record<string, any>, lang = 'ar'): Promise<{ success: boolean; count: number; updatedAt: string }> {
    const now = new Date().toISOString();
    await this.configRepository.save({
      key: `admin.custom_texts.${lang}`,
      value: JSON.stringify(texts || {}),
    });
    await this.configRepository.save({
      key: `admin.custom_texts.${lang}.updatedAt`,
      value: now,
    });
    return {
      success: true,
      count: Object.keys(texts || {}).length,
      updatedAt: now,
    };
  }

  async resetCustomTexts(lang = 'ar'): Promise<{ success: boolean; message: string }> {
    await this.configRepository.delete({ key: `admin.custom_texts.${lang}` });
    await this.configRepository.delete({ key: `admin.custom_texts.${lang}.updatedAt` });
    return {
      success: true,
      message: 'تمت استعادة كافة النصوص الافتراضية بنجاح.',
    };
  }

  // Writes a ledger row and moves the balance. Idempotent per (user, reason, ref) when ref is given.
  async addLedger(
    userId: string,
    amount: number,
    reason: string,
    opts: { requestId?: string; ref?: string } = {},
  ): Promise<PointsEntry | null> {
    if (!amount) return null;
    if (opts.ref) {
      const exists = await this.pointsRepository.findOne({
        where: { user: { id: userId }, reason, ref: opts.ref },
      });
      if (exists) return null;
    }
    const entry = await this.pointsRepository.save(
      this.pointsRepository.create({
        user: { id: userId } as User,
        amount,
        reason,
        requestId: opts.requestId,
        ref: opts.ref,
      }),
    );
    await this.usersRepository.increment({ id: userId }, 'points', amount);
    return entry;
  }

  // Awards the points configured for this reason (client doc §8). Same reason+ref is only paid once.
  async award(
    userId: string,
    reason: AwardReason,
    opts: { requestId?: string; ref?: string } = {},
  ): Promise<PointsEntry | null> {
    const settings = await this.getSettings();
    const amount = settings[AWARDS[reason]];
    return this.addLedger(userId, amount, reason, {
      requestId: opts.requestId,
      ref: opts.ref ?? opts.requestId ?? reason,
    });
  }

  // Atomic spend: fails instead of going negative.
  async spendPoints(
    userId: string,
    amount: number,
    reason: string,
    opts: { requestId?: string; ref?: string } = {},
  ): Promise<void> {
    const result = await this.usersRepository
      .createQueryBuilder()
      .update(User)
      .set({ points: () => `points - ${Math.floor(amount)}` })
      .where('id = :id AND points >= :amount', { id: userId, amount })
      .execute();
    if (!result.affected) {
      throw new BadRequestException('Insufficient points');
    }
    await this.pointsRepository.save(
      this.pointsRepository.create({
        user: { id: userId } as User,
        amount: -amount,
        reason,
        requestId: opts.requestId,
        ref: opts.ref,
      }),
    );
  }

  async getPointsHistory(userId: string): Promise<PointsEntry[]> {
    return this.pointsRepository.find({
      where: { user: { id: userId } },
      order: { createdAt: 'DESC' },
      take: 200,
    });
  }

  // Home banner: "trial ended → upgrade" (never paid) vs "choose a plan" (paid before, no unused search left).
  async searchCredits(userId: string): Promise<{ paidSearches: number; searchCredits: number }> {
    const txs = await this.usersRepository.manager.find(PaymentTransaction, {
      where: { user: { id: userId }, status: PaymentStatus.COMPLETED, planId: Like('search_%') },
      select: { id: true, usedAt: true },
      loadEagerRelations: false,
    });
    return { paidSearches: txs.length, searchCredits: txs.filter((t) => !t.usedAt).length };
  }

  async addPoints(id: string, amount: number): Promise<User> {
    await this.addLedger(id, amount, 'admin');
    return this.findById(id);
  }

  async findAll(): Promise<User[]> {
    return this.usersRepository.find({
      order: { createdAt: 'DESC' },
    });
  }

  async updatePoints(id: string, points: number): Promise<User> {
    const user = await this.findById(id);
    const pointsNum =
      typeof points === 'number' ? points : parseInt(String(points), 10);
    await this.addLedger(id, pointsNum - user.points, 'admin');
    return this.findById(id);
  }

  async getSystemStats(rangeDays = 14): Promise<any> {
    const totalUsers = await this.usersRepository.count();
    const customers = await this.usersRepository.count({
      where: { role: 'customer' as any },
    });
    const suppliers = await this.usersRepository.count({
      where: { role: 'supplier' as any },
    });
    const admins = await this.usersRepository.count({
      where: { role: 'admin' as any },
    });

    const pointsResult = await this.usersRepository
      .createQueryBuilder('user')
      .select('SUM(user.points)', 'totalPoints')
      .where('user.role != :role', { role: UserRole.ADMIN })
      .getRawOne();
    const totalPoints = parseInt(pointsResult?.totalPoints || '0', 10);

    const totalRequests =
      await this.usersRepository.manager.count(AccessoryRequest);
    const totalOffers = await this.usersRepository.manager.count(Offer);

    const manager = this.usersRepository.manager;
    const countBy = async (entity: any, column: string) =>
      Object.fromEntries(
        (
          await manager
            .createQueryBuilder(entity, 'e')
            .select(`e.${column}`, 'k')
            .addSelect('COUNT(*)', 'n')
            .groupBy(`e.${column}`)
            .getRawMany()
        ).map((r) => [r.k, Number(r.n)]),
      );

    // ponytail: averaged in JS over the latest 2000 answers; move to SQL if volume grows.
    const answers = await manager.find(RequestTarget, {
      where: { respondedAt: Not(IsNull()) },
      relations: ['request'],
      order: { respondedAt: 'DESC' },
      take: 2000,
    });
    const firstAnswer = new Map<string, number>();
    for (const t of answers) {
      const minutes = (new Date(t.respondedAt!).getTime() - new Date(t.request.createdAt).getTime()) / 60000;
      const prev = firstAnswer.get(t.request.id);
      if (prev === undefined || minutes < prev) firstAnswer.set(t.request.id, minutes);
    }
    const firstTimes = [...firstAnswer.values()];

    return {
      totalUsers,
      customers,
      suppliers,
      admins,
      agents: await this.usersRepository.count({ where: { role: UserRole.STAFF } }),
      totalPoints,
      totalRequests,
      totalOffers,
      requestsByStatus: await countBy(AccessoryRequest, 'status'),
      targetsByStatus: await countBy(RequestTarget, 'status'),
      unlocksByMethod: await countBy(ContactUnlock, 'via'),
      ...(await this.timeSeries(rangeDays)),
      avgFirstResponseMinutes: firstTimes.length
        ? Math.round(firstTimes.reduce((a, b) => a + b, 0) / firstTimes.length)
        : null,
      kpi: await this.kpiStats(rangeDays, countBy),
    };
  }

  // Overview KPI tiles. "recent" figures cover the range picked on the overview (14 / 90 / 365 days).
  // ponytail: the cross-table counts run in JS over id lists (no dialect-specific SQL); move to SQL past ~50k rows.
  private async kpiStats(rangeDays: number, countBy: (entity: any, column: string) => Promise<Record<string, number>>) {
    const m = this.usersRepository.manager;
    const users = this.usersRepository;
    const since = new Date(Date.now() - ([14, 90, 365].includes(rangeDays) ? rangeDays : 14) * 86_400_000);
    const recent = { createdAt: MoreThanOrEqual(since) };
    const agg = async (entity: any, expr: string, where = '1=1', params: object = {}) =>
      Number((await m.createQueryBuilder(entity, 'e').select(`COALESCE(${expr}, 0)`, 'v').where(where, params).getRawOne())?.v ?? 0);

    const [offerRefs, pendingRequests, matchRows, completedTx] = await Promise.all([
      m.find(Offer, { select: { id: true, price: true, request: { id: true } }, relations: { request: true }, loadEagerRelations: false }),
      m.find(AccessoryRequest, { where: { status: 'pending' as any }, select: { id: true }, loadEagerRelations: false }),
      m.find(Notification, {
        select: { id: true, status: true, message: true, sender: { id: true }, receiver: { id: true } },
        relations: { sender: true, receiver: true },
        loadEagerRelations: false,
      }),
      m.find(PaymentTransaction, {
        where: { status: PaymentStatus.COMPLETED },
        select: { id: true, amount: true, planId: true, usedAt: true, user: { id: true } },
        relations: { user: true },
        loadEagerRelations: false,
      }),
    ]);
    const withOffers = new Set(offerRefs.map((o) => o.request?.id).filter(Boolean));
    const prices = offerRefs.map((o) => Number(o.price)).filter((p) => p > 0).sort((a, b) => a - b);
    // Match requests only: system messages are sent to oneself, and each acceptance adds a "🎉" copy for the requester.
    const matches = matchRows.filter((n) => n.sender?.id !== n.receiver?.id && !String(n.message ?? '').startsWith('🎉'));
    const searches = completedTx.filter((t) => t.planId?.startsWith('search_'));

    return {
      users: {
        newInRange: await users.count({ where: recent }),
        suspended: await users.count({ where: { isActive: false } }),
        trialActive: await users.count({ where: { role: UserRole.CUSTOMER, trialEndsAt: MoreThan(new Date()) } }),
        storesVerified: await users.count({ where: { role: UserRole.SUPPLIER, verificationStatus: 'approved' } }),
        storesPending: await users.count({ where: { role: UserRole.SUPPLIER, verificationStatus: 'pending' } }),
        moderators: await users.count({ where: { role: UserRole.MODERATOR } }),
      },
      requests: {
        newInRange: await m.count(AccessoryRequest, { where: recent }),
        pendingWithoutOffers: pendingRequests.filter((r) => !withOffers.has(r.id)).length,
        nudgesSent: await agg(RequestTarget, 'SUM(e.nudges)'),
      },
      offers: {
        newInRange: await m.count(Offer, { where: recent }),
        byStatus: await countBy(Offer, 'status'),
        medianPrice: prices.length ? prices[Math.floor(prices.length / 2)] : 0, // a typo'd 1,000,000 can't skew it like an average
        ratingAvg: Math.round((await agg(Offer, 'AVG(e.rating)', 'e.rating IS NOT NULL')) * 10) / 10,
        ratingCount: await m.count(Offer, { where: { rating: Not(IsNull()) } }),
      },
      matches: {
        total: matches.length,
        pending: matches.filter((n) => n.status === 'pending').length,
        accepted: matches.filter((n) => n.status === 'accepted').length,
        declined: matches.filter((n) => n.status === 'declined').length,
      },
      unlocks: {
        total: await m.count(ContactUnlock),
        newInRange: await m.count(ContactUnlock, { where: recent }),
      },
      payments: {
        completed: completedTx.length,
        revenue: Math.round(completedTx.reduce((a, t) => a + (Number(t.amount) || 0), 0) * 100) / 100,
        pending: await m.count(PaymentTransaction, { where: { status: PaymentStatus.PENDING } }),
        failed: await m.count(PaymentTransaction, { where: { status: In([PaymentStatus.FAILED, PaymentStatus.CANCELLED]) } }),
        payingCustomers: new Set(completedTx.map((t) => t.user?.id).filter(Boolean)).size,
        searchesSold: searches.length,
        searchesUsed: searches.filter((t) => t.usedAt).length,
      },
      points: {
        grantedInRange: await agg(PointsEntry, 'SUM(e.amount)', 'e.amount > 0 AND e.reason != :p AND e.createdAt >= :since', { p: 'purchase', since }),
        purchasedInRange: await agg(PointsEntry, 'SUM(e.amount)', 'e.reason = :p AND e.createdAt >= :since', { p: 'purchase', since }),
        spentInRange: -(await agg(PointsEntry, 'SUM(e.amount)', 'e.amount < 0 AND e.createdAt >= :since', { since })),
      },
      marketplace: {
        items: await m.count(MarketplaceItem),
        available: await m.count(MarketplaceItem, { where: { isAvailable: true } }),
        inquiries: await m.count(MarketplaceInquiry),
        newInquiries: await m.count(MarketplaceInquiry, { where: recent }),
      },
      reports: await m.count(Report),
    };
  }

  // Overview charts: new requests, new users, completed revenue over 14 days (daily),
  // 90 days (13 weekly buckets) or 365 days (12 ~monthly buckets). Bucket label = its start date (Libya).
  private async timeSeries(rangeDays: number) {
    const range = [14, 90, 365].includes(rangeDays) ? rangeDays : 14;
    const count = range === 14 ? 14 : range === 90 ? 13 : 12;
    const size = (range / count) * 86_400_000;
    const end = Date.now();
    const start = end - count * size;
    const label = (t: number) => new Intl.DateTimeFormat('en-CA', { timeZone: 'Africa/Tripoli' }).format(new Date(t));
    const since = new Date(start);
    const manager = this.usersRepository.manager;
    const [requests, users, payments] = await Promise.all([
      manager.find(AccessoryRequest, { where: { createdAt: MoreThanOrEqual(since) }, select: ['id', 'createdAt'] }),
      this.usersRepository.find({ where: { createdAt: MoreThanOrEqual(since) }, select: ['id', 'createdAt'] }),
      manager.find(PaymentTransaction, {
        where: { status: PaymentStatus.COMPLETED, updatedAt: MoreThanOrEqual(since) },
        select: ['id', 'amount', 'updatedAt'],
        loadEagerRelations: false,
      }),
    ]);
    const bucket = <T>(rows: T[], date: (r: T) => Date, value: (r: T) => number = () => 1) => {
      const sums = new Array(count).fill(0);
      for (const r of rows) {
        const i = Math.floor((new Date(date(r)).getTime() - start) / size);
        if (i >= 0 && i < count) sums[i] += value(r);
      }
      return sums.map((v, i) => ({ date: label(start + i * size), value: Math.round(v * 100) / 100 }));
    };
    return {
      seriesRange: range,
      requestsSeries: bucket(requests, (r) => r.createdAt),
      usersSeries: bucket(users, (u) => u.createdAt),
      revenueSeries: bucket(payments, (p) => p.updatedAt, (p) => Number(p.amount) || 0),
    };
  }

  async findPaginated(
    page: number,
    limit: number,
    search?: string,
    role?: UserRole,
  ): Promise<{ data: User[]; total: number }> {
    const base: any = role ? { role } : {};
    let where: any = base;
    if (search) {
      const cleanSearch = search.toLowerCase().trim();
      where = [
        { ...base, email: Like(`%${cleanSearch}%`) },
        { ...base, phoneNumber: Like(`%${cleanSearch}%`) },
        { ...base, fullName: Like(`%${cleanSearch}%`) },
        { ...base, companyName: Like(`%${cleanSearch}%`) },
      ];
    }

    const [data, total] = await this.usersRepository.findAndCount({
      where,
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
    });

    // Lookup latest payment / booking transactions for each user
    const userIds = data.map((u) => u.id).filter(Boolean);
    const txMap = new Map<string, PaymentTransaction>();
    if (userIds.length > 0) {
      try {
        const txs = await this.entityManager
          .createQueryBuilder(PaymentTransaction, 'tx')
          .innerJoinAndSelect('tx.user', 'user')
          .where('user.id IN (:...userIds)', { userIds })
          .orderBy('tx.createdAt', 'DESC')
          .getMany();

        for (const tx of txs) {
          const uid = tx.user?.id;
          if (!uid) continue;
          const current = txMap.get(uid);
          if (!current) {
            txMap.set(uid, tx);
          } else if (current.status !== PaymentStatus.COMPLETED && tx.status === PaymentStatus.COMPLETED) {
            txMap.set(uid, tx);
          }
        }
      } catch {
        // Fall back gracefully if table or join fails
      }
    }

    const planNamesAr: Record<string, string> = {
      elite: 'باقة 300 نقطة (النخبة)',
      pro: 'باقة 120 نقطة (الاحترافية)',
      basic: 'باقة 50 نقطة (الأساسية)',
      search_smart: 'البحث الذكي',
      search_normal: 'البحث العادي',
      free: 'باقة مجانية',
    };

    const enriched = data.map((u) => {
      const tx = txMap.get(u.id);
      let planId = u.activePlan || tx?.planId;
      if (!planId) {
        if (u.role === UserRole.ADMIN || u.role === UserRole.STAFF || u.role === UserRole.MODERATOR) {
          planId = 'pro';
        } else {
          planId = 'free';
        }
      }

      let planStatus = u.activePlanStatus || tx?.status;
      if (!planStatus) {
        planStatus = planId === 'free' ? 'free' : 'COMPLETED';
      }

      const planNameAr = planNamesAr[planId] || planId;

      return {
        ...u,
        activePlan: planId,
        activePlanName: planNameAr,
        activePlanStatus: planStatus,
        activePlanAmount: tx?.amount ?? null,
        activePlanDate: tx?.createdAt ?? null,
      };
    });

    return { data: enriched as any, total };
  }

  // Admin sets a new password for a user (e.g. they lost access to their phone number).
  async setPassword(id: string, password: string): Promise<void> {
    const value = typeof password === 'string' ? password : '';
    if (value.length < 6 || value.length > 72) {
      throw new BadRequestException('Password must be 6 to 72 characters long');
    }
    await this.findById(id);
    await this.usersRepository.update(id, { password: await bcrypt.hash(value, 10) });
  }

  async updateUserPlan(id: string, planId: string, status?: string): Promise<User> {
    const user = await this.findById(id);
    user.activePlan = planId;
    user.activePlanStatus = status || 'COMPLETED';
    return this.usersRepository.save(user);
  }

  async updateRole(id: string, role: UserRole): Promise<User> {
    const user = await this.findById(id);
    user.role = role;
    return this.usersRepository.save(user);
  }

  async updateSupplierType(id: string, supplierType: string): Promise<User> {
    const allowedTypes = ['shop', 'workshop', 'scrapyard'];
    if (!allowedTypes.includes(supplierType)) {
      throw new BadRequestException(
        `Invalid supplier type. Allowed values: ${allowedTypes.join(', ')}`,
      );
    }
    const user = await this.findById(id);
    user.supplierType = supplierType;
    return this.usersRepository.save(user);
  }

  async deleteUserPermanently(id: string): Promise<{ deleted: true; id: string }> {
    const existing = await this.findById(id);

    await this.usersRepository.manager.transaction(async (manager) => {
      // 1. Notifications (sender, receiver, assignedMod)
      await manager.update(Notification, { assignedMod: { id } as any }, { assignedMod: null });
      await manager.delete(Notification, { sender: { id } as any });
      await manager.delete(Notification, { receiver: { id } as any });

      // 2. Reports filed by user
      await manager.update(Report, { reporter: { id } as any }, { reporter: null as any });

      // 3. Offers created by supplier, plus offers on user's requests
      await manager.delete(Offer, { supplier: { id } as any });
      const userRequests = await manager.find(AccessoryRequest, {
        where: { user: { id } as any },
        select: ['id'],
      });
      if (userRequests.length > 0) {
        const reqIds = userRequests.map((r) => r.id);
        await manager.delete(Offer, { request: { id: In(reqIds) } as any });
        await manager.delete(RequestTarget, { request: { id: In(reqIds) } as any });
      }
      await manager.delete(AccessoryRequest, { user: { id } as any });

      // 4. Other user-scoped tables
      await manager.delete(RequestTarget, { supplier: { id } as any });
      await manager.delete(ContactUnlock, { user: { id } as any });
      await manager.delete(PointsEntry, { user: { id } as any });
      await manager.delete(PaymentTransaction, { user: { id } as any });
      await manager.delete(MarketplaceInquiry, { userId: id });
      await manager.delete(WorkshopMessage, { workshopId: id });

      // 5. Pending OTP / verification records if any
      const verificationKeys = [existing.email, existing.phoneNumber].filter(Boolean) as string[];
      if (verificationKeys.length > 0) {
        await manager
          .createQueryBuilder()
          .delete()
          .from('email_verifications')
          .where('email IN (:...keys)', { keys: verificationKeys })
          .execute()
          .catch(() => {});
      }

      // 6. Delete user row
      await manager.delete(User, { id });
    });

    return { deleted: true, id };
  }

  async createAdminCreatedUser(data: any): Promise<User> {
    const { email, password, fullName, role, address, city, phoneNumber } = data;
    const normalizedEmail = email ? email.toLowerCase().trim() : '';

    const existingUser = await this.usersRepository.findOne({
      where: { email: normalizedEmail },
    });
    if (existingUser) {
      throw new BadRequestException('User with this email already exists');
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const user = this.usersRepository.create({
      email: normalizedEmail,
      password: hashedPassword,
      fullName,
      role,
      address: address || null,
      city: city || null,
      phoneNumber: phoneNumber || null,
      points: 50, // default points
      isEmailVerified: true,
      isApproved: true,
      verificationStatus: 'approved',
    });

    return this.usersRepository.save(user);
  }

  async getMatches(): Promise<any[]> {
    const notifications = await this.usersRepository.manager.find(
      Notification,
      {
        order: { createdAt: 'DESC' },
        relations: ['sender', 'receiver', 'assignedMod'],
      },
    );

    const result: any[] = [];
    for (const notif of notifications) {
      let request: AccessoryRequest | null = null;
      let offer: Offer | null = null;

      if (notif.requestId) {
        request = await this.usersRepository.manager.findOne(AccessoryRequest, {
          where: { id: notif.requestId },
        });
      }

      if (notif.offerId) {
        offer = await this.usersRepository.manager.findOne(Offer, {
          where: { id: notif.offerId },
        });
      }

      result.push({
        id: notif.id,
        sender: {
          id: notif.sender.id,
          fullName: notif.sender.fullName,
          email: notif.sender.email,
          role: notif.sender.role,
          phoneNumber: notif.sender.phoneNumber,
          whatsapp: notif.sender.whatsapp,
          address: notif.sender.address,
          companyName: notif.sender.companyName,
          taxId: notif.sender.taxId,
          city: notif.sender.city,
          region: notif.sender.region,
        },
        receiver: {
          id: notif.receiver.id,
          fullName: notif.receiver.fullName,
          email: notif.receiver.email,
          role: notif.receiver.role,
          phoneNumber: notif.receiver.phoneNumber,
          whatsapp: notif.receiver.whatsapp,
          address: notif.receiver.address,
          companyName: notif.receiver.companyName,
          taxId: notif.receiver.taxId,
          city: notif.receiver.city,
          region: notif.receiver.region,
        },
        assignedMod: notif.assignedMod
          ? {
              id: notif.assignedMod.id,
              fullName: notif.assignedMod.fullName,
              email: notif.assignedMod.email,
            }
          : null,
        request: request
          ? {
              id: request.id,
              vehicleType: request.vehicleType,
              vehicleBrand: request.vehicleBrand,
              vehicleModel: request.vehicleModel,
              category: request.category,
              description: request.description,
              phoneNumber: request.phoneNumber,
              city: request.city,
              region: request.region,
              address: request.address,
            }
          : null,
        offer: offer
          ? {
              id: offer.id,
              price: offer.price,
              condition: offer.condition,
              deliveryTime: offer.deliveryTime,
              phoneNumber: offer.phoneNumber,
              city: offer.city,
              region: offer.region,
            }
          : null,
        message: notif.message,
        status: notif.status,
        createdAt: notif.createdAt,
      });
    }

    return result;
  }

  async assignMatch(
    matchId: string,
    moderatorId: string | null,
  ): Promise<void> {
    const notification = await this.usersRepository.manager.findOne(
      Notification,
      {
        where: { id: matchId },
      },
    );
    if (!notification) {
      throw new NotFoundException('Match notification not found.');
    }

    let moderator: User | null = null;
    if (moderatorId) {
      moderator = await this.usersRepository.findOne({
        where: { id: moderatorId, role: UserRole.MODERATOR },
      });
      if (!moderator) {
        throw new BadRequestException('Target user is not a moderator');
      }
    }

    notification.assignedMod = moderator;
    await this.usersRepository.manager.save(Notification, notification);
  }

  async deleteMatch(notificationId: string): Promise<void> {
    const notification = await this.usersRepository.manager.findOne(
      Notification,
      {
        where: { id: notificationId },
        relations: ['sender', 'receiver'],
      },
    );

    if (!notification) {
      throw new NotFoundException('Match notification not found.');
    }

    // 1. Revert request status to pending
    if (notification.requestId) {
      await this.usersRepository.manager.update(
        AccessoryRequest,
        notification.requestId,
        {
          status: RequestStatus.PENDING,
        },
      );
    }

    // 2. Revert offer status to pending
    if (notification.offerId) {
      await this.usersRepository.manager.update(Offer, notification.offerId, {
        status: OfferStatus.PENDING,
      });
    }

    const senderId = notification.sender.id;
    const receiverId = notification.receiver.id;

    // 3. Find and remove all existing accept/match notifications between these users for this request/offer
    const relatedNotifications = await this.usersRepository.manager.find(
      Notification,
      {
        where: [
          { id: notificationId },
          {
            sender: { id: receiverId },
            receiver: { id: senderId },
            requestId: notification.requestId,
            offerId: notification.offerId,
          },
        ],
      },
    );

    if (relatedNotifications.length > 0) {
      await this.usersRepository.manager.remove(
        Notification,
        relatedNotifications,
      );
    }

    // 4. Create clean alert notifications for both users notifying them of the match deletion
    const senderAlert = this.usersRepository.manager.create(Notification, {
      sender: notification.receiver,
      receiver: notification.sender,
      requestId: notification.requestId,
      offerId: notification.offerId,
      message: `⚠️ The match between you and ${notification.receiver.fullName} has been deleted by the administrator. The request/offer has been returned to pending.`,
      status: 'declined' as any,
    });
    await this.usersRepository.manager.save(Notification, senderAlert);

    const receiverAlert = this.usersRepository.manager.create(Notification, {
      sender: notification.sender,
      receiver: notification.receiver,
      requestId: notification.requestId,
      offerId: notification.offerId,
      message: `⚠️ The match between you and ${notification.sender.fullName} has been deleted by the administrator. The request/offer has been returned to pending.`,
      status: 'declined' as any,
    });
    await this.usersRepository.manager.save(Notification, receiverAlert);
  }

  async getModerators(): Promise<User[]> {
    return this.usersRepository.find({
      where: { role: UserRole.MODERATOR },
      order: { fullName: 'ASC' },
    });
  }

  async getMatchesForModerator(moderatorId: string): Promise<any[]> {
    const notifications = await this.usersRepository.manager.find(
      Notification,
      {
        where: { assignedMod: { id: moderatorId } },
        order: { createdAt: 'DESC' },
        relations: ['sender', 'receiver', 'assignedMod'],
      },
    );

    const result: any[] = [];
    for (const notif of notifications) {
      let request: AccessoryRequest | null = null;
      let offer: Offer | null = null;

      if (notif.requestId) {
        request = await this.usersRepository.manager.findOne(AccessoryRequest, {
          where: { id: notif.requestId },
        });
      }

      if (notif.offerId) {
        offer = await this.usersRepository.manager.findOne(Offer, {
          where: { id: notif.offerId },
        });
      }

      result.push({
        id: notif.id,
        sender: {
          id: notif.sender.id,
          fullName: notif.sender.fullName,
          email: notif.sender.email,
          role: notif.sender.role,
          phoneNumber: notif.sender.phoneNumber,
          whatsapp: notif.sender.whatsapp,
          address: notif.sender.address,
          companyName: notif.sender.companyName,
          taxId: notif.sender.taxId,
          city: notif.sender.city,
          region: notif.sender.region,
        },
        receiver: {
          id: notif.receiver.id,
          fullName: notif.receiver.fullName,
          email: notif.receiver.email,
          role: notif.receiver.role,
          phoneNumber: notif.receiver.phoneNumber,
          whatsapp: notif.receiver.whatsapp,
          address: notif.receiver.address,
          companyName: notif.receiver.companyName,
          taxId: notif.receiver.taxId,
          city: notif.receiver.city,
          region: notif.receiver.region,
        },
        assignedMod: notif.assignedMod
          ? {
              id: notif.assignedMod.id,
              fullName: notif.assignedMod.fullName,
              email: notif.assignedMod.email,
            }
          : null,
        request: request
          ? {
              id: request.id,
              vehicleType: request.vehicleType,
              vehicleBrand: request.vehicleBrand,
              vehicleModel: request.vehicleModel,
              category: request.category,
              description: request.description,
              phoneNumber: request.phoneNumber,
              city: request.city,
              region: request.region,
              address: request.address,
            }
          : null,
        offer: offer
          ? {
              id: offer.id,
              price: offer.price,
              condition: offer.condition,
              deliveryTime: offer.deliveryTime,
              phoneNumber: offer.phoneNumber,
              city: offer.city,
              region: offer.region,
            }
          : null,
        message: notif.message,
        status: notif.status,
        createdAt: notif.createdAt,
      });
    }

    return result;
  }

  async toggleUserActive(id: string, isActive: boolean): Promise<User> {
    const user = await this.findById(id);
    user.isActive = isActive;
    return this.usersRepository.save(user);
  }

  async createAdminNotification(
    type: string,
    title: string,
    message: string,
  ): Promise<AdminNotification> {
    const notif = this.adminNotificationsRepository.create({
      type,
      title,
      message,
    });
    return this.adminNotificationsRepository.save(notif);
  }

  async getAdminNotifications(): Promise<AdminNotification[]> {
    return this.adminNotificationsRepository.find({
      order: { createdAt: 'DESC' },
    });
  }

  async getAdminNotificationsPaginated(
    page = 1,
    limit = 10,
  ): Promise<{
    data: AdminNotification[];
    total: number;
    unreadCount: number;
  }> {
    const skip = (page - 1) * limit;
    const [data, total] = await this.adminNotificationsRepository.findAndCount({
      order: { createdAt: 'DESC' },
      take: limit,
      skip: skip,
    });
    const unreadCount = await this.adminNotificationsRepository.count({
      where: { isRead: false },
    });
    return { data, total, unreadCount };
  }

  async markAllAdminNotificationsRead(): Promise<void> {
    await this.adminNotificationsRepository.update({ isRead: false }, { isRead: true });
  }

  async uploadSupplierDocuments(
    userId: string,
    documentUrls: string[],
  ): Promise<User> {
    const user = await this.findById(userId);
    if (!user) {
      throw new NotFoundException('User not found');
    }
    user.verificationDocuments = documentUrls;
    user.verificationStatus = 'pending';
    user.isApproved = true;
    return this.usersRepository.save(user);
  }

  async getPendingSuppliers(): Promise<User[]> {
    const suppliers = await this.usersRepository
      .createQueryBuilder('user')
      .where('user.role = :role', { role: UserRole.SUPPLIER })
      .andWhere('user.verificationStatus = :status', { status: 'pending' })
      .orderBy('user.createdAt', 'DESC')
      .getMany();

    const baseUrl = process.env.APP_URL;
    return suppliers.map((user) => {
      if (user.verificationDocuments && Array.isArray(user.verificationDocuments)) {
        user.verificationDocuments = user.verificationDocuments.map((doc) => {
          if (!doc) return '';
          if (doc.startsWith('http://') || doc.startsWith('https://')) {
            return doc;
          }
          const cleanPath = doc.startsWith('/') ? doc : `/${doc}`;
          if (baseUrl) {
            const cleanBase = baseUrl.endsWith('/') ? baseUrl.slice(0, -1) : baseUrl;
            return `${cleanBase}${cleanPath}`;
          }
          return cleanPath;
        });
      }
      return user;
    });
  }

  async approveSupplier(userId: string): Promise<User> {
    const user = await this.findById(userId);
    if (!user) {
      throw new NotFoundException('User not found');
    }
    user.isApproved = true;
    user.verificationStatus = 'approved';
    const saved = await this.usersRepository.save(user);
    await this.notificationsService?.notify(
      user.id,
      NotificationType.STORE_VERIFIED,
      'تم توثيق متجرك',
      'تهانينا! تم توثيق متجرك على سبورجو، وستصلك طلبات العملاء المناسبة لتخصصك.',
    );
    return saved;
  }

  async rejectSupplier(userId: string): Promise<User> {
    const user = await this.findById(userId);
    if (!user) {
      throw new NotFoundException('User not found');
    }
    // Declining verification only withholds the Verified Badge; the supplier account stays active.
    if (user.role !== UserRole.SUPPLIER) {
      throw new BadRequestException('Only supplier accounts can be rejected');
    }
    user.verificationStatus = 'rejected';
    user.isApproved = true;
    const saved = await this.usersRepository.save(user);
    await this.notificationsService?.notify(
      user.id,
      NotificationType.STORE_NOT_VERIFIED,
      'لم يتم توثيق متجرك',
      'يمكنك متابعة استقبال الطلبات، لكن شارة التوثيق لن تظهر. راجع وثائق متجرك وأعد رفعها.',
    );
    return saved;
  }

  async updatePermissions(
    userId: string,
    permissions: string[] | null,
  ): Promise<User> {
    const user = await this.findById(userId);
    if (!user) {
      throw new NotFoundException('User not found');
    }
    if (user.role === UserRole.ADMIN) {
      // Admins always retain full permissions; keep column null (role default = all).
      user.permissions = null;
      return this.usersRepository.save(user);
    }
    if (permissions === null) {
      user.permissions = null;
    } else {
      user.permissions = sanitizePermissions(permissions);
    }
    return this.usersRepository.save(user);
  }

  async listPublicWorkshops(query?: {
    search?: string;
    region?: string;
    city?: string;
    specialization?: string;
  }) {
    const workshops = await this.usersRepository.find({
      where: {
        role: UserRole.SUPPLIER,
        supplierType: 'workshop',
      },
      order: { createdAt: 'DESC' },
    });

    const search = (query?.search || '').trim().toLowerCase();
    const region = (query?.region || '').trim().toLowerCase();
    const city = (query?.city || '').trim().toLowerCase();
    const spec = (query?.specialization || '').trim().toLowerCase();

    return workshops
      .filter((w) => w.isActive !== false)
      .filter((w) => {
        if (region && (w.region || '').toLowerCase() !== region) return false;
        if (city && (w.city || '').toLowerCase() !== city) return false;
        if (spec && !(w.specializations || '').toLowerCase().includes(spec)) {
          return false;
        }
        if (search) {
          const haystack = [
            w.companyName,
            w.fullName,
            w.address,
            w.city,
            w.region,
            w.specializations,
          ]
            .filter(Boolean)
            .join(' ')
            .toLowerCase();
          if (!haystack.includes(search)) return false;
        }
        return true;
      })
      .map((w) => ({
        id: w.id,
        companyName: w.companyName || w.fullName,
        fullName: w.fullName,
        supplierType: w.supplierType || 'workshop',
        specializations: w.specializations || '',
        region: w.region || '',
        city: w.city || '',
        address: w.address || '',
        latitude: w.latitude ?? null,
        longitude: w.longitude ?? null,
        phoneNumber: w.phoneNumber || '',
        whatsapp: w.whatsapp || '',
        avatar: w.avatar || '',
        verificationStatus: w.verificationStatus || 'pending',
      }));
  }

  // Public scrapyard directory: every active scrapyard with its car posts (newest first).
  // ponytail: returns all yards and the app filters; add server-side search/paging when yards number in the hundreds.
  async listPublicScrapyards() {
    const yards = await this.usersRepository.find({
      where: { role: UserRole.SUPPLIER, supplierType: 'scrapyard' },
      order: { createdAt: 'DESC' },
    });
    return yards
      .filter((y) => y.isActive !== false)
      .map((y) => ({
        id: y.id,
        companyName: y.companyName || y.fullName,
        region: y.region || '',
        city: y.city || '',
        address: y.address || '',
        latitude: y.latitude ?? null,
        longitude: y.longitude ?? null,
        phoneNumber: y.phoneNumber || '',
        whatsapp: y.whatsapp || '',
        avatar: y.avatar || '',
        verificationStatus: y.verificationStatus || 'pending',
        cars: y.scrapyardCars ?? [],
      }))
      // Yards with cars first, the most recently posted on top.
      .sort((a, b) => (b.cars[0]?.createdAt ?? '').localeCompare(a.cars[0]?.createdAt ?? ''));
  }

  async getPublicWorkshopProfile(id: string) {
    const user = await this.usersRepository.findOne({ where: { id } });
    if (!user || user.isActive === false) {
      throw new NotFoundException('Workshop not found');
    }
    return {
      id: user.id,
      companyName: user.companyName || user.fullName,
      fullName: user.fullName,
      supplierType: user.supplierType || 'workshop',
      specializations: user.specializations || '',
      region: user.region || '',
      city: user.city || '',
      address: user.address || '',
      latitude: user.latitude ?? null,
      longitude: user.longitude ?? null,
      phoneNumber: user.phoneNumber || '',
      whatsapp: user.whatsapp || '',
      avatar: user.avatar || '',
      verificationStatus: user.verificationStatus || 'pending',
    };
  }

  async createWorkshopMessage(
    workshopId: string,
    body: { senderName?: string; senderPhone?: string; message?: string },
  ): Promise<WorkshopMessage> {
    const workshop = await this.usersRepository.findOne({ where: { id: workshopId } });
    if (!workshop || workshop.isActive === false) {
      throw new NotFoundException('Workshop not found');
    }
    const senderName = String(body?.senderName || '').trim();
    const senderPhone = body?.senderPhone ? String(body.senderPhone).trim() : null;
    const message = String(body?.message || '').trim();

    if (!senderName) {
      throw new BadRequestException('Sender name is required');
    }
    if (!message) {
      throw new BadRequestException('Message is required');
    }

    const saved = await this.workshopMessagesRepository.save(
      this.workshopMessagesRepository.create({
        workshopId,
        senderName,
        senderPhone,
        message,
        isRead: false,
      }),
    );

    await this.notificationsService
      ?.notify(
        workshopId,
        NotificationType.NEW_OFFER,
        `رسالة جديدة للورشة من ${senderName}`,
        message.length > 80 ? `${message.slice(0, 80)}...` : message,
      )
      .catch(() => {});

    return saved;
  }

  async getWorkshopMessages(workshopId: string) {
    const messages = await this.workshopMessagesRepository.find({
      where: { workshopId },
      order: { createdAt: 'DESC' },
    });
    const unreadCount = messages.filter((m) => !m.isRead).length;
    return { messages, unreadCount };
  }

  async markWorkshopMessageRead(workshopId: string, msgId: string) {
    const msg = await this.workshopMessagesRepository.findOne({
      where: { id: msgId, workshopId },
    });
    if (!msg) throw new NotFoundException('Message not found');
    msg.isRead = true;
    return this.workshopMessagesRepository.save(msg);
  }

  async replyWorkshopMessage(workshopId: string, msgId: string, reply: string) {
    const cleanReply = String(reply || '').trim();
    if (!cleanReply) {
      throw new BadRequestException('Reply text is required');
    }
    const msg = await this.workshopMessagesRepository.findOne({
      where: { id: msgId, workshopId },
    });
    if (!msg) throw new NotFoundException('Message not found');
    msg.reply = cleanReply;
    msg.repliedAt = new Date().toISOString();
    msg.isRead = true;
    return this.workshopMessagesRepository.save(msg);
  }

  async deleteWorkshopMessage(workshopId: string, msgId: string) {
    const msg = await this.workshopMessagesRepository.findOne({
      where: { id: msgId, workshopId },
    });
    if (!msg) throw new NotFoundException('Message not found');
    await this.workshopMessagesRepository.delete({ id: msgId, workshopId });
    return { deleted: true, id: msgId };
  }
}
