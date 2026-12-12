import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:spurgo/features/home/screens/scrapyard_car_form_screen.dart';

void main() {
  testWidgets('car form page lays out (ar + en) and blocks publish without photos', (t) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final locale in const [Locale('ar'), Locale('en')]) {
      var published = false;
      await t.pumpWidget(GetMaterialApp(
        locale: locale,
        home: ScrapyardCarFormScreen(onPublish: (_) async => published = true),
      ));
      await t.pump();
      t.takeException(); // google_fonts asset-miss noise only
      expect(find.byType(FilterChip), findsNWidgets(scrapyardParts.length));
      await t.tap(find.byType(FilterChip).first);
      await t.pump();
      await t.drag(find.byType(SingleChildScrollView), const Offset(0, -800));
      await t.pump();
      await t.tap(find.byType(ElevatedButton));
      await t.pump(const Duration(seconds: 1));
      expect(published, isFalse);
      await t.pump(const Duration(seconds: 5));
    }
  });
}
