import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:spurgo/core/network/api_result.dart';
import 'package:spurgo/features/home/screens/scrapyards_directory_screen.dart';
import 'package:spurgo/features/home/services/workshop_api_service.dart';
import 'package:spurgo/routes/app_pages.dart';
import 'package:spurgo/routes/app_routes.dart';

class FakeApi implements WorkshopApiService {
  FakeApi(this.data);
  final List<Map<String, dynamic>> data;
  @override
  Future<ApiResult<List<Map<String, dynamic>>>> fetchScrapyards() async => ApiResult.success(data);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> car(String id, String title, List<String> parts) =>
    {'id': id, 'title': title, 'make': title.split(' ').first, 'model': '', 'year': 2015, 'color': '',
     'parts': parts, 'notes': '', 'images': <String>[], 'createdAt': '2026-12-12T00:00:00Z'};

final yardsJson = [
  {'id': 'y1', 'companyName': 'رابش النجمة', 'address': 'طرابلس', 'phoneNumber': '0912345678',
   'verificationStatus': 'approved', 'latitude': 32.8, 'longitude': 13.1,
   'cars': [car('a', 'Toyota Camry 2015', ['محرك', 'أبواب']), car('b', 'BMW X3 2012', ['طبلون'])]},
  {'id': 'y2', 'companyName': 'Benghazi Yard', 'address': 'بنغازي', 'cars': []},
];

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  final yards = yardsJson.map(ScrapyardListing.fromJson).toList();

  test('filter: car text, part, yard name, and no match', () {
    expect(filterScrapyards(yards, '', ''), same(yards));
    final camry = filterScrapyards(yards, 'camry', '');
    expect(camry.map((y) => y.cars.map((c) => c.id)).toList(), [['a']]);
    expect(filterScrapyards(yards, '', 'طبلون').single.cars.single.id, 'b');
    expect(filterScrapyards(yards, 'engine', '').single.cars.single.id, 'a'); // English part name
    expect(filterScrapyards(yards, 'بنغازي', '').single.info['id'], 'y2'); // yard hit, no cars
    expect(filterScrapyards(yards, 'بنغازي', 'محرك'), isEmpty);
    expect(filterScrapyards(yards, 'zzz', ''), isEmpty);
  });

  test('whatsapp digits get the Libyan country code', () {
    expect(yards.first.whatsappDigits, '218912345678');
  });

  testWidgets('directory and car details render', (t) async {
    t.view.physicalSize = const Size(393 * 3, 852 * 3); // phone-sized screen
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    Get.reset();
    Get.put<WorkshopApiService>(FakeApi(yardsJson));
    await t.pumpWidget(GetMaterialApp(
      locale: const Locale('ar'),
      home: const ScrapyardsDirectoryScreen(),
      getPages: AppPages.pages.where((p) => p.name == AppRoutes.scrapyardCar).toList(),
    ));
    await t.pump();
    t.takeException(); // font asset noise
    await t.pump();
    expect(find.text('رابش النجمة'), findsOneWidget);
    expect(find.text('Toyota Camry 2015'), findsOneWidget);

    await t.tap(find.text('Toyota Camry 2015'));
    await t.pumpAndSettle();
    expect(find.text('القطع المتوفرة'), findsOneWidget);
    expect(find.text('اتصال'), findsOneWidget);
  });
}
