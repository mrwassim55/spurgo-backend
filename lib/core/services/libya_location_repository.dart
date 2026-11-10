import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../models/libya_location_model.dart';

class LibyaLocationRepository extends GetxService {
  final List<LibyaRegion> _regions = [];

  Future<LibyaLocationRepository> init() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/libya_locations.json');
      final Map<String, dynamic> data = json.decode(jsonString);
      final List<dynamic> regionsList = data['regions'] ?? [];
      
      _regions.clear();
      for (final jsonRegion in regionsList) {
        _regions.add(LibyaRegion.fromJson(jsonRegion as Map<String, dynamic>));
      }
      print('LibyaLocationRepository: Loaded ${_regions.length} regions.');
    } catch (e) {
      print('LibyaLocationRepository: Error loading location data: $e');
    }
    return this;
  }

  List<LibyaRegion> getRegions() {
    return _regions;
  }

  List<LibyaCity> getCitiesForRegion(String regionId) {
    final region = _regions.firstWhereOrNull((r) => r.id == regionId);
    return region?.cities ?? [];
  }

  LibyaRegion? getRegionById(String? regionId) {
    if (regionId == null) return null;
    return _regions.firstWhereOrNull((r) => r.id == regionId);
  }

  LibyaCity? getCityById(String? regionId, String? cityId) {
    if (regionId == null || cityId == null) return null;
    final cities = getCitiesForRegion(regionId);
    return cities.firstWhereOrNull((c) => c.id == cityId);
  }

  String getRegionName(String? regionId) {
    if (regionId == null) return '';
    final region = getRegionById(regionId);
    return region?.name ?? regionId;
  }

  String getCityName(String? regionId, String? cityId) {
    if (regionId == null || cityId == null) return '';
    final city = getCityById(regionId, cityId);
    return city?.name ?? cityId;
  }
}
