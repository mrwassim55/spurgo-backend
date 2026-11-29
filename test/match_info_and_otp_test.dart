import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:spurgo/features/auth/controllers/auth_controller.dart';
import 'package:spurgo/features/auth/models/user_model.dart';
import 'package:spurgo/features/auth/screens/otp_verification_screen.dart';
import 'package:spurgo/features/notifications/match_party.dart';
import 'package:spurgo/features/offers/models/offer_model.dart';
import 'package:spurgo/features/requests/models/accessory_request_model.dart';

class _FakeAuth extends GetxController implements AuthController {
  @override
  final isLoading = false.obs;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

UserModel _user(String role, {String? phone, String? region, String? city, String? address, String? company}) =>
    UserModel.fromJson({
      'id': role,
      'email': '$role@x.ly',
      'fullName': role == 'supplier' ? 'Ahmed' : 'Client',
      'role': role,
      'phoneNumber': phone,
      'region': region,
      'city': city,
      'address': address,
      'companyName': company,
      'isApproved': true,
      'verificationStatus': 'approved',
      'createdAt': DateTime(2026).toIso8601String(),
      'updatedAt': DateTime(2026).toIso8601String(),
    });

void main() {
  setUp(Get.reset);

  group('match info shows the store, not the customer', () {
    final request = AccessoryRequest.fromJson({
      'id': 'r1', 'phoneNumber': '0910000001', 'region': 'CLIENT-REGION', 'city': 'CLIENT-CITY',
      'address': 'client street', 'createdAt': DateTime(2026).toIso8601String(),
    });
    final store = _user('supplier', phone: '0920000002', region: 'STORE-REGION', city: 'STORE-CITY', address: 'store street', company: 'Spare Parts Co');

    test('store phone and store location win over the request', () {
      final p = MatchParty.of(store, request: request);
      expect(p.isStore, isTrue);
      expect(p.title, 'Spare Parts Co');
      expect(p.phone, '0920000002');
      expect(p.location, contains('store street'));
      expect(p.location, contains('STORE-CITY'));
      expect(p.location, isNot(contains('client')));
      expect(p.location, isNot(contains('CLIENT')));
    });

    test('a store without a profile location uses where its offer was posted, never the request', () {
      final bare = _user('supplier');
      final offer = Offer.fromJson({
        'id': 'o1', 'price': 10, 'condition': 'new', 'deliveryTime': '1', 'description': '', 'city': 'OFFER-CITY',
        'region': 'OFFER-REGION', 'status': 'pending', 'phoneNumber': '0930000003', 'createdAt': DateTime(2026).toIso8601String(),
      });
      final p = MatchParty.of(bare, request: request, offer: offer);
      expect(p.phone, '0930000003');
      expect(p.location, contains('OFFER-CITY'));
      expect(p.location, isNot(contains('CLIENT')));
    });

    test('a store sees the customer with the request delivery place', () {
      final p = MatchParty.of(_user('customer', phone: '0919999999'), request: request);
      expect(p.isStore, isFalse);
      expect(p.phone, '0910000001');
      expect(p.location, contains('client street'));
    });
  });

  testWidgets('OTP boxes fill left to right in Arabic', (tester) async {
    Get.put<AuthController>(_FakeAuth());
    await tester.pumpWidget(const GetMaterialApp(locale: Locale('ar'), home: Directionality(textDirection: TextDirection.rtl, child: OtpVerificationScreen())));
    await tester.pump();
    final boxes = find.byType(TextField);
    expect(boxes, findsNWidgets(6));
    final xs = List.generate(6, (i) => tester.getTopLeft(boxes.at(i)).dx);
    for (var i = 1; i < 6; i++) {
      expect(xs[i], greaterThan(xs[i - 1]), reason: 'box ${i + 1} must be right of box $i');
    }
    await tester.pumpWidget(const SizedBox()); // stop the countdown timer
  });
}
