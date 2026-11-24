import { ConfigService } from '@nestjs/config';
import { MasafaSmsProvider } from './providers/masafa-sms.provider';
import { ConsoleSmsProvider } from './providers/console-sms.provider';
import { WhatsappSmsProvider } from './providers/whatsapp-sms.provider';
import { SmsService } from './sms.service';
import { toMsisdn } from './phone';

const V1 = 'https://Rasael.almasafa.ly/api';
const V2 = 'https://rasaelV2.almasafa.ly/api';
const jwt = (payload: object) => `h.${Buffer.from(JSON.stringify(payload)).toString('base64')}.s`;
const v1Token = jwt({ iss: 'https://Rasael.almasafa.ly', exp: 4102444800 });
const ok = (body: any = { transactionID: 'tx', status: 'success' }) => ({ ok: true, status: 200, json: async () => body });
const fail = (status: number, text = '') => ({ ok: false, status, text: async () => text });

describe('SMS', () => {
  const originalFetch = global.fetch;
  let fetchMock: jest.Mock;
  const urls = () => fetchMock.mock.calls.map((c) => c[0]);

  beforeEach(() => {
    fetchMock = jest.fn();
    global.fetch = fetchMock as any;
  });
  afterAll(() => {
    global.fetch = originalFetch;
  });

  it.each([
    ['0911234567', '218911234567'],
    ['921234567', '218921234567'],
    ['951234567', '218951234567'],
    ['+218911234567', '218911234567'],
    ['+218 091-1234567', '218911234567'],
    ['00218911234567', '218911234567'],
    ['٠٩١١٢٣٤٥٦٧', '218911234567'],
    ['+21622334455', '21622334455'],
    ['', ''],
  ])('normalises %s', (input, expected) => expect(toMsisdn(input)).toBe(expected));

  describe('MasafaSmsProvider', () => {
    it('logs in, sends, and reuses the token for the next message', async () => {
      fetchMock.mockResolvedValueOnce(ok({ token: 'jwt-123' })).mockResolvedValue(ok());
      const provider = new MasafaSmsProvider('u', 'p', '13201');
      await provider.sendOtp('0911234567', '654321');
      await provider.sendOtp('0911234567', '111111');

      expect(urls()).toEqual([`${V2}/Token`, `${V2}/sms/send`, `${V2}/sms/send`]);
      const [, init] = fetchMock.mock.calls[1];
      expect(init.headers.Authorization).toBe('Bearer jwt-123');
      expect(JSON.parse(init.body)).toMatchObject({ phoneNumber: '218911234567', senderID: '13201', ttl: 180 });
      expect(JSON.parse(init.body).message).toContain('654321');
    });

    it('sends a V1-issued token straight to V1', async () => {
      fetchMock.mockResolvedValueOnce(ok());
      await new MasafaSmsProvider(undefined, undefined, '13201', v1Token).sendSms('0911234567', 'x');
      expect(urls()).toEqual([`${V1}/sms/send`]);
    });

    it('falls back to the other server, keeping the same message id', async () => {
      fetchMock.mockResolvedValueOnce(fail(500)).mockResolvedValueOnce(ok());
      await new MasafaSmsProvider(undefined, undefined, '13201', 'opaque').sendSms('0911234567', 'x');
      expect(urls()).toEqual([`${V2}/sms/send`, `${V1}/sms/send`]);
      const ids = fetchMock.mock.calls.map((c) => JSON.parse(c[1].body).clientRequestId);
      expect(ids[0]).toBe(ids[1]);
    });

    it('logs in again when the token is refused', async () => {
      fetchMock
        .mockResolvedValueOnce(fail(401))
        .mockResolvedValueOnce(fail(401))
        .mockResolvedValueOnce(ok({ token: 'fresh' }))
        .mockResolvedValueOnce(ok());
      await new MasafaSmsProvider('u', 'p', '13201', 'stale').sendSms('0911234567', 'x');
      expect(fetchMock.mock.calls[3][1].headers.Authorization).toBe('Bearer fresh');
    });

    it('rejects when every server fails, or when a 200 reports a rejected message', async () => {
      const provider = new MasafaSmsProvider(undefined, undefined, '13201', v1Token);
      fetchMock.mockResolvedValueOnce(fail(500, 'boom')).mockRejectedValueOnce(new Error('timeout'));
      await expect(provider.sendSms('0911234567', 'x')).rejects.toThrow(/500 boom.*timeout/);

      fetchMock.mockResolvedValue(ok({ status: 'Failed', code: '17', message: 'no balance' }));
      await expect(provider.sendSms('0911234567', 'x')).rejects.toThrow(/no balance/);
    });

    it('never calls the gateway without a number', async () => {
      await expect(new MasafaSmsProvider(undefined, undefined, '1', v1Token).sendSms('', 'x')).rejects.toThrow();
      expect(fetchMock).not.toHaveBeenCalled();
    });
  });

  describe('SmsService', () => {
    const service = (env: Record<string, string> = {}, rows: Record<string, string> = {}) =>
      new SmsService(
        { get: (k: string) => env[k] } as unknown as ConfigService,
        { find: async () => Object.entries(rows).map(([key, value]) => ({ key, value })) } as any,
      );
    const provider = (s: SmsService) => (s as any).getSmsProvider();

    it('uses Masafa by default', async () => {
      expect(await provider(service())).toBeInstanceOf(MasafaSmsProvider);
    });

    it('really stops using Masafa when the admin disables it', async () => {
      expect(await provider(service({}, { 'masafa.enabled': 'false' }))).toBeInstanceOf(ConsoleSmsProvider);
    });

    it('SMS_PROVIDER=console sends nothing', async () => {
      const s = service({ SMS_PROVIDER: 'console' });
      await s.sendOtp('0911234567', '123456');
      expect(fetchMock).not.toHaveBeenCalled();
    });

    it('falls back from WhatsApp to SMS', async () => {
      const s = service({}, {
        'whatsapp.enabled': 'true', 'whatsapp.token': 't', 'whatsapp.phoneNumberId': '1', 'whatsapp.template': 'otp',
        'masafa.token': v1Token,
      });
      expect(await (s as any).whatsapp()).toBeInstanceOf(WhatsappSmsProvider);
      fetchMock.mockResolvedValueOnce(fail(400, 'bad template')).mockResolvedValueOnce(ok());
      await s.sendOtp('0911234567', '123456');
      expect(urls()).toEqual([expect.stringContaining('graph.facebook.com'), `${V1}/sms/send`]);
    });
  });
});
