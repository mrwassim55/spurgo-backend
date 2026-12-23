import { createHmac } from 'crypto';
import { PaymentsService } from './payments.service';
import { PaymentStatus } from './entities/payment-transaction.entity';

const CARD = { otp: '6666', identityCard: '666666' };
// What a completed receipt carries (T-Lync docs), on top of amount / custom_ref.
const PAID = { gateway_name: 'edfaly', gateway_ref: 'GW-1', reference: 'R-1', notes_to_shop: { payment_status: 'تم استكمال سداد القيمة' } };
const REF = 'PAY-1-ABC';

describe('PaymentsService', () => {
  let env: Record<string, string>;
  let tx: any;
  let txRepo: any, userRepo: any, users: any, notifications: any, fetchMock: jest.Mock;
  let service: PaymentsService;
  const originalFetch = global.fetch;

  const gateway = (body: any, status = 200) =>
    fetchMock.mockResolvedValue({
      ok: status < 400, status, json: async () => body, text: async () => JSON.stringify(body),
    });

  const live = () => Object.assign(env, { TLYNC_BEARER_TOKEN: 'secret', TLYNC_STORE_ID: 'store' });
  const production = () => Object.assign(env, { PAYMENTS_SANDBOX: 'false' });

  beforeEach(() => {
    env = { APP_BACKEND_URL: 'https://back.test' };
    tx = {
      id: 'tx-1', customRef: REF, status: PaymentStatus.PENDING, amount: 20, pointsCredited: 50,
      planId: 'search_smart', user: { id: 'u-1', email: 'u@x.y' },
    };
    txRepo = {
      create: jest.fn((d) => ({ ...d, id: 'tx-1' })),
      save: jest.fn(async (d) => (tx = { ...tx, ...d })),
      findOne: jest.fn(async () => ({ ...tx })), // a fresh copy per call, like the DB
      // Conditional UPDATE, as the DB does it: only the first caller flips the status.
      update: jest.fn(async (where, set) => {
        if (where.status && tx.status === (where.status.value ?? null)) return { affected: 0 };
        if (typeof where.status === 'string' && tx.status !== where.status) return { affected: 0 };
        tx = { ...tx, ...set };
        return { affected: 1 };
      }),
    };
    userRepo = {
      findOne: jest.fn(async () => ({ id: 'u-1', email: 'u@x.y', phoneNumber: '+218912345678' })),
      update: jest.fn(),
    };
    users = { addLedger: jest.fn() };
    notifications = { notify: jest.fn(async () => ({})) };
    fetchMock = jest.fn();
    global.fetch = fetchMock as any;
    const planRepo: any = {
      findOne: async ({ where }: any) =>
        ({
          search_smart: { planId: 'search_smart', price: 20, points: 50, isActive: true },
          basic: { planId: 'basic', price: 25, points: 50, isActive: true },
        })[where.planId as string] ?? null,
    };
    service = new PaymentsService(
      txRepo, planRepo, userRepo, notifications, { get: (k: string) => env[k] } as any, users,
    );
  });
  afterAll(() => {
    global.fetch = originalFetch;
  });

  const expectCreditedOnce = () => {
    expect(tx.status).toBe(PaymentStatus.COMPLETED);
    expect(users.addLedger).toHaveBeenCalledTimes(1);
    expect(users.addLedger).toHaveBeenCalledWith('u-1', 50, 'purchase', { ref: REF });
  };
  const expectNotPaid = () => {
    expect(tx.status).not.toBe(PaymentStatus.COMPLETED);
    expect(users.addLedger).not.toHaveBeenCalled();
  };

  describe('initiate', () => {
    it('rejects an unknown plan', async () => {
      await expect(service.initiatePayment('u-1', 'nope')).rejects.toThrow(/not found/);
    });

    it('refuses a retired points package', async () => {
      await expect(service.initiatePayment('u-1', 'basic')).rejects.toThrow(/not found/);
    });

    it('sandbox: returns the test page, under /api', async () => {
      const r = await service.initiatePayment('u-1', 'search_smart');
      expect(r.checkoutUrl).toMatch(/^https:\/\/back\.test\/api\/payments\/edfaly\/checkout\/PAY-/);
      expect(r).toMatchObject({ sandbox: true, amount: 20, testCredentials: CARD });
      expect(fetchMock).not.toHaveBeenCalled();
    });

    it('falls back to the request origin when APP_BACKEND_URL is unset, without doubling /api', async () => {
      delete env.APP_BACKEND_URL;
      expect((await service.initiatePayment('u-1', 'search_smart', undefined, undefined, 'http://h:1')).checkoutUrl)
        .toMatch(/^http:\/\/h:1\/api\/payments/);
      env.APP_BACKEND_URL = 'https://back.test/api/';
      expect((await service.initiatePayment('u-1', 'search_smart')).checkoutUrl).toMatch(/^https:\/\/back\.test\/api\/payments/);
    });

    it('live: uses the gateway URL, reachable callbacks, and leaks no test card', async () => {
      live();
      gateway({ result: 'success', url: 'https://gw/pay' });
      const r = await service.initiatePayment('u-1', 'search_smart');
      expect(r.checkoutUrl).toBe('https://gw/pay');
      expect(r.sandbox).toBe(false);
      expect(r.testCredentials).toBeUndefined();
      const [url, init] = fetchMock.mock.calls[0];
      expect(url).toBe('https://uat-api.tlync.ly/api/v3/payment/initiate');
      expect(init.headers).toMatchObject({ Accept: 'application/json', 'Content-Type': 'application/x-www-form-urlencoded', Authorization: 'Bearer secret' });
      const body = Object.fromEntries(init.body as URLSearchParams);
      expect(body).toMatchObject({ id: 'store', amount: '20', backend_url: 'https://back.test/api/payments/webhook' });
      expect(body.frontend_url).toContain('https://back.test/api/payments/redirect?customRef=PAY-');
    });

    it('live: a gateway failure is an error, never the test page', async () => {
      live();
      gateway({ message: 'Authentication Failed' }, 401);
      await expect(service.initiatePayment('u-1', 'search_smart')).rejects.toThrow(/بوابة الدفع/);
      expect(tx.status).toBe(PaymentStatus.FAILED);
    });

    it('production defaults to the live T-Lync server, sandbox and dev to UAT', async () => {
      const prev = process.env.NODE_ENV;
      try {
        process.env.NODE_ENV = 'production';
        live();
        gateway({ result: 'success', url: 'https://gw/pay' });
        await service.initiatePayment('u-1', 'search_smart');
        expect(fetchMock.mock.calls[0][0]).toBe('https://api.tlync.ly/api/v3/payment/initiate');
        env.PAYMENTS_SANDBOX = 'true';
        await service.initiatePayment('u-1', 'search_smart');
        expect(fetchMock.mock.calls[1][0]).toBe('https://uat-api.tlync.ly/api/v3/payment/initiate');
        env.TLYNC_API_URL = 'https://custom.tlync.ly/api/v3/';
        await service.initiatePayment('u-1', 'search_smart');
        expect(fetchMock.mock.calls[2][0]).toBe('https://custom.tlync.ly/api/v3/payment/initiate');
      } finally {
        process.env.NODE_ENV = prev;
      }
    });

    it('production without a gateway token refuses to take payments', async () => {
      production();
      await expect(service.initiatePayment('u-1', 'search_smart')).rejects.toThrow(/غير متاحة/);
      expect(txRepo.save).not.toHaveBeenCalled();
    });
  });

  describe('test card', () => {
    it('completes in sandbox, from the app and from the page', async () => {
      expect((await service.verifyTransaction(REF, 'u-1', CARD)).success).toBe(true);
      expectCreditedOnce();
      expect(await service.processEdfalyForm({ customRef: REF, ...CARD })).toContain('تم الدفع بنجاح');
      expectCreditedOnce();
    });

    it('a wrong card, or just the test phone, does not pay', async () => {
      await service.verifyTransaction(REF, 'u-1', { phone: '091-1234567' });
      await service.processEdfalyForm({ customRef: REF, phone: '0911234567', otp: '1', identityCard: '2' });
      expectNotPaid();
    });

    it.each([['live', live], ['production', production]])('is refused in %s mode', async (_n, mode) => {
      mode();
      gateway({ result: 'failed' });
      expect((await service.verifyTransaction(REF, 'u-1', CARD)).success).toBe(false);
      await expect(service.processEdfalyForm({ customRef: REF, ...CARD })).rejects.toThrow();
      expect(await service.renderEdfalyHostedPage(REF)).not.toContain('666666');
      expectNotPaid();
    });

    it("cannot be used on someone else's payment", async () => {
      await expect(service.verifyTransaction(REF, 'other', CARD)).rejects.toThrow(/Unauthorized/);
      expectNotPaid();
    });
  });

  describe('confirmation', () => {
    const claim = { custom_ref: REF, result: 'success' };

    it('a webhook alone is never trusted in live or production mode', async () => {
      live();
      gateway({ result: 'failed' });
      expect((await service.handleWebhook(claim)).status).toBe('unverified');
      delete env.TLYNC_BEARER_TOKEN;
      production();
      expect((await service.handleWebhook(claim)).status).toBe('unverified');
      expectNotPaid();
    });

    it('completes when the gateway confirms the full amount', async () => {
      live();
      gateway({ result: 'success', data: { ...PAID, amount: '20.000', custom_ref: REF, gateway_name: 'sadad' } });
      expect((await service.handleWebhook(claim)).status).toBe('processed');
      expectCreditedOnce();
      expect(tx.paymentMethod).toBe('sadad');
      expect(tx.gatewayRef).toBe('GW-1');
      expect(notifications.notify.mock.calls[0][3]).toContain('سداد');
      const receiptCall = fetchMock.mock.calls[0];
      expect(receiptCall[0]).toBe('https://uat-api.tlync.ly/api/v3/receipt/transaction');
      expect(Object.fromEntries(receiptCall[1].body)).toEqual({ store_id: 'store', custom_ref: REF });
    });

    it.each([
      ['a smaller amount', { ...PAID, amount: '1.000' }],
      ['an unreadable amount', { ...PAID, amount: 'abc' }],
      ['another payment', { ...PAID, amount: 20, custom_ref: 'PAY-OTHER' }],
      ['a transaction found but not paid (no gateway reference)', { amount: '20.000', custom_ref: REF, notes_to_shop: null }],
      ['a "not completed" payment status', { ...PAID, amount: 20, notes_to_shop: { payment_status: 'لم يتم استكمال سداد القيمة' } }],
    ])('does not complete for %s', async (_n, data) => {
      live();
      gateway({ result: 'success', data });
      await service.handleWebhook(claim);
      expectNotPaid();
    });

    it('credits once when webhook, redirect and app confirm together', async () => {
      live();
      gateway({ result: 'success', data: { ...PAID, amount: 20 } });
      await Promise.all([
        service.handleWebhook(claim),
        service.renderRedirect(REF),
        service.verifyTransaction(REF, 'u-1'),
        service.getTransactionStatus(REF, 'u-1'),
      ]);
      expectCreditedOnce();
    });

    it('status check finds a payment whose webhook never arrived', async () => {
      live();
      gateway({ result: 'success', data: { ...PAID, amount: 20 } });
      expect((await service.getTransactionStatus(REF, 'u-1')).status).toBe(PaymentStatus.COMPLETED);
      expectCreditedOnce();
    });

    it('a failed webhook does not block a later real confirmation', async () => {
      live();
      gateway({ result: 'failed' });
      await service.handleWebhook({ custom_ref: REF, result: 'failed' });
      expect(tx.status).toBe(PaymentStatus.FAILED);
      gateway({ result: 'success', data: { ...PAID, amount: 20 } });
      await service.getTransactionStatus(REF, 'u-1');
      expectCreditedOnce();
    });

    it('reopens the payment if crediting fails, so it can be retried', async () => {
      users.addLedger.mockRejectedValueOnce(new Error('db down'));
      await expect(service.verifyTransaction(REF, 'u-1', CARD)).rejects.toThrow('db down');
      expect(tx.status).toBe(PaymentStatus.PENDING);
    });

    it('a failed push notification does not undo a paid transaction', async () => {
      notifications.notify.mockRejectedValueOnce(new Error('fcm'));
      expect((await service.verifyTransaction(REF, 'u-1', CARD)).success).toBe(true);
      expectCreditedOnce();
    });

    it('gateway outage leaves the payment pending', async () => {
      live();
      fetchMock.mockRejectedValue(new Error('timeout'));
      expect((await service.getTransactionStatus(REF, 'u-1')).status).toBe(PaymentStatus.PENDING);
      expectNotPaid();
    });
  });

  describe('pages', () => {
    it('redirect shows the real status', async () => {
      expect(await service.renderRedirect(REF)).toContain('قيد التأكيد');
      tx.status = PaymentStatus.FAILED;
      expect(await service.renderRedirect(REF)).toContain('لم تكتمل');
      tx.status = PaymentStatus.COMPLETED;
      expect(await service.renderRedirect(REF)).toContain('تم الدفع بنجاح');
    });

    it('escapes the phone taken from the URL', async () => {
      const html = await service.renderEdfalyHostedPage(REF, '"><script>alert(1)</script>');
      expect(html).not.toContain('<script>alert(1)');
    });
  });

  describe('gateway settings from the admin dashboard', () => {
    let rows: Record<string, string>;
    beforeEach(async () => {
      rows = {};
      const configRepo: any = {
        find: async () => Object.entries(rows).map(([key, value]) => ({ key, value })),
        save: async ({ key, value }: any) => { rows[key] = value; },
      };
      service = new PaymentsService(
        txRepo, { findOne: async () => ({ planId: 'search_smart', price: 20, points: 50, isActive: true }) } as any,
        userRepo, notifications, { get: (k: string) => env[k] } as any, users, configRepo,
      );
    });

    it('saved settings override env vars and take effect at once', async () => {
      Object.assign(env, { TLYNC_BEARER_TOKEN: 'env-token', TLYNC_STORE_ID: 'env-store' });
      const view = await service.saveGatewaySettings({ token: ' admin-token-123456 ', storeId: 'admin-store', env: 'live', sandbox: false });
      expect(view).toMatchObject({
        sandbox: false, env: 'live', apiUrl: 'https://api.tlync.ly/api/v3', storeId: 'admin-store',
        tokenSet: true, tokenHint: '••••123456', ready: true, status: 'active', source: 'admin',
      });
      expect(JSON.stringify(view)).not.toContain('admin-token');

      gateway({ result: 'success', url: 'https://gw/pay' });
      await service.initiatePayment('u-1', 'search_smart');
      const [url, init] = fetchMock.mock.calls[0];
      expect(url).toBe('https://api.tlync.ly/api/v3/payment/initiate');
      expect(init.headers.Authorization).toBe('Bearer admin-token-123456');
      expect(Object.fromEntries(init.body).id).toBe('admin-store');
    });

    it('a blank token keeps the saved one; an empty store id falls back to env', async () => {
      env.TLYNC_STORE_ID = 'env-store';
      await service.saveGatewaySettings({ token: 'tok-AAAAAA', storeId: 'admin-store' });
      const view = await service.saveGatewaySettings({ token: '   ', storeId: '' });
      expect(view.tokenHint).toBe('••••AAAAAA');
      expect(view.storeId).toBe('env-store');
    });

    it('sandbox can be switched on and off from the dashboard', async () => {
      production();
      expect(service.getGatewaySettingsView().status).toBe('disabled');
      expect((await service.saveGatewaySettings({ sandbox: true })).status).toBe('sandbox');
      expect((await service.verifyTransaction(REF, 'u-1', CARD)).success).toBe(true);
    });

    it('rejects an unknown server choice', async () => {
      await expect(service.saveGatewaySettings({ env: 'prod' as any })).rejects.toThrow(/test or live/);
    });

    it('callback URL shown to the admin includes /api', () => {
      delete env.APP_BACKEND_URL;
      expect(service.getGatewaySettingsView('https://spurgo.io').callbackUrl).toBe('https://spurgo.io/api/payments/webhook');
    });

    it('connection test: token accepted vs refused vs unreachable, without creating anything', async () => {
      await expect(service.testGatewayConnection()).rejects.toThrow(/Token/);
      await service.saveGatewaySettings({ token: 'tok', storeId: 's' });
      gateway({ result: 'error', message: 'Transaction not found' }, 404);
      expect(await service.testGatewayConnection()).toMatchObject({ ok: true, httpStatus: 404, reply: 'Transaction not found' });
      expect(fetchMock.mock.calls[0][0]).toMatch(/\/receipt\/transaction$/);
      gateway({ message: 'Authentication Failed', errors: [] }, 401);
      expect(await service.testGatewayConnection()).toMatchObject({ ok: false, httpStatus: 401, reply: 'Authentication Failed' });
      fetchMock.mockRejectedValue(new Error('getaddrinfo ENOTFOUND'));
      expect(await service.testGatewayConnection()).toMatchObject({ ok: false, httpStatus: 0 });
      expect(txRepo.save).not.toHaveBeenCalled();
    });
  });

  describe('Ezone Pay integration', () => {
    it('creates a single-use payment link with X-API-Key and returns Link', async () => {
      Object.assign(env, { EZONE_PAY_API_KEY: 'epk_test.secret', EZONE_PAY_API_URL: 'https://test.ezonepay.ly' });
      userRepo.findOne.mockResolvedValueOnce({
        id: 'u-1',
        fullName: 'Wassim Benchaoua',
        email: 'u@x.y',
        phoneNumber: '+218912345678',
      });
      gateway({ id: 777, link: 'https://test.ezonepay.ly/pay/abc' });

      const out = await service.initiatePayment('u-1', 'search_smart', undefined, 'ezonepay');

      expect(out.checkoutUrl).toBe('https://test.ezonepay.ly/pay/abc');
      expect(out.paymentMethod).toBe('ezonepay');
      expect(out.sandbox).toBe(false);
      expect(fetchMock).toHaveBeenCalledWith(
        'https://test.ezonepay.ly/payment-link/new',
        expect.objectContaining({
          method: 'POST',
          headers: expect.objectContaining({ 'X-API-Key': 'epk_test.secret' }),
        }),
      );
      const sentBody = JSON.parse(fetchMock.mock.calls[0][1].body);
      expect(sentBody.MaxUsageCount).toBe(1);
      expect(sentBody.Currency).toBe('LYD');
      expect(sentBody.Customer.FirstName).toBe('Wassim');
      expect(sentBody.Customer.LastName).toBe('Benchaoua');
    });

    it('confirms Ezone Pay payment via /payment-link/{id} lookup', async () => {
      Object.assign(env, { EZONE_PAY_API_KEY: 'epk_test.secret' });
      tx.paymentMethod = 'ezonepay';
      tx.gatewayRef = '777';
      gateway({ id: 777, totalAmountPaid: 20, currentUsageCount: 1 });

      const status = await service.getTransactionStatus(REF, 'u-1');
      expect(status.status).toBe(PaymentStatus.COMPLETED);
      expectCreditedOnce();
    });

    it('verifies X-Signature HMAC-SHA256 on Ezone Pay webhook and rejects bad signatures', async () => {
      Object.assign(env, {
        EZONE_PAY_API_KEY: 'epk_test.secret',
        EZONE_PAY_WEBHOOK_SECRET: 'wh-secret-base64',
      });
      tx.paymentMethod = 'ezonepay';
      tx.gatewayRef = '777';
      const payload = { event: 2, transactionId: 99, transactionType: 'online', orderReference: REF };
      const raw = Buffer.from(JSON.stringify(payload), 'utf8');
      const goodSig = createHmac('sha256', 'wh-secret-base64').update(raw).digest('base64');

      await expect(service.handleEzoneWebhook(payload, 'bad-sig', raw)).rejects.toThrow(/Invalid webhook signature/);

      gateway({ id: 777, totalAmountPaid: 20, currentUsageCount: 1 });
      const res = await service.handleEzoneWebhook(payload, goodSig, raw);
      expect(res).toEqual({ status: 'processed', customRef: REF, transactionStatus: PaymentStatus.COMPLETED });
      expectCreditedOnce();
    });
  });
});
