// Every admin-tunable value, persisted in SystemConfig (key = setting name).
export const DEFAULT_SETTINGS = {
  signupPoints: 10,
  consumptionRate: 25, // points needed to unlock one store contact
  trialHours: 4,
  shopOpenHour: 10, // Africa/Tripoli local time
  shopCloseHour: 16,
  responseWindowMinutes: 120, // how long a request accepts offers
  nudgeMaxCount: 2,
  nudgeIntervalMinutes: 30,
  maxTargetStores: 0, // 0 = every matching store
  // Points table (client doc §8 / §8.1)
  'pts.customer.paid': 10,
  'pts.customer.rating': 5,
  'pts.store.decline': 5,
  'pts.store.offer': 10,
  'pts.store.sale': 25,
  'pts.store.ratingRequest': 10,
  'pts.store.rated': 5,
};

export type Settings = typeof DEFAULT_SETTINGS;
export type SettingKey = keyof Settings;

// Ledger reason -> settings key holding its amount.
export const AWARDS = {
  signup: 'signupPoints',
  paid: 'pts.customer.paid',
  customer_rating: 'pts.customer.rating',
  decline: 'pts.store.decline',
  offer: 'pts.store.offer',
  sale: 'pts.store.sale',
  rating_request: 'pts.store.ratingRequest',
  rated: 'pts.store.rated',
} as const satisfies Record<string, SettingKey>;

export type AwardReason = keyof typeof AWARDS;

export function tripoliHour(now: Date): number {
  return Number(
    new Intl.DateTimeFormat('en-GB', {
      timeZone: 'Africa/Tripoli',
      hour: 'numeric',
      hourCycle: 'h23',
    }).format(now),
  );
}

// Trial = expires trialHours after signup AND only usable during shop hours.
export function isTrialActive(
  trialEndsAt: Date | string | null | undefined,
  s: Pick<Settings, 'shopOpenHour' | 'shopCloseHour'>,
  now = new Date(),
): boolean {
  if (!trialEndsAt || now >= new Date(trialEndsAt)) return false;
  const h = tripoliHour(now);
  return h >= s.shopOpenHour && h < s.shopCloseHour;
}

export type UnlockDecision = 'already' | 'trial' | 'credit' | 'points' | 'payment_required';

export function decideUnlock(o: {
  alreadyUnlocked: boolean;
  trialActive: boolean;
  hasCredit: boolean;
  wantsPoints: boolean;
  points: number;
  cost: number;
}): UnlockDecision {
  if (o.alreadyUnlocked) return 'already';
  if (o.trialActive) return 'trial';
  if (o.hasCredit) return 'credit';
  if (o.wantsPoints && o.points >= o.cost) return 'points';
  return 'payment_required';
}

// Nudge a store that hasn't answered, once someone else has, within limits.
export function shouldNudge(
  target: { status: string; nudges: number; lastNudgedAt?: Date | null },
  request: { status: string; offersDeadline?: Date | null; hasOffer: boolean },
  s: Pick<Settings, 'nudgeMaxCount' | 'nudgeIntervalMinutes'>,
  now = new Date(),
): boolean {
  if (target.status !== 'pending' || request.status !== 'pending') return false;
  if (!request.hasOffer) return false;
  if (request.offersDeadline && now >= new Date(request.offersDeadline)) return false;
  if (target.nudges >= s.nudgeMaxCount) return false;
  if (!target.lastNudgedAt) return true;
  return now.getTime() - new Date(target.lastNudgedAt).getTime() >= s.nudgeIntervalMinutes * 60_000;
}

export const NUDGE_MESSAGE =
  'تم استلام استجابة من أحد المتاجر لهذا الطلب. بادر بإرسال ردك بسرعة';

// One scrapyard car post. The app sends the whole list on every change.
export type ScrapyardCar = {
  id: string;
  title: string; // "make model year", shown as the post heading
  make: string;
  model: string;
  year: number | null;
  color: string;
  parts: string[]; // parts available from this car
  notes: string;
  images: string[];
  createdAt: string;
};

export const SCRAPYARD_MAX_CARS = 50;
export const SCRAPYARD_MAX_PHOTOS = 6;

// Trust boundary: keep only well-formed posts (title + at least one photo), trimmed and capped.
export function sanitizeScrapyardCars(raw: unknown): ScrapyardCar[] {
  if (!Array.isArray(raw)) return [];
  const str = (v: unknown, max: number) => (typeof v === 'string' ? v.trim().slice(0, max) : '');
  return raw
    .filter((c) => c && typeof c === 'object')
    .map((c: any) => ({
      id: str(c.id, 64) || `${Date.now()}-${Math.random().toString(36).slice(2, 8)}`,
      title: str(c.title, 80),
      make: str(c.make, 40),
      model: str(c.model, 40),
      year: Number.isInteger(c.year) && c.year >= 1950 && c.year <= 2100 ? c.year : null,
      color: str(c.color, 30),
      parts: (Array.isArray(c.parts) ? c.parts : [])
        .map((p: unknown) => str(p, 40))
        .filter(Boolean)
        .slice(0, 30),
      notes: str(c.notes, 300),
      images: (Array.isArray(c.images) ? c.images : [])
        .map((u: unknown) => str(u, 500))
        .filter((u: string) => /^(https?:\/\/|\/uploads\/)/.test(u)) // cloudinary or local-fallback upload
        .slice(0, SCRAPYARD_MAX_PHOTOS),
      createdAt: str(c.createdAt, 40) || new Date().toISOString(),
    }))
    .filter((c) => c.title && c.images.length)
    .slice(0, SCRAPYARD_MAX_CARS);
}
