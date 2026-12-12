import { decideUnlock, isTrialActive, shouldNudge, sanitizeScrapyardCars, SCRAPYARD_MAX_CARS, SCRAPYARD_MAX_PHOTOS } from './rules';

// Tripoli is UTC+2 all year.
const at = (hhmm: string) => new Date(`2026-11-10T${hhmm}:00+02:00`);
const shop = { shopOpenHour: 10, shopCloseHour: 16 };

describe('isTrialActive', () => {
  const ends = at('15:00');
  it('active inside shop hours before expiry', () => expect(isTrialActive(ends, shop, at('11:00'))).toBe(true));
  it('inactive before opening', () => expect(isTrialActive(ends, shop, at('09:59'))).toBe(false));
  it('inactive after expiry', () => expect(isTrialActive(ends, shop, at('15:00'))).toBe(false));
  it('inactive after closing even if not expired', () =>
    expect(isTrialActive(at('23:00'), shop, at('16:00'))).toBe(false));
  it('inactive with no trial', () => expect(isTrialActive(null, shop, at('11:00'))).toBe(false));
});

describe('decideUnlock', () => {
  const base = { alreadyUnlocked: false, trialActive: false, hasCredit: false, wantsPoints: false, points: 0, cost: 25 };
  it('order: already > trial > credit > points', () => {
    expect(decideUnlock({ ...base, alreadyUnlocked: true, trialActive: true })).toBe('already');
    expect(decideUnlock({ ...base, trialActive: true, hasCredit: true })).toBe('trial');
    expect(decideUnlock({ ...base, hasCredit: true, wantsPoints: true, points: 99 })).toBe('credit');
    expect(decideUnlock({ ...base, wantsPoints: true, points: 25 })).toBe('points');
  });
  it('points only when asked and affordable', () => {
    expect(decideUnlock({ ...base, points: 99 })).toBe('payment_required');
    expect(decideUnlock({ ...base, wantsPoints: true, points: 24 })).toBe('payment_required');
  });
});

describe('shouldNudge', () => {
  const s = { nudgeMaxCount: 2, nudgeIntervalMinutes: 30 };
  const now = at('12:00');
  const req = { status: 'pending', offersDeadline: at('14:00'), hasOffer: true };
  const t = { status: 'pending', nudges: 0, lastNudgedAt: null };
  it('nudges a silent store once another replied', () => expect(shouldNudge(t, req, s, now)).toBe(true));
  it('never nudges stores that replied or declined', () => {
    expect(shouldNudge({ ...t, status: 'offered' }, req, s, now)).toBe(false);
    expect(shouldNudge({ ...t, status: 'declined' }, req, s, now)).toBe(false);
  });
  it('waits for first reply', () => expect(shouldNudge(t, { ...req, hasOffer: false }, s, now)).toBe(false));
  it('stops on closed request or past deadline', () => {
    expect(shouldNudge(t, { ...req, status: 'completed' }, s, now)).toBe(false);
    expect(shouldNudge(t, { ...req, offersDeadline: at('11:59') }, s, now)).toBe(false);
  });
  it('respects max count and interval', () => {
    expect(shouldNudge({ ...t, nudges: 2 }, req, s, now)).toBe(false);
    expect(shouldNudge({ ...t, nudges: 1, lastNudgedAt: at('11:45') }, req, s, now)).toBe(false);
    expect(shouldNudge({ ...t, nudges: 1, lastNudgedAt: at('11:30') }, req, s, now)).toBe(true);
  });
});

describe('sanitizeScrapyardCars', () => {
  const ok = {
    id: 'a', title: ' Camry 2015 ', make: 'Toyota', model: 'Camry', year: 2015, color: 'white',
    parts: ['محرك'], notes: 'doors', images: ['https://x/1.jpg'], createdAt: '2026-12-12',
  };
  it('keeps a valid post, trimmed', () =>
    expect(sanitizeScrapyardCars([ok])).toEqual([{ ...ok, title: 'Camry 2015' }]));
  it('drops posts without a title or photo, and non-url images', () =>
    expect(sanitizeScrapyardCars([{ ...ok, title: ' ' }, { ...ok, images: ['javascript:x', 5] }, 'junk', null])).toEqual([]));
  it('caps photos and posts', () => {
    const many = Array.from({ length: 60 }, (_, i) => ({ ...ok, id: `${i}`, images: Array(9).fill('https://x/1.jpg') }));
    const out = sanitizeScrapyardCars(many);
    expect(out).toHaveLength(SCRAPYARD_MAX_CARS);
    expect(out[0].images).toHaveLength(SCRAPYARD_MAX_PHOTOS);
  });
  it('accepts local-fallback upload paths', () =>
    expect(sanitizeScrapyardCars([{ ...ok, images: ['/uploads/a.jpg'] }])[0].images).toEqual(['/uploads/a.jpg']));
  it('drops a bad year and junk parts', () => {
    const [c] = sanitizeScrapyardCars([{ ...ok, year: 1800, parts: ['', 7, 'أبواب'] }]);
    expect(c.year).toBeNull();
    expect(c.parts).toEqual(['أبواب']);
  });
  it('non-array clears the list', () => expect(sanitizeScrapyardCars('x')).toEqual([]));
});
