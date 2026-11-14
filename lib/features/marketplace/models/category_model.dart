class CategoryModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String slug;
  final String icon;
  final String scope;
  final int displayOrder;
  final bool isActive;

  CategoryModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    this.slug = '',
    this.icon = 'fa-cogs',
    this.scope = 'all',
    this.displayOrder = 0,
    this.isActive = true,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id']?.toString() ?? '',
      nameAr: json['nameAr']?.toString() ?? '',
      nameEn: json['nameEn']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      icon: json['icon']?.toString() ?? 'fa-cogs',
      scope: json['scope']?.toString() ?? 'all',
      displayOrder: json['displayOrder'] is int
          ? json['displayOrder']
          : int.tryParse(json['displayOrder']?.toString() ?? '0') ?? 0,
      isActive: json['isActive'] == null ? true : (json['isActive'] == true || json['isActive'] == 1 || json['isActive'] == 'true'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nameAr': nameAr,
      'nameEn': nameEn,
      'slug': slug,
      'icon': icon,
      'scope': scope,
      'displayOrder': displayOrder,
      'isActive': isActive,
    };
  }

  String localizedName(bool isArabic) => isArabic ? nameAr : (nameEn.isNotEmpty ? nameEn : nameAr);
}

