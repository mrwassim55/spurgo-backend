import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LibyaCity {
  final String id;
  final String nameEn;
  final String nameAr;

  LibyaCity({
    required this.id,
    required this.nameEn,
    required this.nameAr,
  });

  factory LibyaCity.fromJson(Map<String, dynamic> json) {
    return LibyaCity(
      id: json['id'] as String,
      nameEn: json['name_en'] as String,
      nameAr: json['name_ar'] as String,
    );
  }

  String get name {
    final locale = Get.locale;
    if (locale != null && locale.languageCode == 'ar') {
      return nameAr;
    }
    return nameEn;
  }
}

class LibyaRegion {
  final String id;
  final String nameEn;
  final String nameAr;
  final List<LibyaCity> cities;

  LibyaRegion({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.cities,
  });

  factory LibyaRegion.fromJson(Map<String, dynamic> json) {
    final list = json['cities'] as List<dynamic>? ?? [];
    return LibyaRegion(
      id: json['id'] as String,
      nameEn: json['name_en'] as String,
      nameAr: json['name_ar'] as String,
      cities: list.map((item) => LibyaCity.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }

  String get name {
    final locale = Get.locale;
    if (locale != null && locale.languageCode == 'ar') {
      return nameAr;
    }
    return nameEn;
  }
}

class LibyaLocation {
  final String regionId;
  final String cityId;

  LibyaLocation({
    required this.regionId,
    required this.cityId,
  });
}
