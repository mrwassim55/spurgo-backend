import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:spurgo/core/models/libya_location_model.dart';
import 'package:spurgo/core/services/libya_location_repository.dart';
import 'package:spurgo/core/utils/local_photo.dart';
import 'package:spurgo/core/web/card_rows.dart';
import 'package:spurgo/core/widgets/libya_location_picker.dart';

void main() {
  testWidgets('CardRows shows every item exactly once, in order, whatever the column count', (tester) async {
    for (final columns in [1, 2, 3]) {
      for (final (header, footer) in [(0, 0), (1, 0), (1, 1)]) {
        for (var cards = 0; cards <= 7; cards++) {
          final count = header + cards + footer;
          final built = <int>[];
          await tester.pumpWidget(Builder(builder: (context) {
            final rows = CardRows(context, count, header: header, footer: footer, columns: columns);
            final build = rows.builder((_, i) {
              built.add(i);
              return const SizedBox();
            });
            for (var r = 0; r < rows.length; r++) {
              build(context, r);
            }
            return const SizedBox();
          }));
          expect(built, List.generate(count, (i) => i), reason: '$columns columns, $cards cards, $header+$footer');
        }
      }
    }
  });

  test('photoExtension reads the type from the content', () {
    expect(photoExtension([0x89, 0x50, 0x4E, 0x47]), 'png');
    expect(photoExtension('RIFF....WEBPVP8 '.codeUnits), 'webp');
    expect(photoExtension('GIF89a'.codeUnits), 'gif');
    expect(photoExtension([0xFF, 0xD8, 0xFF]), 'jpg');
    expect(photoExtension([]), 'jpg');
  });

  testWidgets('a new region stays picked when the form already had a location', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    final repo = Get.put(await tester.runAsync(() => LibyaLocationRepository().init()) as LibyaLocationRepository);
    final [first, second, ...] = repo.getRegions();
    final value = Rxn(LibyaLocation(regionId: first.id, cityId: first.cities.first.id));

    await tester.pumpWidget(GetMaterialApp(
      home: Scaffold(
        body: Obx(() => LibyaLocationPicker(initialValue: value.value, onChanged: (loc) => value.value = loc)),
      ),
    ));
    await tester.tap(find.text(first.name));
    await tester.pumpAndSettle();
    await tester.tap(find.text(second.name));
    await tester.pumpAndSettle();

    expect(value.value, isNull); // not complete until a city is picked
    expect(find.text(second.name), findsOneWidget);
  });
}
