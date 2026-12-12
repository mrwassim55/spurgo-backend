/**
 * Demo data: scrapyards (روابش) with car posts, and workshops (ورش), so the app's directories aren't empty.
 *
 *   npm run seed:demo            add or refresh the demo accounts (safe to re-run)
 *   npm run seed:demo -- --clean remove every demo account
 *
 * Every demo account uses an @demo.spurgo.io email (password: password123), so it is easy to find and remove.
 * Refuses to run against a Postgres/production database unless you pass --force: real customers would see these.
 * Car photos are Wikimedia Commons thumbnails (hotlinked).
 */
import * as dotenv from 'dotenv';
import { NestFactory } from '@nestjs/core';
import { getRepositoryToken } from '@nestjs/typeorm';
import { Like, Repository } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { AppModule } from '../src/app.module';
import { User, UserRole } from '../src/modules/users/entities/user.entity';
import { sanitizeScrapyardCars } from '../src/modules/users/rules';

dotenv.config(); // so the production guard below sees DATABASE_URL / DB_HOST from .env

const DOMAIN = '@demo.spurgo.io';
const args = process.argv.slice(2);

const wm = (path: string) =>
  `https://thumb.wikimedia.org/wikipedia/commons/thumb/${path}/960px-${path.split('/').pop()}`;
const hoursAgo = (h: number) => new Date(Date.now() - h * 3600_000).toISOString();

type Car = {
  make: string; model: string; year: number; color: string; parts: string[]; notes: string; images: string[]; hours: number;
};
const car = (c: Car) => ({
  id: `demo-${c.make}-${c.model}-${c.year}`.toLowerCase().replace(/[^a-z0-9-]/g, ''),
  title: `${c.make} ${c.model} ${c.year}`,
  make: c.make, model: c.model, year: c.year, color: c.color, parts: c.parts, notes: c.notes, images: c.images,
  createdAt: hoursAgo(c.hours),
});

const scrapyards: Partial<User>[] = [
  {
    email: `yard.amal${DOMAIN}`,
    fullName: 'محمد الطرابلسي',
    companyName: 'رابش الأمل لقطع الغيار المستعملة',
    address: 'طرابلس، طريق المطار، بجانب محطة الوقود',
    latitude: 32.8125, longitude: 13.1563,
    phoneNumber: '+218910000101', whatsapp: '+218910000101',
    verificationStatus: 'approved',
    scrapyardCars: [
      car({ make: 'Toyota', model: 'Camry', year: 2012, color: 'أبيض', hours: 3,
        parts: ['محرك', 'ناقل حركة (جير)', 'أبواب', 'أضواء أمامية', 'كراسي'],
        notes: 'حادث خلفي، المحرك والجير بحالة ممتازة.',
        images: [wm('8/89/2012_Toyota_Camry_SE_--_02-29-2012.JPG'), wm('3/30/Toyota_Camry_XV40_China_2012-04-14.jpg')] }),
      car({ make: 'Hyundai', model: 'Elantra', year: 2015, color: 'فضي', hours: 26,
        parts: ['صدام خلفي', 'أضواء خلفية', 'أبواب', 'زجاج', 'كراسي', 'طبلون'],
        notes: 'حادث أمامي، الجزء الخلفي والصالون سليمان.',
        images: [wm('e/e6/Hyundai_Elantra_%28AD%3B_2015%29.jpg'), wm('1/15/Hyundai_Elantra_-_wn%C4%99trze_%28MSP16%29.jpg')] }),
      car({ make: 'Kia', model: 'Sportage', year: 2017, color: 'أسود', hours: 70,
        parts: ['محرك', 'عفشة', 'جنوط وإطارات', 'كمبيوتر وكهرباء', 'طبلون'],
        notes: 'السيارة مقلوبة، المحرك يعمل.',
        images: [wm('3/30/2017_Kia_Sportage_SX_Turbo.jpg'), wm('5/55/2017_Kia_Sportage_Interior.jpg')] }),
    ] as any,
  },
  {
    email: `yard.benghazi${DOMAIN}`,
    fullName: 'علي المغربي',
    companyName: 'تشليح بنغازي المركزي',
    address: 'بنغازي، الهواري، المنطقة الصناعية',
    latitude: 32.0703, longitude: 20.1253,
    phoneNumber: '+218920000102', whatsapp: '+218920000102',
    verificationStatus: 'approved',
    scrapyardCars: [
      car({ make: 'Mercedes-Benz', model: 'C-Class', year: 2010, color: 'رمادي', hours: 8,
        parts: ['محرك', 'ناقل حركة (جير)', 'طبلون', 'كراسي', 'مرايات'],
        notes: 'قطع ألمانية أصلية، الضمان أسبوع على المحرك.',
        images: [wm('5/58/Mercedes-Benz_C-Class_w204_amk.jpg')] }),
      car({ make: 'Nissan', model: 'Sunny', year: 2014, color: 'أبيض', hours: 50,
        parts: ['أبواب', 'صدام خلفي', 'أضواء خلفية', 'زجاج'],
        notes: '',
        images: [wm('3/36/Nissan_Sunny_Sedan.jpg'), wm('4/44/Nissan_Sunny_%28rear%29%2C_Tuban.jpg')] }),
    ] as any,
  },
  {
    email: `yard.misrata${DOMAIN}`,
    fullName: 'سالم بن عمران',
    companyName: 'رابش مصراتة للسيارات الأوروبية',
    address: 'مصراتة، المنطقة الصناعية قصر أحمد',
    latitude: 32.3754, longitude: 15.0925,
    phoneNumber: '+218910000103', whatsapp: '+218910000103',
    verificationStatus: 'approved',
    scrapyardCars: [
      car({ make: 'Volkswagen', model: 'Golf', year: 2011, color: 'أزرق', hours: 14,
        parts: ['محرك', 'ناقل حركة (جير)', 'كمبيوتر وكهرباء', 'رديتر'],
        notes: 'محرك 1.4 TSI، مجرب قبل الفك.',
        images: [wm('b/ba/VW_Golf_VI_1.4_%282010-05-08%29.JPG'), wm('a/a5/Volkswagen_Golf_VI_Xiamen_01_2022-07-14.jpg')] }),
      car({ make: 'BMW', model: '3 Series', year: 2009, color: 'أسود', hours: 40,
        parts: ['أضواء أمامية', 'كبوت', 'مرايات', 'جنوط وإطارات', 'كراسي', 'طبلون'],
        notes: 'عطل في المحرك فقط، الهيكل والصالون نظيفان.',
        images: [wm('1/1b/BMW_E90_kallerna.jpg'), wm('3/3d/BMW_E90_inside.jpg')] }),
      car({ make: 'Peugeot', model: '301', year: 2016, color: 'أبيض', hours: 96,
        parts: ['أبواب', 'صدام أمامي', 'طبلون', 'كراسي'],
        notes: '',
        images: [wm('3/36/Peugeot_301_%282012%29_IMG_8110.jpg'), wm('3/33/Peugeot_301_%282012%29_IMG_8115.jpg')] }),
    ] as any,
  },
  {
    email: `yard.zawiya${DOMAIN}`,
    fullName: 'خالد الزاوي',
    companyName: 'رابش الزاوية',
    address: 'الزاوية، الطريق الساحلي',
    latitude: 32.7522, longitude: 12.7278,
    phoneNumber: '+218910000104', whatsapp: '+218910000104',
    verificationStatus: 'pending',
    scrapyardCars: [
      car({ make: 'Chevrolet', model: 'Optra', year: 2010, color: 'فضي', hours: 120,
        parts: ['محرك', 'ناقل حركة (جير)', 'عفشة'],
        notes: 'السعر قابل للتفاوض.',
        images: [wm('0/07/2004_Chevrolet_Optra_1.6_LS%2C_front_left%2C_06-21-2024.jpg'),
          wm('9/98/2004_Chevrolet_Optra_1.6_LS%2C_rear_left%2C_06-21-2024.jpg')] }),
    ] as any,
  },
  {
    // A yard with no cars yet, to show that state in the directory.
    email: `yard.sabha${DOMAIN}`,
    fullName: 'عمر الفزاني',
    companyName: 'رابش سبها الجديد',
    address: 'سبها، حي الجديد',
    latitude: 27.0377, longitude: 14.4283,
    phoneNumber: '+218910000105', whatsapp: '+218910000105',
    verificationStatus: 'pending',
    scrapyardCars: [],
  },
];

const workshops: Partial<User>[] = [
  {
    email: `workshop.najm${DOMAIN}`,
    fullName: 'أحمد الورفلي',
    companyName: 'ورشة النجم للميكانيك',
    address: 'طرابلس، قرجي، شارع عمر المختار',
    latitude: 32.8761, longitude: 13.1265,
    phoneNumber: '+218910000201', whatsapp: '+218910000201',
    specializations: 'ميكانيك عام,كهرباء سيارات,فحص كمبيوتر',
    verificationStatus: 'approved',
  },
  {
    email: `workshop.itqan${DOMAIN}`,
    fullName: 'يوسف العبيدي',
    companyName: 'ورشة الإتقان للسمكرة والدهان',
    address: 'بنغازي، الفويهات',
    latitude: 32.0950, longitude: 20.0870,
    phoneNumber: '+218920000202', whatsapp: '+218920000202',
    specializations: 'سمكرة ودهان',
    verificationStatus: 'approved',
  },
  {
    email: `workshop.sabha${DOMAIN}`,
    fullName: 'إبراهيم التباوي',
    companyName: 'مركز سبها لصيانة التكييف',
    address: 'سبها، المنشية',
    latitude: 27.0450, longitude: 14.4350,
    phoneNumber: '+218910000203', whatsapp: '+218910000203',
    specializations: 'تكييف سيارات,كهرباء سيارات',
    verificationStatus: 'pending',
  },
];

async function main() {
  const usingPostgres = !!(process.env.DATABASE_URL || process.env.DB_HOST);
  if ((usingPostgres || process.env.NODE_ENV === 'production') && !args.includes('--force')) {
    console.error('Refusing to seed demo data into a Postgres/production database (real users would see it). Pass --force to override.');
    process.exit(1);
  }

  const app = await NestFactory.createApplicationContext(AppModule, { logger: ['error'] });
  try {
    const repo = app.get<Repository<User>>(getRepositoryToken(User));

    if (args.includes('--clean')) {
      const res = await repo.delete({ email: Like(`%${DOMAIN}`) });
      console.log(`Removed ${res.affected ?? 0} demo accounts.`);
      return;
    }

    const password = await bcrypt.hash('password123', 10);
    const rows = [
      ...scrapyards.map((u) => ({ ...u, supplierType: 'scrapyard', scrapyardCars: sanitizeScrapyardCars(u.scrapyardCars) })),
      ...workshops.map((u) => ({ ...u, supplierType: 'workshop' })),
    ];
    for (const row of rows) {
      const existing = await repo.findOne({ where: { email: row.email! } });
      await repo.save(
        repo.merge(existing ?? repo.create(), {
          ...row,
          role: UserRole.SUPPLIER,
          password,
          isActive: true,
          isApproved: true,
          isEmailVerified: true,
        } as Partial<User>),
      );
    }
    const cars = scrapyards.reduce((n, y) => n + (y.scrapyardCars?.length ?? 0), 0);
    console.log(`Seeded ${scrapyards.length} scrapyards (${cars} cars) and ${workshops.length} workshops. Password: password123`);
  } finally {
    await app.close();
  }
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
