import 'package:flutter_test/flutter_test.dart';
import 'package:spurgo/features/auth/models/user_model.dart';
import 'package:spurgo/features/notifications/models/notification_model.dart';
import 'package:spurgo/features/notifications/notification_router.dart';

UserModel _u(String id) => UserModel(id: id, email: '$id@x', fullName: id, role: 'customer', points: 0, createdAt: DateTime(2026), updatedAt: DateTime(2026));

NotificationModel _n(String type, {String sender = 'a', String receiver = 'a', String? title}) => NotificationModel(
      id: '1', sender: _u(sender), receiver: _u(receiver), type: type, status: 'accepted', message: 'x', title: title, createdAt: DateTime(2026));

void main() {
  test('system notices vs customer–store match cards', () {
    expect(_n('new_offer').isSystem, isTrue);
    expect(_n('match_request', sender: 'customer', receiver: 'store').isSystem, isFalse);
    expect(_n('match_accepted', sender: 'store', receiver: 'customer').isSystem, isFalse);
    // Older notices were saved as match requests sent to oneself.
    expect(_n('match_request').isSystem, isTrue);
  });

  test('older notices are recognised from their words', () {
    expect(NotificationRouter.legacyType('عرض جديد على طلبك: وصلك عرض'), 'new_offer');
    expect(NotificationRouter.legacyType('طلب قطعة جديد: Toyota Camry'), 'new_request');
    expect(NotificationRouter.legacyType('تم الدفع بنجاح!: 10 د.ل'), 'payment_success');
    expect(NotificationRouter.legacyType('شيء آخر'), 'system');
  });

  test('every server notice type has its own look', () {
    const types = ['new_offer', 'request_sent', 'new_request', 'request_nudge', 'request_update', 'request_cancelled',
      'all_stores_declined', 'offer_unlocked', 'sale_confirmed', 'rate_request', 'new_rating', 'payment_success',
      'store_verified', 'marketplace_product', 'broadcast'];
    final fallback = NotificationRouter.style('unknown').badge;
    for (final t in types) {
      expect(NotificationRouter.style(t).badge, isNot(fallback), reason: t);
    }
  });
}
