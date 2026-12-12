import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:spurgo/features/auth/controllers/auth_controller.dart';
import 'package:spurgo/features/auth/models/user_model.dart';
import 'package:spurgo/features/home/screens/supplier_workspace_setup_screen.dart';

class FakeAuth extends GetxController implements AuthController {
  FakeAuth(UserModel u) { currentUser.value = u; }
  @override
  final currentUser = Rxn<UserModel>();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

UserModel user({List<ScrapyardCarPost> cars = const [], String? address}) => UserModel(
      id: 'u', email: 'e', fullName: 'f', role: 'supplier', supplierType: 'scrapyard', points: 0,
      address: address, createdAt: DateTime(2026), updatedAt: DateTime(2026), scrapyardCars: cars);

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  final car = ScrapyardCarPost(
      id: '1', title: 'BMW X3 2015', make: 'BMW', model: 'X3', year: 2015, color: 'أبيض',
      parts: ['محرك', 'أبواب', 'صدام خلفي', 'طبلون'], notes: 'حادث أمامي', images: ['https://x/1.jpg', 'https://x/2.jpg'],
      createdAt: DateTime(2026, 12, 12));
  for (final c in [
    ('locked', user()),
    ('empty', user(address: 'tripoli')),
    ('with car', user(address: 'tripoli', cars: [car])),
  ]) {
    testWidgets('setup screen: ${c.$1}', (t) async {
      Get.reset();
      Get.put<AuthController>(FakeAuth(c.$2));
      await t.pumpWidget(const GetMaterialApp(locale: Locale('ar'), home: SupplierWorkspaceSetupScreen()));
      await t.pump();
      t.takeException();
      await t.drag(find.byType(SingleChildScrollView), const Offset(0, -900));
      await t.pump();
      expect(find.text('حفظ الموقع'), findsOneWidget);
      if (c.$1 == 'with car') expect(find.text('BMW X3 2015'), findsOneWidget);
      if (c.$1 == 'empty') expect(find.text('لم تضف أي سيارة بعد'), findsOneWidget);
    });
  }
}
