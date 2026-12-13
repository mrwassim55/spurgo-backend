/**
 * Fake orders for the TEST accounts only: part requests, store offers, an unlocked contact, confirmed sales,
 * ratings, and the notifications each step would have sent. Rows are written straight to the database:
 * no push notification goes out and no real store is sent anything.
 *
 *   npm run seed:orders                   add or refresh (safe to re-run)
 *   npm run seed:orders -- --clean        remove them
 *   On the server (production image):     node dist/seed-demo-orders.js --force    (add --clean to remove)
 *
 * Customers: customer@spurgo.io and wassim.benchaoua@gmail.com.
 * Stores: supplier@spurgo.io, plus up to 3 @demo.spurgo.io scrapyards if they exist (npm run seed:demo).
 * Request ids derive from fixed keys, so a re-run replaces the same orders and --clean finds them.
 * The server also adds them on every boot when they're missing (main.ts); SEED_DEMO_ORDERS=false turns that off.
 */
import * as dotenv from 'dotenv';
import { createHash } from 'crypto';
import { NestFactory } from '@nestjs/core';
import { DataSource, In, Like } from 'typeorm';
import { AppModule } from './app.module';
import { User, UserRole } from './modules/users/entities/user.entity';
import { AccessoryRequest, RequestStatus } from './modules/requests/entities/accessory-request.entity';
import { RequestTarget, TargetStatus } from './modules/requests/entities/request-target.entity';
import { RequestLog } from './modules/requests/entities/request-log.entity';
import { Offer, OfferStatus } from './modules/offers/entities/offer.entity';
import { ContactUnlock } from './modules/offers/entities/contact-unlock.entity';
import { Notification, NotificationStatus, NotificationType } from './modules/notifications/entities/notification.entity';
import { displayName, requestRef } from './modules/notifications/notification-text';

const CUSTOMERS = ['customer@spurgo.io', 'wassim.benchaoua@gmail.com'];
const MAIN_STORE = 'supplier@spurgo.io';

/** A stable uuid-shaped id for a key, so re-runs hit the same rows. */
const demoId = (key: string) => {
  const h = createHash('md5').update(`spurgo-demo-order:${key}`).digest('hex');
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-4${h.slice(13, 16)}-8${h.slice(17, 20)}-${h.slice(20, 32)}`;
};
const ago = (hours: number) => new Date(Date.now() - hours * 3600_000);

type Stage = 'new' | 'offers' | 'unlocked' | 'confirmed' | 'rated' | 'cancelled';
type Part = {
  brand: string; model: string; year: string; engine: string; fuel: string; country: string;
  category: string; description: string; region: string; city: string; partNumber?: string;
  image: string; // Wikimedia Commons photo of the part (hotlinked)
};

// Each customer gets one order per stage (newest first), with different cars.
const STAGES: { stage: Stage; hours: number }[] = [
  { stage: 'new', hours: 0.5 },
  { stage: 'offers', hours: 5 },
  { stage: 'unlocked', hours: 22 },
  { stage: 'confirmed', hours: 72 },
  { stage: 'rated', hours: 190 },
  { stage: 'cancelled', hours: 300 },
];
const PARTS: Part[][] = [
  [
    { brand: 'Toyota', model: 'Corolla', year: '2016', engine: '1.6L', fuel: 'Petrol', country: 'Japan (Asian)', category: 'Brake System',
      description: 'فحمات فرامل أمامية مع الأقراص، يفضل أصلي.',
      image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/92/Brake_pad.jpg/960px-Brake_pad.jpg', region: 'tripoli', city: 'hay_al_andalus' },
    { brand: 'Hyundai', model: 'Tucson', year: '2018', engine: '2.0L', fuel: 'Petrol', country: 'South Korea (Asian)', category: 'Lighting',
      description: 'ضوء أمامي يمين LED كامل.',
      image: 'https://upload.wikimedia.org/wikipedia/commons/2/29/Car_headlamp.png', region: 'tripoli', city: 'ain_zara', partNumber: '92102-D3100' },
    { brand: 'Kia', model: 'Picanto', year: '2015', engine: '1.2L', fuel: 'Petrol', country: 'South Korea (Asian)', category: 'Engine Parts',
      description: 'رديتر ماء مع مروحة التبريد.',
      image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/15/Radiator_fans_installed.jpg/960px-Radiator_fans_installed.jpg', region: 'tripoli', city: 'tripoli_city' },
    { brand: 'Mercedes-Benz', model: 'E-Class', year: '2012', engine: '3.5L', fuel: 'Petrol', country: 'Germany (European)', category: 'Suspension',
      description: 'مساعدات هوائية خلفية (زوج).',
      image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/65/Pneumatic_spring.JPG/960px-Pneumatic_spring.JPG', region: 'tripoli', city: 'hay_al_andalus' },
    { brand: 'Nissan', model: 'Sunny', year: '2014', engine: '1.5L', fuel: 'Petrol', country: 'Japan (Asian)', category: 'Body Parts',
      description: 'صدام أمامي مع الشبك.',
      image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/dd/Front_bumper_broken.jpg/960px-Front_bumper_broken.jpg', region: 'tripoli', city: 'tripoli_city' },
    { brand: 'Chevrolet', model: 'Cruze', year: '2013', engine: '1.8L', fuel: 'Petrol', country: 'USA (American)', category: 'Electrical',
      description: 'دينامو شحن (ألترنيتر).',
      image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/ff/Car_alternator_on_a_workbench_surrounded_by_various_auto_parts_in_a_garage_setting.jpg/960px-Car_alternator_on_a_workbench_surrounded_by_various_auto_parts_in_a_garage_setting.jpg', region: 'tripoli', city: 'ain_zara' },
  ],
  [
    { brand: 'Volkswagen', model: 'Golf', year: '2011', engine: '1.4L', fuel: 'Petrol', country: 'Germany (European)', category: 'Engine Parts',
      description: 'كويلات (بوبينات) عدد 4 مع البواجي.',
      image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d9/Ignition_coil_module.jpg/960px-Ignition_coil_module.jpg', region: 'tripoli', city: 'ain_zara', partNumber: '036905715G' },
    { brand: 'Toyota', model: 'Land Cruiser', year: '2010', engine: '4.0L', fuel: 'Petrol', country: 'Japan (Asian)', category: 'Suspension',
      description: 'مقصات أمامية علوية مع الجلب.',
      image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/84/Track_control_arm_for_a_Kia_Ceed_01.jpg/960px-Track_control_arm_for_a_Kia_Ceed_01.jpg', region: 'benghazi', city: 'benghazi_city' },
    { brand: 'Hyundai', model: 'Elantra', year: '2017', engine: '2.0L', fuel: 'Petrol', country: 'South Korea (Asian)', category: 'Body Parts',
      description: 'مراية جانبية يسار مع الإشارة.',
      image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e8/Car_side_mirror_sunset.jpg/960px-Car_side_mirror_sunset.jpg', region: 'tripoli', city: 'tripoli_city' },
    { brand: 'BMW', model: '3 Series', year: '2009', engine: '2.0L', fuel: 'Petrol', country: 'Germany (European)', category: 'Transmission',
      description: 'كمبيوتر الجير (ميكاترونيك).',
      image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/46/Mechatronics_DSG_DL_501.jpg/960px-Mechatronics_DSG_DL_501.jpg', region: 'misrata', city: 'misrata_city' },
    { brand: 'Kia', model: 'Sportage', year: '2019', engine: '2.0L', fuel: 'Diesel', country: 'South Korea (Asian)', category: 'Brake System',
      description: 'قرص فرامل خلفي مع الفحمات.',
      image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/19/Hamulec_tarczowy.jpg/960px-Hamulec_tarczowy.jpg', region: 'tripoli', city: 'hay_al_andalus' },
    { brand: 'Peugeot', model: '301', year: '2016', engine: '1.6L', fuel: 'Petrol', country: 'France (European)', category: 'Accessories',
      description: 'شاشة وسط مع كاميرا خلفية.',
      image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a0/Lamborghini_Infotainment_.jpg/960px-Lamborghini_Infotainment_.jpg', region: 'tripoli', city: 'ain_zara' },
  ],
];
// Per offer slot: [price factor, condition, delivery, delivery?, exchange?, note]
const OFFER_STYLE: [number, string, string, boolean, boolean, string][] = [
  [1, 'New', '1-2 days', true, false, 'أصلي بالكرتونة، ضمان 3 أشهر.'],
  [0.55, 'Used', 'Same day', false, true, 'مستعمل نظيف من سيارة وارد، مجرب.'],
  [0.75, 'Alternative', '2-3 days', true, true, 'بديل تايواني جودة عالية.'],
  [0.6, 'Used', '1-2 days', false, false, ''],
];
const BASE_PRICE: Record<string, number> = {
  'Brake System': 260, Lighting: 680, 'Engine Parts': 420, Suspension: 950, 'Body Parts': 540,
  Electrical: 390, Transmission: 1800, Accessories: 610,
};
const COMMENTS = ['تعامل ممتاز والقطعة مطابقة تماماً، أنصح به.', 'وصلت القطعة بسرعة والسعر مناسب.'];

/** Adds the demo orders, replacing earlier ones. ifMissing: leave them alone when they're already there (server boot). */
export async function seedDemoOrders(ds: DataSource, opts: { clean?: boolean; ifMissing?: boolean } = {}): Promise<string> {
  const users = ds.getRepository(User), requests = ds.getRepository(AccessoryRequest), targets = ds.getRepository(RequestTarget);
  const logs = ds.getRepository(RequestLog), offers = ds.getRepository(Offer), unlocks = ds.getRepository(ContactUnlock);
  const notes = ds.getRepository(Notification);

  const requestIds = PARTS.flatMap((_, c) => STAGES.map((_, s) => demoId(`req:${c}:${s}`)));
  // ponytail: "already there" = the first order has the current photo; change that photo to make every server re-seed.
  if (opts.ifMissing && (await requests.count({ where: { id: requestIds[0], imageUrl: PARTS[0][0].image } }))) return 'Demo orders already there.';

  // Remove what a previous run added (everything hangs off the demo request ids).
  const offerIds = (await offers.find({ where: { request: { id: In(requestIds) } }, select: ['id'] })).map((o) => o.id);
  if (offerIds.length) await unlocks.delete({ offer: { id: In(offerIds) } });
  await notes.delete({ requestId: In(requestIds) });
  if (offerIds.length) await offers.delete({ id: In(offerIds) });
  await targets.delete({ request: { id: In(requestIds) } });
  await logs.delete({ request: { id: In(requestIds) } });
  const removed = (await requests.delete({ id: In(requestIds) })).affected ?? 0;
  if (opts.clean) return `Removed ${removed} demo orders and everything attached to them.`;

  const mainStore = await users.findOne({ where: { email: MAIN_STORE, role: UserRole.SUPPLIER } });
  const yards = await users.find({ where: { email: Like('%@demo.spurgo.io'), role: UserRole.SUPPLIER, supplierType: 'scrapyard' }, take: 3 });
  const stores = [mainStore, ...yards].filter((s): s is User => !!s);
  if (!stores.length) throw new Error(`No store found (${MAIN_STORE} is missing).`);

  const notice = (receiver: User, type: NotificationType, title: string, message: string, at: Date, requestId: string, offerId?: string) =>
    notes.create({ sender: receiver, receiver, type, title, message, requestId, offerId, status: NotificationStatus.ACCEPTED, createdAt: at });

  let made = 0;
  for (const [c, email] of CUSTOMERS.entries()) {
    const customer = await users.findOne({ where: { email } });
    if (!customer) { console.warn(`Skipped ${email}: no such account.`); continue; }

    for (const [s, { stage, hours }] of STAGES.entries()) {
      const p = PARTS[c][s];
      const id = demoId(`req:${c}:${s}`);
      const at = ago(hours);
      const ref = `#${requestRef(id)}`;
      const summary = `${p.brand} ${p.model} ${p.year} — ${p.category}`;
      const status = stage === 'new' || stage === 'offers' || stage === 'unlocked' ? RequestStatus.PENDING
        : stage === 'cancelled' ? RequestStatus.CANCELLED : RequestStatus.COMPLETED;

      const request = await requests.save(requests.create({
        id, user: customer, vehicleType: 'Car', manufactureCountry: p.country, vehicleYear: p.year, vehicleBrand: p.brand,
        vehicleModel: p.model, vehicleEngine: p.engine, fuelType: p.fuel, category: p.category, description: p.description,
        city: p.city, region: p.region, phoneNumber: customer.phoneNumber, quantity: 1, partNumber: p.partNumber, imageUrl: p.image,
        offersDeadline: new Date(at.getTime() + (status === RequestStatus.PENDING ? 48 : 2) * 3600_000),
        status, createdAt: at,
      }));

      // Which stores answered: none for new/cancelled, all for "offers", two otherwise.
      const offering = stage === 'new' || stage === 'cancelled' ? [] : stage === 'offers' ? stores : stores.slice(0, 2);
      const saleStore = stage === 'rated' && stores.length > 1 ? stores[1] : stores[0]; // a rated yard, a confirmed main store
      const rows: Notification[] = [
        notice(customer, NotificationType.REQUEST_SENT, 'تم إرسال طلبك', `أرسلنا طلبك ${ref} إلى ${stores.length} متجر. سنُعلمك فور وصول العروض.`, at, id),
      ];

      await targets.save(stores.map((store, i) => {
        rows.push(notice(store, NotificationType.NEW_REQUEST, 'طلب قطعة جديد', `${ref} ${summary}`, at, id));
        const answered = offering.includes(store);
        return targets.create({
          id: demoId(`target:${c}:${s}:${i}`), request, supplier: store,
          status: answered ? TargetStatus.OFFERED : TargetStatus.PENDING,
          respondedAt: answered ? new Date(at.getTime() + (i + 1) * 20 * 60_000) : undefined, createdAt: at,
        });
      }));

      for (const [i, store] of offering.entries()) {
        const [factor, condition, deliveryTime, deliveryAvailable, exchangeAvailable, note] = OFFER_STYLE[i % OFFER_STYLE.length];
        const offeredAt = new Date(at.getTime() + (i + 1) * 20 * 60_000);
        const sold = (stage === 'confirmed' || stage === 'rated') && store === saleStore;
        const rated = sold && stage === 'rated';
        const offer = await offers.save(offers.create({
          id: demoId(`offer:${c}:${s}:${i}`), supplier: store, request,
          price: Math.round(BASE_PRICE[p.category] * factor / 5) * 5, condition, deliveryTime, notes: note,
          description: p.description, city: p.city, region: p.region, vehicleBrand: p.brand, vehicleModel: p.model,
          vehicleYear: p.year, vehicleEngine: p.engine, fuelType: p.fuel, category: p.category, vehicleType: 'Car',
          manufactureCountry: p.country, phoneNumber: store.phoneNumber, quantity: 1, inStore: false,
          deliveryAvailable, exchangeAvailable,
          status: sold ? OfferStatus.ACCEPTED : OfferStatus.PENDING,
          completedAt: sold ? new Date(offeredAt.getTime() + 26 * 3600_000) : undefined,
          ratingRequestedAt: sold ? new Date(offeredAt.getTime() + 27 * 3600_000) : undefined,
          rating: rated ? 5 - c : undefined, ratingComment: rated ? COMMENTS[c] : undefined,
          createdAt: offeredAt,
        }));
        rows.push(notice(customer, NotificationType.NEW_OFFER, 'عرض جديد على طلبك',
          `وصلك عرض جديد لطلب ${p.brand} ${p.model} ${ref}. افتح «طلباتي» لمقارنة العروض.`, offeredAt, id, offer.id));

        if (stage === 'unlocked' && i === 0) {
          const openedAt = new Date(offeredAt.getTime() + 3600_000);
          await unlocks.save(unlocks.create({ id: demoId(`unlock:${c}:${s}`), user: customer, offer, via: 'trial', createdAt: openedAt }));
          rows.push(notice(store, NotificationType.OFFER_UNLOCKED, 'عميل مهتم بعرضك',
            `اطّلع عميل على بيانات متجرك لطلب ${ref}، وقد يتواصل معك قريباً.`, openedAt, id, offer.id));
        }
        if (sold) {
          rows.push(
            notice(store, NotificationType.SALE_CONFIRMED, 'تم تأكيد البيع',
              `أكد العميل شراء القطعة لطلب ${ref}. يمكنك الآن طلب تقييم من العميل.`, offer.completedAt!, id, offer.id),
            notice(customer, NotificationType.RATE_REQUEST, 'كيف كانت تجربتك؟',
              `قيّم تجربتك مع ${displayName(store)} لطلب ${ref} واحصل على نقاط.`, offer.ratingRequestedAt!, id, offer.id),
          );
        }
        if (rated) {
          rows.push(notice(store, NotificationType.NEW_RATING, 'تقييم جديد لمتجرك',
            `قيّم العميل تعامله معك بـ ${offer.rating} من 5 لطلب ${ref}.`, new Date(offer.ratingRequestedAt!.getTime() + 2 * 3600_000), id, offer.id));
        }
      }
      if (stage === 'cancelled') {
        rows.push(notice(customer, NotificationType.REQUEST_CANCELLED, 'تم إغلاق طلبك',
          `تم إغلاق طلبك ${ref}. يمكنك إنشاء طلب جديد في أي وقت.`, ago(hours - 30), id));
      }
      await notes.save(rows);
      made++;
    }
  }
  return `Seeded ${made} demo orders across ${CUSTOMERS.length} test customers, offers from ${stores.length} store(s): ${stores.map((s) => s.email).join(', ')}`;
}

async function main() {
  dotenv.config();
  const args = process.argv.slice(2);
  const usingPostgres = !!(process.env.DATABASE_URL || process.env.DB_HOST);
  if ((usingPostgres || process.env.NODE_ENV === 'production') && !args.includes('--force')) {
    console.error('This is a production database. Re-run with --force to add the demo orders to the test accounts.');
    process.exit(1);
  }
  const app = await NestFactory.createApplicationContext(AppModule, { logger: ['error'] });
  try {
    console.log(await seedDemoOrders(app.get(DataSource), { clean: args.includes('--clean') }));
  } finally {
    await app.close();
  }
}

if (require.main === module) {
  main().catch((e) => {
    console.error(e);
    process.exit(1);
  });
}
