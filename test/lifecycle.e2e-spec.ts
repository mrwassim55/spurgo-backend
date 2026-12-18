/**
 * Full request lifecycle against the real app (in-memory SQLite), with a fake push sender that records
 * every push. Proves each action notifies the right people — customer, stores, agents — in their list
 * AND on their phone, with the ids a tap needs, and that the request / offer states move correctly.
 */
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { DataSource } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { AppModule } from '../src/app.module';
import { FcmService } from '../src/modules/notifications/fcm.service';
import { User, UserRole } from '../src/modules/users/entities/user.entity';
import { AccessoryRequest } from '../src/modules/requests/entities/accessory-request.entity';
import { Offer } from '../src/modules/offers/entities/offer.entity';

type Push = { token: string; title: string; body: string; data: Record<string, any> };

describe('Request lifecycle: actions, notices and pushes (e2e)', () => {
  let app: INestApplication;
  let db: DataSource;
  const pushes: Push[] = [];
  const fakeFcm = {
    sendPushNotification: jest.fn(async (token: string, title: string, body: string, data: any) => {
      if (!token) return 'skipped';
      pushes.push({ token, title, body, data });
      return token === 'tok-dead' ? 'dead-token' : 'sent';
    }),
    sendMulticastPushNotification: jest.fn(async () => ({ successCount: 0, failureCount: 0, deadTokens: [] })),
    sendTopicPushNotification: jest.fn(async () => true),
  };

  const users: Record<string, User & { jwt: string }> = {} as any;
  const http = () => request(app.getHttpServer());
  const as = (who: string) => ({
    get: (url: string) => http().get(url).set('Authorization', `Bearer ${users[who].jwt}`),
    post: (url: string, body: any = {}) => http().post(url).set('Authorization', `Bearer ${users[who].jwt}`).send(body),
    put: (url: string, body: any = {}) => http().put(url).set('Authorization', `Bearer ${users[who].jwt}`).send(body),
    del: (url: string) => http().delete(url).set('Authorization', `Bearer ${users[who].jwt}`),
  });
  const pushesTo = (who: string, type?: string) =>
    pushes.filter((p) => p.token === `tok-${who}` && (!type || p.data.type === type));
  const notices = async (who: string) => (await as(who).get('/notifications').expect(200)).body as any[];
  const waitFor = async (check: () => boolean, ms = 2000) => {
    const end = Date.now() + ms;
    while (!check() && Date.now() < end) await new Promise((r) => setTimeout(r, 25));
    return check();
  };

  const requestBody = (description: string) => ({
    vehicleType: 'Car',
    manufactureCountry: 'Japan (Asian)',
    vehicleYear: '2018',
    vehicleBrand: 'Toyota',
    vehicleModel: 'Camry',
    vehicleEngine: '2.5L',
    fuelType: 'Petrol',
    category: 'Brake System',
    description,
    city: 'tripoli_center',
    region: 'tripoli',
    address: '',
    phoneNumber: '+218912345678',
    quantity: 1,
  });
  const offerBody = (requestId: string, price: number) => ({
    requestId,
    price,
    condition: 'New',
    deliveryTime: '1-2 days',
    city: 'tripoli_center',
    region: 'tripoli',
    phoneNumber: '+218910000001',
  });

  beforeAll(async () => {
    delete process.env.DATABASE_URL;
    delete process.env.DB_HOST;
    process.env.DATABASE_PATH = ':memory:';

    const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(FcmService)
      .useValue(fakeFcm)
      .compile();
    app = moduleRef.createNestApplication();
    await app.init();
    db = app.get(DataSource);

    const password = await bcrypt.hash('secret123', 4);
    const make = async (key: string, role: UserRole, extra: Partial<User> = {}) => {
      const repo = db.getRepository(User);
      const saved = await repo.save(
        repo.create({
          email: `${key.toLowerCase()}@lifecycle.test`,
          password,
          fullName: key,
          role,
          isActive: true,
          isEmailVerified: true,
          isApproved: true,
          fcmToken: `tok-${key}`,
          city: 'tripoli_center',
          region: 'tripoli',
          ...extra,
        } as any),
      );
      const res = await http().post('/auth/login').send({ email: `${key.toLowerCase()}@lifecycle.test`, password: 'secret123' });
      if (res.status !== 200) throw new Error(`login ${key}: ${res.status} ${JSON.stringify(res.body)}`);
      users[key] = Object.assign(saved as unknown as User, { jwt: res.body.accessToken as string });
    };

    await make('customer', UserRole.CUSTOMER, { points: 1000 } as any);
    await make('storeA', UserRole.SUPPLIER, { companyName: 'Atlas Parts' } as any);
    await make('storeB', UserRole.SUPPLIER, { companyName: 'Benghazi Motors' } as any);
    await make('storeC', UserRole.SUPPLIER, { companyName: 'Cyrene Auto', fcmToken: 'tok-dead' } as any);
    await make('agent', UserRole.STAFF);
    await make('admin', UserRole.ADMIN);

    // Seeded demo stores would also receive requests; keep the test to our three.
    await db
      .getRepository(User)
      .createQueryBuilder()
      .update()
      .set({ isApproved: false })
      .where('role = :r AND email NOT LIKE :e', { r: UserRole.SUPPLIER, e: '%@lifecycle.test' })
      .execute();
    await db
      .getRepository(User)
      .createQueryBuilder()
      .update()
      .set({ isActive: false })
      .where('role = :r AND email NOT LIKE :e', { r: UserRole.STAFF, e: '%@lifecycle.test' })
      .execute();
  }, 60_000);

  afterAll(async () => {
    await app?.close();
  });

  it('rejects a request with missing fields as 400, not a server error', async () => {
    const res = await as('customer').post('/requests', { description: 'x' });
    expect(res.status).toBe(400);
  });

  describe('apply → unlock → match → confirm → rate', () => {
    let requestId: string;
    let offerA: string;
    let offerB: string;

    it('new request: every matching store and the agent are told, and the customer gets a confirmation', async () => {
      const res = await as('customer').post('/requests', requestBody('Front brake pads')).expect(201);
      requestId = res.body.id;

      for (const store of ['storeA', 'storeB']) {
        const [push] = pushesTo(store, 'new_request');
        expect(push?.data.requestId).toBe(requestId);
        expect((await notices(store)).some((n) => n.type === 'new_request' && n.requestId === requestId)).toBe(true);
      }
      expect(pushesTo('agent', 'agent_new_request')[0]?.data.requestId).toBe(requestId);
      const sent = pushesTo('customer', 'request_sent')[0];
      expect(sent?.body).toContain('3 متجر');
      expect(sent?.body).toContain(`SPG-${requestId.slice(0, 5).toUpperCase()}`);
    });

    it('a dead phone token is forgotten after the first failed push', async () => {
      const c = await db.getRepository(User).findOneByOrFail({ id: users.storeC.id });
      expect(c.fcmToken).toBeNull();
    });

    it('store offers: the customer is told without the store name or price, the other stores are nudged', async () => {
      const a = await as('storeA').post('/offers', offerBody(requestId, 180)).expect(201);
      offerA = a.body.id;
      const push = pushesTo('customer', 'new_offer')[0];
      expect(push?.data).toMatchObject({ requestId, offerId: offerA });
      expect(push.body).not.toContain('Atlas');
      expect(push.body).not.toContain('180');

      expect(await waitFor(() => pushesTo('storeB', 'request_nudge').length > 0)).toBe(true);
      expect(pushesTo('storeA', 'request_nudge')).toHaveLength(0); // the store that answered isn't nudged

      const b = await as('storeB').post('/offers', offerBody(requestId, 150)).expect(201);
      offerB = b.body.id;
      expect(pushesTo('customer', 'new_offer')).toHaveLength(2);
    });

    it('a store that declines is not counted against the request while others still offer', async () => {
      await as('storeC').post(`/requests/${requestId}/respond`, { action: 'decline' }).expect(201);
      expect(pushesTo('agent', 'all_stores_declined')).toHaveLength(0);
    });

    it('customer unlocks: every store on the request is told a customer is looking', async () => {
      const res = await as('customer').post(`/offers/${offerA}/unlock`, { method: 'points' }).expect(201);
      expect(res.body.locked).toBe(false);
      for (const store of ['storeA', 'storeB']) {
        expect(pushesTo(store, 'offer_unlocked')[0]?.data.requestId).toBe(requestId);
      }
      // A second unlock on the same request is free and tells nobody again.
      await as('customer').post(`/offers/${offerB}/unlock`, { method: 'points' }).expect(201);
      expect(pushesTo('storeA', 'offer_unlocked')).toHaveLength(1);
    });

    it('match declined by one store: the customer is told in the list and on the phone', async () => {
      const m = await as('customer').post('/notifications', { receiverId: users.storeB.id, requestId, offerId: offerB }).expect(201);
      expect(pushesTo('storeB', 'match_request')[0]?.data).toMatchObject({ requestId, offerId: offerB });

      await as('storeB').put(`/notifications/${m.body.id}/decline`).expect(200);
      expect(pushesTo('customer', 'match_declined')[0]?.body).toContain('Benghazi Motors');
      expect((await notices('customer')).some((n) => n.type === 'match_declined')).toBe(true);
      // Accepting after declining is refused.
      await as('storeB').put(`/notifications/${m.body.id}/accept`).expect(400);
    });

    it('match accepted: customer is told, request becomes matched (not completed), a double tap changes nothing', async () => {
      const m = await as('customer').post('/notifications', { receiverId: users.storeA.id, requestId, offerId: offerA }).expect(201);
      await as('storeA').put(`/notifications/${m.body.id}/accept`).expect(200);
      await as('storeA').put(`/notifications/${m.body.id}/accept`).expect(200);

      expect(pushesTo('customer', 'match_accepted')).toHaveLength(1);
      expect(pushesTo('customer', 'match_accepted')[0].body).toContain('Atlas Parts');
      const req = await db.getRepository(AccessoryRequest).findOneByOrFail({ id: requestId });
      expect(req.status).toBe('matched');
      // Only the receiver can answer a match request.
      await as('storeB').put(`/notifications/${m.body.id}/accept`).expect(403);
    });

    it('customer confirms the purchase: the store is told with its points, the other store learns the request closed', async () => {
      await as('customer').post(`/offers/${offerA}/complete`).expect(201);
      const sale = pushesTo('storeA', 'sale_confirmed')[0];
      expect(sale?.body).toContain('نقطة');
      expect(pushesTo('storeB', 'request_closed')[0]?.data.requestId).toBe(requestId);
      expect((await db.getRepository(AccessoryRequest).findOneByOrFail({ id: requestId })).status).toBe('completed');
      expect((await db.getRepository(Offer).findOneByOrFail({ id: offerA })).status).toBe('accepted');
    });

    it('store asks for a rating, customer rates: each side is told', async () => {
      await as('storeA').post(`/offers/${offerA}/rating-request`).expect(201);
      expect(pushesTo('customer', 'rate_request')[0]?.data).toMatchObject({ requestId, offerId: offerA });

      await as('customer').post(`/offers/${offerA}/rate`, { stars: 5, comment: 'ممتاز' }).expect(201);
      expect(pushesTo('storeA', 'new_rating')[0]?.body).toContain('5 من 5');
    });

    it('every push carries the notice id and type a tap needs, and every notice has a title', async () => {
      for (const p of pushes) {
        expect(p.data.type).toBeTruthy();
        expect(p.data.notifId).toBeTruthy();
      }
      const list = await notices('customer');
      expect(list.length).toBeGreaterThan(0);
      expect(list.every((n) => n.title)).toBe(true);
      // System notices are no longer stored as match requests.
      expect(list.filter((n) => n.type === 'match_request')).toHaveLength(0);
    });
  });

  describe('closing a request', () => {
    it('admin closes it: the customer and the waiting stores are told', async () => {
      const r = await as('customer').post('/requests', requestBody('Rear lights')).expect(201);
      await as('admin').post(`/requests/${r.body.id}/cancel`).expect(201);
      expect(pushesTo('customer', 'request_cancelled').some((p) => p.data.requestId === r.body.id)).toBe(true);
      expect(pushesTo('storeA', 'request_cancelled').some((p) => p.data.requestId === r.body.id)).toBe(true);
    });

    it('customer deletes it: the stores waiting on it are told', async () => {
      const r = await as('customer').post('/requests', requestBody('Side mirror')).expect(201);
      await as('customer').del(`/requests/${r.body.id}`).expect(200);
      expect(pushesTo('storeB', 'request_cancelled').some((p) => p.data.requestId === r.body.id)).toBe(true);
      expect(pushesTo('customer', 'request_cancelled').some((p) => p.data.requestId === r.body.id)).toBe(false);
    });

    it('every store declines: the agents are told to add stores', async () => {
      const r = await as('customer').post('/requests', requestBody('Radiator')).expect(201);
      for (const s of ['storeA', 'storeB', 'storeC']) {
        await as(s).post(`/requests/${r.body.id}/respond`, { action: 'unavailable' }).expect(201);
      }
      expect(pushesTo('agent', 'all_stores_declined').some((p) => p.data.requestId === r.body.id)).toBe(true);
    });
  });

  it('scrapyard car posts round-trip through the profile, junk posts dropped', async () => {
    const car = {
      id: 'c1', title: 'Toyota Camry 2015', make: 'Toyota', model: 'Camry', year: 2015, color: 'white',
      parts: ['محرك'], notes: 'doors', images: ['https://x/1.jpg'], createdAt: '2026-12-12T00:00:00.000Z',
    };
    await http()
      .patch('/users/profile')
      .set('Authorization', `Bearer ${users.storeA.jwt}`)
      .send({ scrapyardCars: [car, { title: 'no photos' }], scrapyardCarImages: [] })
      .expect(200);
    const me = (await as('storeA').get('/users/profile').expect(200)).body;
    expect((me.user ?? me).scrapyardCars).toEqual([car]);

    // Public directory lists scrapyards only, with their posts.
    await db.getRepository(User).update({ id: users.storeA.id }, { supplierType: 'scrapyard' });
    const yards = (await http().get('/users/scrapyards').expect(200)).body as any[];
    expect(yards.map((y) => y.id)).toEqual([users.storeA.id]);
    expect(yards[0].cars).toEqual([car]);
    expect(yards[0].email).toBeUndefined();
    await db.getRepository(User).update({ id: users.storeA.id }, { supplierType: null as any });
  });

  describe('push tokens', () => {
    it('a phone registered by a second account stops receiving the first account’s pushes', async () => {
      await as('customer').post('/users/fcm-token', { fcmToken: 'tok-shared' }).expect(201);
      await as('storeA').post('/users/fcm-token', { fcmToken: 'tok-shared' }).expect(201);
      const repo = db.getRepository(User);
      expect((await repo.findOneByOrFail({ id: users.customer.id })).fcmToken).toBeNull();
      expect((await repo.findOneByOrFail({ id: users.storeA.id })).fcmToken).toBe('tok-shared');
    });

    it('logging out (empty token) stops pushes to that account', async () => {
      await as('storeA').post('/users/fcm-token', { fcmToken: '' }).expect(201);
      expect((await db.getRepository(User).findOneByOrFail({ id: users.storeA.id })).fcmToken).toBeNull();
    });
  });

  // Runs last: it deletes storeC.
  it('a user can delete their own account in the app; an admin cannot', async () => {
    await as('admin').del('/users/me').expect(400);
    await as('storeC').del('/users/me').expect(200);
    expect(await db.getRepository(User).findOneBy({ id: users.storeC.id })).toBeNull();
    await as('storeC').get('/users/profile').expect(401);
  });
});
