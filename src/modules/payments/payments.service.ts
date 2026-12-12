import {
  Injectable,
  NotFoundException,
  BadRequestException,
  BadGatewayException,
  ServiceUnavailableException,
  Logger,
  OnModuleInit,
  Optional,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { In, Not, Repository } from 'typeorm';
import { randomBytes } from 'crypto';
import { ConfigService } from '@nestjs/config';
import {
  PaymentTransaction,
  PaymentStatus,
} from './entities/payment-transaction.entity';
import { PaymentPlan } from './entities/payment-plan.entity';
import { User } from '../users/entities/user.entity';
import { SystemConfig } from '../users/entities/system-config.entity';
import { NotificationsService } from '../notifications/notifications.service';
import { NotificationType } from '../notifications/entities/notification.entity';
import { UsersService } from '../users/users.service';
import { resultPage, sandboxCheckoutPage } from './payment-pages';

const TLYNC_TEST_URL = 'https://uat-api.tlync.ly/api/v3';
const TLYNC_LIVE_URL = 'https://api.tlync.ly/api/v3';

// Gateway settings editable from the admin dashboard (system_configs); env vars are the fallback.
const GW = { token: 'tlync.token', storeId: 'tlync.storeId', env: 'tlync.env', sandbox: 'payments.sandbox' } as const;

export interface GatewaySettingsInput {
  sandbox?: boolean;
  env?: 'test' | 'live';
  token?: string;
  storeId?: string;
}

// T-Lync receipt gateway_name values.
const GATEWAY_NAMES: Record<string, string> = { edfaly: 'إدفع لي', sadad: 'سداد', tadawul: 'تداول' };

const TEST_CARD = { phone: '091-1234567', identityCard: '666666', otp: '6666' };
const isTestCard = (d?: { otp?: string; identityCard?: string }) =>
  String(d?.otp ?? '').trim() === TEST_CARD.otp && String(d?.identityCard ?? '').trim() === TEST_CARD.identityCard;

@Injectable()
export class PaymentsService implements OnModuleInit {
  private readonly logger = new Logger(PaymentsService.name);

  constructor(
    @InjectRepository(PaymentTransaction)
    private readonly transactionRepository: Repository<PaymentTransaction>,
    @InjectRepository(PaymentPlan)
    private readonly planRepository: Repository<PaymentPlan>,
    @InjectRepository(User)
    private readonly userRepository: Repository<User>,
    private readonly notificationsService: NotificationsService,
    private readonly configService: ConfigService,
    private readonly usersService: UsersService,
    @Optional() @InjectRepository(SystemConfig) private readonly configRepo?: Repository<SystemConfig>,
  ) {}

  // Settings cached in memory with a short TTL so admin dashboard edits propagate across replicas automatically.
  private stored: Record<string, string> = {};
  private storedLoadedAt = 0;

  private async loadGatewaySettings(): Promise<void> {
    const rows = this.configRepo ? await this.configRepo.find({ where: { key: In(Object.values(GW)) } }) : [];
    this.stored = Object.fromEntries(rows.filter((r) => r.value !== '').map((r) => [r.key, r.value]));
    this.storedLoadedAt = Date.now();
  }

  private async ensureFreshGatewaySettings(): Promise<void> {
    if (!this.configRepo) return;
    if (Date.now() - this.storedLoadedAt > 15_000) {
      await this.loadGatewaySettings().catch(() => undefined);
    }
  }

  private setting(key: string, ...envKeys: string[]): string {
    return this.stored[key] || envKeys.map((k) => this.configService.get<string>(k) || '').find(Boolean) || '';
  }

  async onModuleInit() {
    await this.loadGatewaySettings().catch((e) => this.logger.warn(`Gateway settings not loaded: ${e.message}`));
    await this.seedDefaultPlansIfNeeded();
    await this.seedSearchPlansIfMissing();
    if (this.sandbox) {
      this.logger.warn('Payments are in SANDBOX mode: the test card completes payments without charging anyone');
    } else if (!this.payNetToken) {
      this.logger.error('TLYNC_BEARER_TOKEN is not set: payments are unavailable');
    }
    if (this.payNetToken) {
      this.logger.log(`T-Lync gateway: ${this.payNetApiUrl}, store id ${this.payNetStoreId ? 'set' : 'MISSING'}`);
    }
  }

  // Normal / smart search (client doc §2). The difference must be clear to the user before payment.
  private async seedSearchPlansIfMissing() {
    const plans = [
      {
        planId: 'search_normal',
        nameEn: 'Normal search',
        nameAr: 'البحث العادي',
        price: 10,
        sortOrder: 1,
        featuresEn: [
          'Unlock the store details of one offer',
          'Search direct marketplace listings',
          'Suitable for common and readily available parts',
        ],
        featuresAr: [
          'إظهار بيانات المتجر والتواصل المباشر لعرض واحد',
          'البحث في العروض المباشرة والمخزون المتاح',
          'مناسب للقطع الشائعة والمتوفرة بكثرة',
        ],
      },
      {
        planId: 'search_smart',
        nameEn: 'Smart search',
        nameAr: 'البحث الذكي',
        price: 20,
        sortOrder: 2,
        isPopular: true,
        featuresEn: [
          'Unlock the store details of one offer',
          'Advanced compatibility matching across store network',
          'Priority store alerts and fast response',
          'Ideal for rare or specific parts',
        ],
        featuresAr: [
          'إظهار بيانات المتجر والتواصل المباشر لعرض واحد',
          'مطابقة ذكية متقدمة مع شبكة المتاجر وتدقيق التوافق',
          'أولوية إرسال وتنبيه المتاجر وسرعة الردود',
          'مناسب للقطع النادرة التي تتطلب دقة عالية',
        ],
      },
    ];
    try {
      for (const plan of plans) {
        const existing = await this.planRepository.findOne({ where: { planId: plan.planId } });
        if (!existing) {
          await this.planRepository.save(
            this.planRepository.create({ ...plan, currency: 'LYD', points: 0, isPopular: plan.isPopular ?? false, isActive: true }),
          );
        } else {
          // Never overwrite admin-customized names, prices, or features if already present
          let updated = false;
          if (!existing.currency || existing.currency === 'USD') {
            existing.currency = 'LYD';
            updated = true;
          }
          if (!existing.featuresAr || existing.featuresAr.length === 0) {
            existing.featuresAr = plan.featuresAr;
            updated = true;
          }
          if (!existing.featuresEn || existing.featuresEn.length === 0) {
            existing.featuresEn = plan.featuresEn;
            updated = true;
          }
          if (updated) {
            await this.planRepository.save(existing);
          }
        }
      }
    } catch (e: any) {
      this.logger.warn(`Search plans seed warning: ${e.message}`);
    }
  }

  private async seedDefaultPlansIfNeeded() {
    try {
      const defaultPointsPlans = [
        {
          planId: 'basic',
          nameEn: '50 Points Package',
          nameAr: 'باقة 50 نقطة',
          price: 25,
          currency: 'LYD',
          points: 50,
          isPopular: false,
          isActive: true,
          featuresEn: ['50 instant reward points added', 'Enables unlocking 2 store contacts', 'Valid with no expiration date'],
          featuresAr: ['إضافة 50 نقطة فورية لرصيد المحفظة', 'تتيح فتح بيانات التواصل لمتجرين إضافيين', 'صالحة لجميع الخدمات وبدون تاريخ انتهاء'],
          sortOrder: 3,
        },
        {
          planId: 'pro',
          nameEn: '120 Points Package',
          nameAr: 'باقة 120 نقطة',
          price: 50,
          currency: 'LYD',
          points: 120,
          isPopular: true,
          isActive: true,
          featuresEn: ['120 points added (includes 20 bonus)', 'Enables unlocking 5 store contacts', 'Priority support and store alerts'],
          featuresAr: ['إضافة 120 نقطة (شاملة 20 نقطة مكافأة)', 'تتيح فتح بيانات التواصل لـ 5 متاجر', 'أولوية الدعم الفني وسرعة الردود'],
          sortOrder: 4,
        },
        {
          planId: 'elite',
          nameEn: '300 Points Package',
          nameAr: 'باقة 300 نقطة',
          price: 100,
          currency: 'LYD',
          points: 300,
          isPopular: false,
          isActive: true,
          featuresEn: ['300 points added (includes 50 bonus)', 'Enables unlocking 12 store contacts', 'Best value for workshops & companies'],
          featuresAr: ['إضافة 300 نقطة (شاملة 50 نقطة مكافأة)', 'تتيح فتح بيانات التواصل لـ 12 متجراً', 'أفضل توفير وقيمة للورش والمستخدم الدائم'],
          sortOrder: 5,
        },
      ];

      for (const planData of defaultPointsPlans) {
        const existing = await this.planRepository.findOne({ where: { planId: planData.planId } });
        if (!existing) {
          await this.planRepository.save(this.planRepository.create(planData));
        } else if (existing.currency === 'USD' || !existing.currency || existing.price < 1 || existing.price === 9.99 || existing.price === 19.99 || existing.price === 39.99) {
          existing.nameAr = planData.nameAr;
          existing.nameEn = planData.nameEn;
          existing.price = planData.price;
          existing.currency = 'LYD';
          existing.points = planData.points;
          existing.sortOrder = planData.sortOrder;
          existing.featuresAr = planData.featuresAr;
          existing.featuresEn = planData.featuresEn;
          await this.planRepository.save(existing);
        }
      }
    } catch (e: any) {
      this.logger.warn(`Default plans seed check warning: ${e.message}`);
    }
  }

  // T-Lync: test server takes a UAT dashboard token, live server a live token.
  private get payNetApiUrl(): string {
    const env = this.stored[GW.env];
    if (env === 'live') return TLYNC_LIVE_URL;
    if (env === 'test') return TLYNC_TEST_URL;
    const raw =
      this.setting('', 'TLYNC_API_URL', 'PAY_NET_API_URL') ||
      (process.env.NODE_ENV === 'production' && !this.sandbox ? TLYNC_LIVE_URL : TLYNC_TEST_URL);
    return raw.replace(/\/+$/, '');
  }

  private get payNetStoreId(): string {
    return this.setting(GW.storeId, 'TLYNC_STORE_ID', 'PAY_NET_STORE_ID');
  }

  private get payNetToken(): string {
    return this.setting(GW.token, 'TLYNC_BEARER_TOKEN', 'PAY_NET_BEARER_TOKEN');
  }

  // Test card accepted, no real money. Never on by default in production: it would hand out paid searches for free.
  private get sandbox(): boolean {
    const flag = this.setting(GW.sandbox, 'PAYMENTS_SANDBOX');
    return flag ? flag === 'true' : !this.payNetToken && process.env.NODE_ENV !== 'production';
  }

  // --- Admin: payment gateway settings ---

  getGatewaySettingsView(requestOrigin?: string) {
    const token = this.payNetToken;
    const apiUrl = this.payNetApiUrl;
    const storeId = this.payNetStoreId;
    const ready = !!token && !!storeId;
    const base = this.apiBase(requestOrigin);
    return {
      sandbox: this.sandbox,
      env: apiUrl === TLYNC_LIVE_URL ? 'live' : apiUrl === TLYNC_TEST_URL ? 'test' : 'custom',
      apiUrl,
      storeId,
      tokenSet: !!token,
      tokenHint: token ? `••••${token.slice(-6)}` : '',
      ready,
      status: this.sandbox ? 'sandbox' : ready ? 'active' : 'disabled',
      source: Object.keys(this.stored).length ? 'admin' : 'env',
      callbackUrl: `${base}/payments/webhook`,
      returnUrl: `${base}/payments/redirect`,
    };
  }

  async saveGatewaySettings(input: GatewaySettingsInput, requestOrigin?: string) {
    if (!this.configRepo) throw new BadRequestException('Settings storage unavailable');
    const save = (key: string, value: string) => this.configRepo!.save({ key, value });
    if (input.env !== undefined) {
      if (input.env !== 'test' && input.env !== 'live') throw new BadRequestException('env must be test or live');
      await save(GW.env, input.env);
    }
    if (input.sandbox !== undefined) await save(GW.sandbox, String(input.sandbox === true));
    if (typeof input.token === 'string' && input.token.trim()) await save(GW.token, input.token.trim());
    if (typeof input.storeId === 'string') await save(GW.storeId, input.storeId.trim()); // empty = back to env
    await this.loadGatewaySettings();
    this.logger.log(`Payment gateway settings updated from admin: ${JSON.stringify({ ...this.getGatewaySettingsView(), callbackUrl: undefined, returnUrl: undefined })}`);
    return this.getGatewaySettingsView(requestOrigin);
  }

  // Checks the token against T-Lync with a receipt lookup for a made-up reference: nothing is created or charged.
  async testGatewayConnection() {
    if (!this.payNetToken) throw new BadRequestException('أدخل رمز الوصول (Token) أولاً');
    const apiUrl = this.payNetApiUrl;
    try {
      const res = await this.callGateway('/receipt/transaction', {
        store_id: this.payNetStoreId,
        custom_ref: `SPURGO-CONNECTION-TEST-${Date.now()}`,
      });
      const text = await res.text();
      let reply = text.slice(0, 300);
      try {
        const j = JSON.parse(text);
        reply = String(j.message || j.result || reply);
      } catch {}
      return { ok: res.status !== 401 && res.status !== 403 && res.status < 500, httpStatus: res.status, reply, apiUrl };
    } catch (e: any) {
      return { ok: false, httpStatus: 0, reply: e.message, apiUrl };
    }
  }

  // Public base URL of this API, including the global /api prefix (the gateway calls back on it).
  private apiBase(requestOrigin?: string): string {
    const raw = (this.configService.get<string>('APP_BACKEND_URL') || requestOrigin || '').replace(/\/+$/, '');
    return /\/api$/.test(raw) ? raw : `${raw}/api`;
  }

  // T-Lync expects form fields (application/x-www-form-urlencoded) and Accept: application/json on every call.
  // ponytail: T-Lync allows 30 calls/min per endpoint per token; a busy minute just leaves payments PENDING until the next check.
  private callGateway(path: string, body: Record<string, string | number>): Promise<Response> {
    return fetch(`${this.payNetApiUrl}${path}`, {
      method: 'POST',
      headers: {
        Accept: 'application/json',
        'Content-Type': 'application/x-www-form-urlencoded',
        Authorization: `Bearer ${this.payNetToken}`,
      },
      body: new URLSearchParams(Object.entries(body).map(([k, v]) => [k, String(v)])),
      signal: AbortSignal.timeout(15_000),
    });
  }

  // --- Dynamic Payment Plans Management (Admin & Client) ---

  async getActivePlans(): Promise<PaymentPlan[]> {
    const plans = await this.planRepository.find({
      where: { isActive: true },
      order: { sortOrder: 'ASC', createdAt: 'ASC' },
    });
    // Sanitize any legacy records to ensure Libyan Dinar (LYD) currency and clean prices
    for (const p of plans) {
      if (p.currency === 'USD' || !p.currency || p.price === 9.99 || p.price === 19.99 || p.price === 39.99) {
        p.currency = 'LYD';
        if (p.planId === 'basic') {
          p.nameAr = 'باقة 50 نقطة';
          p.nameEn = '50 Points Package';
          p.price = 25;
          p.points = 50;
          p.sortOrder = 3;
        } else if (p.planId === 'pro') {
          p.nameAr = 'باقة 120 نقطة';
          p.nameEn = '120 Points Package';
          p.price = 50;
          p.points = 120;
          p.sortOrder = 4;
        } else if (p.planId === 'elite') {
          p.nameAr = 'باقة 300 نقطة';
          p.nameEn = '300 Points Package';
          p.price = 100;
          p.points = 300;
          p.sortOrder = 5;
        }
        await this.planRepository.save(p).catch(() => {});
      }
      if (!Array.isArray(p.featuresAr)) p.featuresAr = p.featuresAr ? [p.featuresAr] : [];
      if (!Array.isArray(p.featuresEn)) p.featuresEn = p.featuresEn ? [p.featuresEn] : [];
    }
    return plans.sort((a, b) => (a.sortOrder ?? 0) - (b.sortOrder ?? 0));
  }

  async getAllPlansForAdmin(): Promise<PaymentPlan[]> {
    return this.planRepository.find({
      order: { sortOrder: 'ASC', createdAt: 'ASC' },
    });
  }

  async createPlan(data: Partial<PaymentPlan>): Promise<PaymentPlan> {
    if (!data.planId || !data.nameEn || !data.nameAr || data.price === undefined || data.points === undefined) {
      throw new BadRequestException('planId, nameEn, nameAr, price, and points are required');
    }
    const existing = await this.planRepository.findOne({ where: { planId: data.planId } });
    if (existing) {
      throw new BadRequestException(`Plan with planId '${data.planId}' already exists`);
    }
    const plan = this.planRepository.create(data);
    return this.planRepository.save(plan);
  }

  async updatePlan(id: string, data: Partial<PaymentPlan>): Promise<PaymentPlan> {
    const plan = await this.planRepository.findOne({ where: { id } });
    if (!plan) {
      throw new NotFoundException('Plan not found');
    }
    Object.assign(plan, data);
    return this.planRepository.save(plan);
  }

  async deletePlan(id: string): Promise<{ success: boolean }> {
    const plan = await this.planRepository.findOne({ where: { id } });
    if (!plan) {
      throw new NotFoundException('Plan not found');
    }
    await this.planRepository.remove(plan);
    return { success: true };
  }

  // --- Payment lifecycle ---

  async initiatePayment(
    userId: string,
    planId: string,
    customPhone?: string,
    paymentMethod?: string,
    requestOrigin?: string,
  ): Promise<any> {
    const user = await this.userRepository.findOne({ where: { id: userId } });
    if (!user) {
      throw new NotFoundException('User not found');
    }

    const dbPlan = await this.planRepository.findOne({
      where: { planId: planId?.toLowerCase() },
    });

    // Price and points always come from the DB plan; client-sent amounts are ignored (they were tamperable).
    if (!dbPlan || !dbPlan.isActive) {
      throw new BadRequestException(`Plan '${planId}' not found`);
    }
    await this.ensureFreshGatewaySettings();
    if (!this.payNetToken && !this.sandbox) {
      throw new ServiceUnavailableException('خدمة الدفع غير متاحة حالياً');
    }
    const { points, price: amountLYD, nameEn: planNameEn, nameAr: planNameAr } = dbPlan;

    const rawPhone = (customPhone || user.phoneNumber || (this.sandbox ? TEST_CARD.phone : '')).trim();
    // Normalize Libyan mobile numbers for T-Lync (strip hyphens/spaces/+218 → 09XXXXXXXX)
    let phone = rawPhone.replace(/\D+/g, '');
    if (phone.startsWith('00218')) phone = `0${phone.slice(5)}`;
    else if (phone.startsWith('218') && phone.length >= 12) phone = `0${phone.slice(3)}`;
    else if (phone.startsWith('9') && phone.length === 9) phone = `0${phone}`;
    if (!phone) {
      throw new BadRequestException('رقم الهاتف مطلوب لإتمام الدفع');
    }

    const customRef = `PAY-${Date.now()}-${randomBytes(5).toString('hex').toUpperCase()}`;
    const chosenMethod = paymentMethod || 'edfaly';
    const transaction = await this.transactionRepository.save(
      this.transactionRepository.create({
        customRef,
        user,
        amount: amountLYD,
        pointsCredited: points,
        planId: dbPlan.planId,
        paymentMethod: chosenMethod,
        status: PaymentStatus.PENDING,
      }),
    );

    if (!user.activePlan || user.activePlan === 'free') {
      await this.userRepository.update(user.id, {
        activePlan: dbPlan.planId,
        activePlanStatus: PaymentStatus.PENDING,
      });
    }

    const base = this.apiBase(requestOrigin);
    let checkoutUrl: string | undefined;
    let gatewayReason = '';
    if (this.payNetToken) {
      try {
        const res = await this.callGateway('/payment/initiate', {
          id: this.payNetStoreId,
          amount: Number(amountLYD),
          phone,
          email: user.email || 'customer@spurgo.com',
          backend_url: `${base}/payments/webhook`,
          frontend_url: `${base}/payments/redirect?customRef=${customRef}`,
          custom_ref: customRef,
        });
        const body = await res.text();
        let parsed: any = null;
        try {
          parsed = JSON.parse(body);
        } catch {}
        const rawUrl = parsed?.url || parsed?.data?.url;
        if (res.ok && typeof rawUrl === 'string' && rawUrl.trim()) {
          checkoutUrl = rawUrl.trim();
        }
        if (!checkoutUrl) {
          let detail = '';
          if (parsed?.errors && typeof parsed.errors === 'object' && !Array.isArray(parsed.errors)) {
            detail = Object.entries(parsed.errors)
              .map(([k, v]) => `${k}: ${Array.isArray(v) ? v.join(', ') : String(v)}`)
              .join(' | ');
          }
          const msg = detail || parsed?.message || parsed?.error || '';
          gatewayReason = msg ? String(msg).slice(0, 180) : `HTTP ${res.status}`;
          this.logger.error(`T-Lync initiate ${customRef}: HTTP ${res.status} ${body.slice(0, 300)}`);
        }
      } catch (e: any) {
        gatewayReason = e?.message ? String(e.message).slice(0, 180) : '';
        this.logger.error(`T-Lync initiate ${customRef}: ${e.message}`);
      }
    }
    if (!checkoutUrl && this.sandbox) {
      checkoutUrl = `${base}/payments/edfaly/checkout/${customRef}?phone=${encodeURIComponent(phone)}`;
    }
    if (!checkoutUrl) {
      await this.transactionRepository.update(
        { id: transaction.id, status: PaymentStatus.PENDING },
        { status: PaymentStatus.FAILED },
      );
      throw new BadGatewayException(
        gatewayReason
          ? `تعذر الاتصال ببوابة الدفع: ${gatewayReason}`
          : 'تعذر الاتصال ببوابة الدفع، حاول مرة أخرى بعد قليل',
      );
    }

    return {
      success: true,
      customRef,
      checkoutUrl,
      amount: amountLYD,
      points,
      planNameEn,
      planNameAr,
      paymentMethod: chosenMethod,
      sandbox: this.sandbox,
      ...(this.sandbox ? { testCredentials: { method: 'Edfaly (إدفع لي)', ...TEST_CARD } } : {}),
    };
  }

  // The body is unauthenticated, so it only tells us which payment to look up: the gateway's receipt decides.
  async handleWebhook(body: any): Promise<any> {
    const customRef = body?.custom_ref || body?.customRef;
    if (!customRef) {
      return { status: 'ignored', reason: 'Missing custom_ref' };
    }
    const transaction = await this.transactionRepository.findOne({
      where: { customRef: String(customRef) },
      relations: ['user'],
    });
    if (!transaction) {
      this.logger.warn(`Webhook transaction not found for ref: ${customRef}`);
      return { status: 'ignored', reason: 'Transaction not found' };
    }
    if (transaction.status === PaymentStatus.COMPLETED) {
      return { status: 'already_completed', customRef };
    }

    if (await this.confirmWithGateway(transaction)) {
      return { status: 'processed', customRef, transactionStatus: transaction.status };
    }

    const claimsSuccess = [body.result, body.status].some((v) => v === 'success' || v === 'COMPLETED');
    if (claimsSuccess) {
      if (this.sandbox && !this.payNetToken) {
        transaction.rawWebhookPayload = body;
        transaction.paymentMethod = body.payment_method || body.gateway || transaction.paymentMethod;
        transaction.gatewayRef = body.our_ref || body.reference || body.gateway_ref;
        await this.completeTransaction(transaction);
        return { status: 'processed', customRef, transactionStatus: transaction.status };
      }
      this.logger.warn(`Payment ${customRef} not confirmed by the gateway, left ${transaction.status}`);
      return { status: 'unverified', customRef };
    }

    await this.transactionRepository.update(
      { id: transaction.id, status: PaymentStatus.PENDING },
      { status: PaymentStatus.FAILED, rawWebhookPayload: body },
    );
    return { status: 'processed', customRef, transactionStatus: PaymentStatus.FAILED };
  }

  // Asks T-Lync whether this payment was really made, for the full amount; completes it if so.
  private async confirmWithGateway(transaction: PaymentTransaction): Promise<boolean> {
    if (!this.payNetToken) return false;
    let receipt: any = null;
    try {
      const res = await this.callGateway('/receipt/transaction', {
        store_id: this.payNetStoreId,
        custom_ref: transaction.customRef,
      });
      receipt = res.ok ? await res.json() : null;
    } catch (e: any) {
      this.logger.warn(`T-Lync receipt ${transaction.customRef}: ${e.message}`);
    }
    if (receipt?.result !== 'success') return false;

    const { amount, custom_ref, gateway_ref, reference, notes_to_shop } = receipt.data || {};
    // The receipt also answers for transactions that exist but are not paid: only a paid one carries the
    // gateway's reference, and its payment_status reads "تم استكمال سداد القيمة".
    const paymentStatus = String(notes_to_shop?.payment_status ?? notes_to_shop ?? '');
    if (!gateway_ref && !reference) {
      this.logger.warn(`Payment ${transaction.customRef}: receipt has no gateway reference yet (not paid)`);
      return false;
    }
    if (/لم|غير|فشل|ملغ|معلق|انتظار|pending|fail|cancel|incomplete|not\s/i.test(paymentStatus)) {
      this.logger.warn(`Payment ${transaction.customRef}: gateway status "${paymentStatus}"`);
      return false;
    }
    if (amount != null && !(Number(amount) >= transaction.amount - 0.001)) {
      this.logger.error(`Payment ${transaction.customRef}: paid ${amount}, expected ${transaction.amount}`);
      return false;
    }
    if (custom_ref != null && String(custom_ref) !== transaction.customRef) {
      this.logger.error(`Payment ${transaction.customRef}: receipt is for ${custom_ref}`);
      return false;
    }

    transaction.rawWebhookPayload = receipt;
    transaction.paymentMethod = receipt.data?.gateway_name || receipt.data?.gateway || transaction.paymentMethod || 'edfaly';
    transaction.gatewayRef = gateway_ref || reference || transaction.gatewayRef;
    await this.completeTransaction(transaction);
    return true;
  }

  // Webhook, redirect and the app can all confirm the same payment at once: only the call that flips the status credits it.
  private async completeTransaction(transaction: PaymentTransaction): Promise<void> {
    const { affected } = await this.transactionRepository.update(
      { id: transaction.id, status: Not(PaymentStatus.COMPLETED) },
      {
        status: PaymentStatus.COMPLETED,
        paymentMethod: transaction.paymentMethod,
        gatewayRef: transaction.gatewayRef,
        rawWebhookPayload: transaction.rawWebhookPayload,
      },
    );
    transaction.status = PaymentStatus.COMPLETED;
    const { user, customRef: ref } = transaction;
    if (!affected || !user) return;

    try {
      if (transaction.pointsCredited > 0) {
        await this.usersService.addLedger(user.id, transaction.pointsCredited, 'purchase', { ref });
      }
      await this.usersService.award(user.id, 'paid', { ref }); // "10 points after a paid subscription"
      await this.userRepository.update(user.id, {
        activePlan: transaction.planId,
        activePlanStatus: PaymentStatus.COMPLETED,
      });
    } catch (e) {
      // Reopen so the next confirmation retries; the ledger pays each ref only once.
      transaction.status = PaymentStatus.PENDING;
      await this.transactionRepository.update({ id: transaction.id }, { status: PaymentStatus.PENDING });
      throw e;
    }

    this.logger.log(`Completed payment ${ref} via ${transaction.paymentMethod} for user ${user.id}`);
    await this.notificationsService.notify(
      user.id,
      NotificationType.PAYMENT_SUCCESS,
      'تم الدفع بنجاح',
      `تم تأكيد دفع ${transaction.amount} د.ل عبر ${GATEWAY_NAMES[String(transaction.paymentMethod).toLowerCase()] || 'بوابة الدفع'}.${transaction.pointsCredited > 0 ? ` أُضيفت ${transaction.pointsCredited} نقطة إلى محفظتك.` : ''}`,
      {
        customRef: ref,
        points: String(transaction.pointsCredited),
        planId: transaction.planId,
        gateway: String(transaction.paymentMethod || ''),
      },
    ).catch((e: any) => this.logger.warn(`Payment ${ref} notification failed: ${e?.message}`)); // paid stays paid
  }

  private async findOwnTransaction(customRef: string, userId: string): Promise<PaymentTransaction> {
    const transaction = await this.transactionRepository.findOne({
      where: { customRef },
      relations: ['user'],
    });
    if (!transaction) {
      throw new NotFoundException('Transaction not found');
    }
    if (transaction.user?.id !== userId) {
      throw new BadRequestException('Unauthorized transaction access');
    }
    return transaction;
  }

  private async completeWithTestCard(transaction: PaymentTransaction): Promise<void> {
    transaction.paymentMethod = 'edfaly';
    transaction.gatewayRef = `EDFALY-TEST-${Date.now()}`;
    await this.completeTransaction(transaction);
  }

  // In-app verification endpoint called by the Flutter app
  async verifyTransaction(
    customRef: string,
    userId: string,
    testData?: { otp?: string; identityCard?: string; phone?: string },
  ): Promise<any> {
    const transaction = await this.findOwnTransaction(customRef, userId);
    if (transaction.status !== PaymentStatus.COMPLETED) {
      if (this.sandbox && isTestCard(testData)) {
        await this.completeWithTestCard(transaction);
      } else {
        await this.confirmWithGateway(transaction);
      }
    }
    const success = transaction.status === PaymentStatus.COMPLETED;
    return {
      success,
      status: transaction.status,
      message: success ? 'Payment completed' : 'Payment is still pending completion',
      ...(success
        ? {
            amount: transaction.amount,
            pointsCredited: transaction.pointsCredited,
            paymentMethod: transaction.paymentMethod || 'edfaly',
          }
        : {}),
    };
  }

  async getTransactionStatus(customRef: string, userId: string): Promise<any> {
    const transaction = await this.findOwnTransaction(customRef, userId);
    // Covers a webhook that never arrived: "check payment" in the app always gets the gateway's answer.
    if (transaction.status !== PaymentStatus.COMPLETED) await this.confirmWithGateway(transaction);
    return {
      customRef: transaction.customRef,
      status: transaction.status,
      amount: transaction.amount,
      pointsCredited: transaction.pointsCredited,
      planId: transaction.planId,
      paymentMethod: transaction.paymentMethod,
      updatedAt: transaction.updatedAt,
    };
  }

  // --- Browser pages ---

  // Where the gateway sends the customer back.
  async renderRedirect(customRef: string): Promise<string> {
    const transaction = customRef
      ? await this.transactionRepository.findOne({ where: { customRef: String(customRef) }, relations: ['user'] })
      : null;
    if (!transaction) return resultPage('failed', 'لم يتم العثور على مرجع الدفع المطلوب.');
    if (transaction.status !== PaymentStatus.COMPLETED) await this.confirmWithGateway(transaction);
    if (transaction.status === PaymentStatus.COMPLETED) {
      return resultPage('success', `تم سداد ${transaction.amount} د.ل وتفعيل الباقة في حسابك.`, transaction.customRef);
    }
    if (transaction.status === PaymentStatus.PENDING) {
      return resultPage('pending', 'لم يصلنا تأكيد الدفع بعد. ارجع إلى التطبيق واضغط «التحقق من الدفع».', transaction.customRef);
    }
    return resultPage('failed', 'لم يتم تأكيد الدفع. يمكنك إعادة المحاولة من التطبيق، وإذا تم خصم المبلغ من حسابك فتواصل مع الدعم.', transaction.customRef);
  }

  async renderEdfalyHostedPage(customRef: string, phone?: string): Promise<string> {
    const transaction = await this.transactionRepository.findOne({ where: { customRef }, relations: ['user'] });
    if (!this.sandbox || !transaction || transaction.status === PaymentStatus.COMPLETED) {
      return this.renderRedirect(customRef);
    }
    return sandboxCheckoutPage(transaction, phone || transaction.user?.phoneNumber || TEST_CARD.phone);
  }

  async processEdfalyForm(body: any): Promise<string> {
    if (!this.sandbox) throw new NotFoundException();
    const customRef = String(body?.customRef || '');
    const transaction = await this.transactionRepository.findOne({ where: { customRef }, relations: ['user'] });
    if (!transaction) return resultPage('failed', 'لم يتم العثور على مرجع الدفع المطلوب.');
    if (!isTestCard(body)) return resultPage('failed', 'بيانات البطاقة غير صحيحة.', customRef);
    if (transaction.status !== PaymentStatus.COMPLETED) await this.completeWithTestCard(transaction);
    return this.renderRedirect(customRef);
  }

  async getTransactionsForAdmin(status: string | undefined, page: number, limit: number) {
    const where = status ? { status: status as PaymentStatus } : {};
    const [rows, total] = await this.transactionRepository.findAndCount({
      where,
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: Math.min(limit, 100),
    });
    const all = await this.transactionRepository.find({ select: ['status', 'amount'] as any, loadEagerRelations: false });
    const summary = { revenue: 0, completed: 0, pending: 0, failed: 0 };
    for (const t of all) {
      if (t.status === PaymentStatus.COMPLETED) {
        summary.completed++;
        summary.revenue += Number(t.amount) || 0;
      } else if (t.status === PaymentStatus.PENDING) summary.pending++;
      else summary.failed++;
    }
    summary.revenue = Math.round(summary.revenue * 100) / 100;
    return {
      total,
      page,
      summary,
      data: rows.map((t) => ({
        id: t.id,
        customRef: t.customRef,
        amount: t.amount,
        planId: t.planId,
        pointsCredited: t.pointsCredited,
        status: t.status,
        paymentMethod: t.paymentMethod,
        usedAt: t.usedAt,
        createdAt: t.createdAt,
        user: t.user ? { id: t.user.id, fullName: t.user.fullName, email: t.user.email, phoneNumber: t.user.phoneNumber } : null,
      })),
    };
  }
}
