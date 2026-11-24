import { Logger } from '@nestjs/common';
import { randomUUID } from 'crypto';
import { ISmsProvider } from '../interfaces/sms-provider.interface';
import { toMsisdn } from '../phone';

const V2 = 'https://rasaelV2.almasafa.ly/api'; // spec: https://rasaelV2.almasafa.ly/swagger
const V1 = 'https://Rasael.almasafa.ly/api';

const jwtPayload = (token: string): { iss?: string; exp?: number } => {
  try {
    return JSON.parse(Buffer.from(token.split('.')[1], 'base64').toString());
  } catch {
    return {};
  }
};

export class MasafaSmsProvider implements ISmsProvider {
  private readonly logger = new Logger(MasafaSmsProvider.name);
  private jwtToken: string | null;

  constructor(
    private readonly username?: string,
    private readonly password?: string,
    private readonly senderId: string = '13201',
    initialToken?: string,
  ) {
    this.jwtToken = initialToken || null;
  }

  // Each server only accepts tokens it signed itself, so start with the one that issued this token.
  private hosts(token: string): string[] {
    return /\/\/rasael\.almasafa/i.test(jwtPayload(token).iss || '') ? [V1, V2] : [V2, V1];
  }

  private call(url: string, init: { method?: string; token?: string; body?: any }): Promise<Response> {
    return fetch(url, {
      method: init.method || 'POST',
      headers: {
        'Content-Type': 'application/json',
        ...(init.token ? { Authorization: `Bearer ${init.token}` } : {}),
      },
      ...(init.body ? { body: JSON.stringify(init.body) } : {}),
      signal: AbortSignal.timeout(8000),
    });
  }

  private async getAuthToken(): Promise<string> {
    if (this.jwtToken) {
      const { exp } = jwtPayload(this.jwtToken);
      const valid = !exp || Date.now() < exp * 1000 - 5 * 60_000;
      if (valid || !this.username || !this.password) return this.jwtToken;
    }
    if (!this.username || !this.password) {
      throw new Error('Masafa SMS credentials or active token required');
    }

    const errors: string[] = [];
    for (const url of [`${V2}/Token`, `${V1}/MasafaRasaelLogin`]) {
      try {
        const res = await this.call(url, { body: { username: this.username, password: this.password } });
        const token = res.ok ? (await res.json())?.token : null;
        if (token) {
          this.jwtToken = token;
          return token;
        }
        errors.push(`${url}: HTTP ${res.status}`);
      } catch (e) {
        errors.push(`${url}: ${(e as Error).message}`);
      }
    }
    throw new Error(`Masafa login failed (${errors.join('; ')})`);
  }

  async sendSms(phoneNumber: string, message: string): Promise<void> {
    const to = toMsisdn(phoneNumber);
    if (!to) throw new Error('Invalid phone number');

    // Same id on every attempt, so a retry is recognisable as the same message.
    const body = { phoneNumber: to, message, clientRequestId: `req_${randomUUID()}`, ttl: 180, senderID: this.senderId };
    const errors: string[] = [];

    for (let attempt = 0; attempt < 2; attempt++) {
      const token = await this.getAuthToken();
      let unauthorized = false;
      for (const host of this.hosts(token)) {
        try {
          const res = await this.call(`${host}/sms/send`, { token, body });
          if (!res.ok) {
            unauthorized = unauthorized || res.status === 401;
            errors.push(`${host}: HTTP ${res.status} ${(await res.text()).slice(0, 200)}`.trim());
            continue;
          }
          // HTTP 200 can still carry a rejected message (spec: status / code / message).
          const data: any = await res.json().catch(() => ({}));
          if (/fail|error|reject|invalid|denied|insufficient/i.test(String(data?.status ?? ''))) {
            errors.push(`${host}: ${data.status} ${data.code ?? ''} ${data.message ?? ''}`.trim());
            continue;
          }
          this.logger.log(`Masafa SMS accepted for ${to} by ${host}: ${data?.transactionID || data?.transactionId || body.clientRequestId} (${data?.status ?? 'no status'})`);
          return;
        } catch (e) {
          errors.push(`${host}: ${(e as Error).message}`);
        }
      }
      if (!unauthorized || !this.username || !this.password) break;
      this.jwtToken = null; // token refused everywhere: log in again once
    }

    this.logger.error(`Masafa SMS to ${to} failed: ${errors.join(' | ')}`);
    throw new Error(errors.join(' | '));
  }

  async sendOtp(phoneNumber: string, code: string): Promise<void> {
    await this.sendSms(phoneNumber, `رمز التحقق الخاص بك في سبورجو هو: ${code}`);
  }

  async checkStatus(transactionId: string): Promise<any> {
    return this.query(`/sms/status/${encodeURIComponent(transactionId)}`, { method: 'GET' });
  }

  async getBalance(): Promise<any> {
    return this.query('/sms/Balance', { body: { cmd: 'balance' } });
  }

  private async query(path: string, init: { method?: string; body?: any }): Promise<any> {
    const token = await this.getAuthToken();
    const res = await this.call(`${this.hosts(token)[0]}${path}`, { ...init, token });
    if (!res.ok) throw new Error(`Masafa ${path}: HTTP ${res.status}`);
    return res.json();
  }
}
