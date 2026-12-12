import { OffersService } from './offers.service';

// One unlock opens every store on the same request; other requests and stray listings stay hidden.
describe('OffersService.maskOffer (per-request unlock)', () => {
  const svc = new (OffersService as any)() as OffersService;
  const customer = { id: 'c1', role: 'customer' };
  const offer = (id: string, requestId?: string) =>
    ({ id, request: requestId ? { id: requestId } : undefined, supplier: { id: 's-' + id, companyName: 'Store ' + id, phoneNumber: '0910000000' }, phoneNumber: '0910000000' }) as any;
  const unlocked = { offers: new Set(['o1']), requests: new Set(['r1']) };

  it('reveals the unlocked offer and every other offer on its request', () => {
    expect(svc.maskOffer(offer('o1', 'r1'), customer, unlocked).locked).toBe(false);
    const sibling = svc.maskOffer(offer('o2', 'r1'), customer, unlocked);
    expect(sibling.locked).toBe(false);
    expect((sibling.supplier as any).companyName).toBe('Store o2');
  });

  it('keeps offers on other requests and listings without a request hidden', () => {
    for (const o of [offer('o3', 'r2'), offer('o4')]) {
      const masked = svc.maskOffer(o, customer, unlocked);
      expect(masked.locked).toBe(true);
      expect(masked.phoneNumber).toBeNull();
      expect((masked.supplier as any).companyName).toBeUndefined();
    }
  });
});
