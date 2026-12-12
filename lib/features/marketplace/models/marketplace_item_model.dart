class MarketplaceItemModel {
  final String id;
  final String titleAr;
  final String? titleEn;
  final String? partNumber;
  final String make;
  final String model;
  final int? yearStart;
  final int? yearEnd;
  final String category;
  final String condition;
  final double price;
  final double? originalPrice;
  final String currency;
  final int stockQuantity;
  final bool isAvailable;
  final bool isFeatured;
  final String? description;
  final List<String> images;
  final String city;
  final String? contactPhone;
  final String? contactWhatsapp;
  final int viewsCount;
  final DateTime? createdAt;

  MarketplaceItemModel({
    required this.id,
    required this.titleAr,
    this.titleEn,
    this.partNumber,
    required this.make,
    required this.model,
    this.yearStart,
    this.yearEnd,
    required this.category,
    required this.condition,
    required this.price,
    this.originalPrice,
    this.currency = 'LYD',
    this.stockQuantity = 1,
    this.isAvailable = true,
    this.isFeatured = false,
    this.description,
    this.images = const [],
    this.city = 'طرابلس',
    this.contactPhone,
    this.contactWhatsapp,
    this.viewsCount = 0,
    this.createdAt,
  });

  factory MarketplaceItemModel.fromJson(Map<String, dynamic> json) {
    List<String> parsedImages = [];
    if (json['images'] is List) {
      parsedImages = (json['images'] as List).map((e) => e.toString()).toList();
    } else if (json['images'] is String && (json['images'] as String).trim().isNotEmpty) {
      parsedImages = (json['images'] as String).split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }

    return MarketplaceItemModel(
      id: json['id']?.toString() ?? '',
      titleAr: json['titleAr']?.toString() ?? json['title']?.toString() ?? '',
      titleEn: json['titleEn']?.toString(),
      partNumber: json['partNumber']?.toString(),
      make: json['make']?.toString() ?? 'الكل',
      model: json['model']?.toString() ?? '',
      yearStart: json['yearStart'] != null ? int.tryParse(json['yearStart'].toString()) : null,
      yearEnd: json['yearEnd'] != null ? int.tryParse(json['yearEnd'].toString()) : null,
      category: json['category']?.toString() ?? 'قطع المحرك',
      condition: json['condition']?.toString() ?? 'new',
      price: json['price'] != null ? (double.tryParse(json['price'].toString()) ?? 0.0) : 0.0,
      originalPrice: json['originalPrice'] != null ? double.tryParse(json['originalPrice'].toString()) : null,
      currency: json['currency']?.toString() ?? 'LYD',
      stockQuantity: json['stockQuantity'] != null ? (int.tryParse(json['stockQuantity'].toString()) ?? 1) : 1,
      isAvailable: json['isAvailable'] == null ? true : (json['isAvailable'] == true || json['isAvailable'].toString() == 'true' || json['isAvailable'].toString() == '1'),
      isFeatured: json['isFeatured'] == true || json['isFeatured'].toString() == 'true' || json['isFeatured'].toString() == '1',
      description: json['description']?.toString(),
      images: parsedImages,
      city: json['city']?.toString() ?? 'طرابلس',
      contactPhone: json['contactPhone']?.toString(),
      contactWhatsapp: json['contactWhatsapp']?.toString(),
      viewsCount: json['viewsCount'] != null ? (int.tryParse(json['viewsCount'].toString()) ?? 0) : 0,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  String displayTitle(bool isArabic) {
    if (isArabic) {
      return titleAr.isNotEmpty ? titleAr : (titleEn ?? '');
    }
    return (titleEn != null && titleEn!.isNotEmpty) ? titleEn! : titleAr;
  }

  String get primaryImage {
    if (images.isNotEmpty) {
      final first = images[0].trim();
      if (first.isNotEmpty) return first;
    }
    return '';
  }

  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  int get discountPercentage {
    if (!hasDiscount || originalPrice == 0) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  String displayCurrency(bool isArabic) {
    final c = currency.trim().toUpperCase();
    if (isArabic && (c.isEmpty || c == 'LYD' || c == 'د.ل')) {
      return 'د.ل';
    }
    if (!isArabic && (c.isEmpty || c == 'د.ل' || c == 'LYD')) {
      return 'LYD';
    }
    return currency;
  }

  String conditionLabel(bool isArabic) {
    switch (condition.toLowerCase()) {
      case 'oem':
        return isArabic ? 'أصلي وكالة' : 'OEM Original';
      case 'new':
        return isArabic ? 'جديد' : 'Brand New';
      case 'used':
        return isArabic ? 'مستعمل ممتاز' : 'Used (Good)';
      case 'aftermarket':
        return isArabic ? 'تجاري درجة أولى' : 'Aftermarket';
      default:
        return condition;
    }
  }

  String compatibilityText(bool isArabic) {
    final buffer = StringBuffer();
    if (make.isNotEmpty && make != 'الكل') {
      buffer.write(make);
    }
    if (model.isNotEmpty && model != 'الكل') {
      if (buffer.isNotEmpty) buffer.write(' ');
      buffer.write(model);
    }
    if (yearStart != null) {
      if (buffer.isNotEmpty) buffer.write(' (');
      buffer.write('$yearStart');
      if (yearEnd != null && yearEnd != yearStart) {
        buffer.write(' - $yearEnd');
      }
      buffer.write(')');
    }
    final text = buffer.toString().trim();
    return text.isNotEmpty ? text : (isArabic ? 'متوافق مع عدة موديلات' : 'Multi-model compatibility');
  }
}

