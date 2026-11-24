import { PaymentsService } from './payments.service';
import { PaymentStatus } from './entities/payment-transaction.entity';

const CARD = { otp: '6666', identityCard: '666666' };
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
    users = { addLedger: jest.fn(), award: jest.fn() };
    notifications = { sendSystemNotification: jest.fn(async () => ({})) };
    fetchMock = jest.fn();
    global.fetch = fetchMock as any;
    const planRepo: any = {
      findOne: async ({ where }: any) =>
        where.planId === 'search_smart' ? { planId: 'search_smart', price: 20, points: 50, isActive: true } : null,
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
    expect(users.award).toHaveBeenCalledWith('u-1', 'paid', { ref: REF });
  };
  const expectNotPaid = () => {
    expect(tx.status).not.toBe(PaymentStatus.COMPLETED);
    expect(users.addLedger).not.toHaveBeenCalled();
    expect(users.award).not.toHaveBeenCalled();
  };

  describe('initiate', () => {
    it('rejects an unknown plan', async () => {
      await expect(service.initiatePayment('u-1', 'nope')).rejects.toThrow(/not found/);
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
      const body = JSON.parse(fetchMock.mock.calls[0][1].body);
      expect(body).toMatchObject({ id: 'store', amount: 20, backend_url: 'https://back.test/api/payments/webhook' });
      expect(body.frontend_url).toContain('https://back.test/api/payments/redirect?customRef=PAY-');
    });

    it('live: a gateway failure is an error, never the test page', async () => {
      live();
      gateway({ message: 'Authentication Failed' }, 401);
      await expect(service.initiatePayment('u-1', 'search_smart')).rejects.toThrow(/بوابة الدفع/);
      expect(tx.status).toBe(PaymentStatus.FAILED);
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
      gateway({ result: 'success', data: { amount: '20.000', custom_ref: REF, gateway_name: 'Sadad' } });
      expect((await service.handleWebhook(claim)).status).toBe('processed');
      expectCreditedOnce();
      expect(tx.paymentMethod).toBe('Sadad');
    });

    it.each([
      ['a smaller amount', { amount: '1.000' }],
      ['an unreadable amount', { amount: 'abc' }],
      ['another payment', { amount: 20, custom_ref: 'PAY-OTHER' }],
    ])('does not complete for %s', async (_n, data) => {
      live();
      gateway({ result: 'success', data });
      await service.handleWebhook(claim);
      expectNotPaid();
    });

    it('credits once when webhook, redirect and app confirm together', async () => {
      live();
      gateway({ result: 'success', data: { amount: 20 } });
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
      gateway({ result: 'success', data: { amount: 20 } });
      expect((await service.getTransactionStatus(REF, 'u-1')).status).toBe(PaymentStatus.COMPLETED);
      expectCreditedOnce();
    });

    it('a failed webhook does not block a later real confirmation', async () => {
      live();
      gateway({ result: 'failed' });
      await service.handleWebhook({ custom_ref: REF, result: 'failed' });
      expect(tx.status).toBe(PaymentStatus.FAILED);
      gateway({ result: 'success', data: { amount: 20 } });
      await service.getTransactionStatus(REF, 'u-1');
      expectCreditedOnce();
    });

    it('reopens the payment if crediting fails, so it can be retried', async () => {
      users.award.mockRejectedValueOnce(new Error('db down'));
      await expect(service.verifyTransaction(REF, 'u-1', CARD)).rejects.toThrow('db down');
      expect(tx.status).toBe(PaymentStatus.PENDING);
    });

    it('a failed push notification does not undo a paid transaction', async () => {
      notifications.sendSystemNotification.mockRejectedValueOnce(new Error('fcm'));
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
});
