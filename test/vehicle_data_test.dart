import 'package:flutter_test/flutter_test.dart';
import 'package:spurgo/core/utils/car_data.dart';

void main() {
  group('Vehicle Data Brand and Model Retrieval Tests', () {
    test('should retrieve correct brands and models for Cars', () {
      final GermanCarBrands = getBrandsForCountry('Germany (European)', 'Car');
      expect(GermanCarBrands, contains('BMW'));
      expect(GermanCarBrands, contains('Mercedes-Benz'));
      expect(GermanCarBrands, isNot(contains('BMW Motorrad')));

      final BMWModels = getModelsForBrand('BMW', 'Car');
      expect(BMWModels, contains('3 Series'));
      expect(BMWModels, contains('X5'));
      expect(BMWModels, isNot(contains('R1250GS')));
    });

    test('should retrieve correct brands and models for Bikes', () {
      final GermanBikeBrands = getBrandsForCountry('Germany (European)', 'Bike');
      expect(GermanBikeBrands, contains('BMW Motorrad'));
      expect(GermanBikeBrands, contains('KTM'));
      expect(GermanBikeBrands, isNot(contains('BMW')));

      final BMWMotorradModels = getModelsForBrand('BMW Motorrad', 'Bike');
      expect(BMWMotorradModels, contains('R1250GS'));
      expect(BMWMotorradModels, contains('S1000RR'));
      expect(BMWMotorradModels, isNot(contains('3 Series')));
    });

    test('should retrieve correct brands and models for Trucks', () {
      final GermanTruckBrands = getBrandsForCountry('Germany (European)', 'Truck');
      expect(GermanTruckBrands, contains('Mercedes-Benz Trucks'));
      expect(GermanTruckBrands, contains('MAN'));
      expect(GermanTruckBrands, contains('Volvo Trucks'));
      expect(GermanTruckBrands, isNot(contains('BMW')));

      final mercedesTruckModels = getModelsForBrand('Mercedes-Benz Trucks', 'Truck');
      expect(mercedesTruckModels, contains('Actros'));
      expect(mercedesTruckModels, contains('Unimog'));
      expect(mercedesTruckModels, isNot(contains('C-Class')));
    });
  });

  group('Vehicle Model Specs, Years, and Engine Capacity Tests', () {
    test('BMW M3 should return accurate production years and filtered engines', () {
      final years = getYearsForModel('BMW', 'M3');
      expect(years, contains('2018'));
      expect(years, contains('2010'));
      expect(years, contains('1986'));
      expect(years, isNot(contains('1980')));

      final engines2018 = getEnginesForModelAndYear('BMW', 'M3', '2018');
      expect(engines2018, contains('3.0L Twin-Turbo I6'));

      final engines2010 = getEnginesForModelAndYear('BMW', 'M3', '2010');
      expect(engines2010, contains('4.0L V8'));
      expect(engines2010, isNot(contains('3.0L Twin-Turbo I6')));
    });

    test('Tesla Cybertruck should return exact years 2023-2026 and electric engines', () {
      final years = getYearsForModel('Tesla', 'Cybertruck');
      expect(years, equals(['2026', '2025', '2024', '2023']));

      final engines = getEnginesForModelAndYear('Tesla', 'Cybertruck');
      expect(engines, contains('Tri-Motor Cyberbeast'));
      expect(engines, contains('Dual-Motor AWD'));
    });

    test('Audi Q7 should return exact verified years (2005-2026) and never 1995', () {
      final years = getYearsForModel('Audi', 'Q7');
      expect(years, contains('2005'));
      expect(years, contains('2026'));
      expect(years, isNot(contains('1995')));
      expect(years, isNot(contains('2000')));

      final engines2010 = getEnginesForModelAndYear('Audi', 'Q7', '2010');
      expect(engines2010, contains('3.0L TDI'));
    });

    test('Unknown or missing model should return default fallback lists without blocking', () {
      final fallbackYears = getYearsForModel('CustomBrand', 'RareModel');
      expect(fallbackYears, contains('2024'));
      expect(fallbackYears, contains('2015'));

      final fallbackEngines = getEnginesForModelAndYear('CustomBrand', 'RareModel', '2020');
      expect(fallbackEngines, contains('2.0L'));
      expect(fallbackEngines, contains('3.0L'));
    });
  });
}
