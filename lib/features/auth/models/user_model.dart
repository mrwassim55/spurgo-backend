/// One scrapyard car post: the car's details, the parts it still has, and its photos.
class ScrapyardCarPost {
  final String id;
  final String title; // "make model year", shown as the post heading
  final String make;
  final String model;
  final int? year;
  final String color;
  final List<String> parts;
  final String notes;
  final List<String> images;
  final DateTime createdAt;

  const ScrapyardCarPost({
    required this.id,
    required this.title,
    this.make = '',
    this.model = '',
    this.year,
    this.color = '',
    this.parts = const [],
    this.notes = '',
    required this.images,
    required this.createdAt,
  });

  static List<String> _strings(dynamic v) => v is List ? v.map((e) => '$e').toList() : const [];

  factory ScrapyardCarPost.fromJson(Map<String, dynamic> json) => ScrapyardCarPost(
        id: '${json['id'] ?? ''}',
        title: '${json['title'] ?? ''}',
        make: '${json['make'] ?? ''}',
        model: '${json['model'] ?? ''}',
        year: int.tryParse('${json['year']}'),
        color: '${json['color'] ?? ''}',
        parts: _strings(json['parts']),
        notes: '${json['notes'] ?? ''}',
        images: _strings(json['images']),
        createdAt: DateTime.tryParse('${json['createdAt']}') ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'make': make,
        'model': model,
        'year': year,
        'color': color,
        'parts': parts,
        'notes': notes,
        'images': images,
        'createdAt': createdAt.toUtc().toIso8601String(),
      };
}

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String role;
  final String? phoneNumber;
  final String? whatsapp;
  final String? companyName;
  final String? supplierType;
  final String? companyLogo;
  final String? taxId;
  final String? specializations;
  final List<String> scrapyardCarImages; // legacy flat list, replaced by scrapyardCars
  final List<ScrapyardCarPost> scrapyardCars;
  final String? region;
  final String? city;
  final String? address;
  final double? latitude;
  final double? longitude;
  final int points;
  final DateTime createdAt;
  final DateTime updatedAt;

  final String? avatar;
  final bool isActive;
  final bool isApproved;
  final List<String> verificationDocuments;
  final String verificationStatus;
  // Free trial: expires at trialEndsAt and only works during shop hours (server decides trialActiveNow).
  final DateTime? trialEndsAt;
  final bool trialActiveNow;
  final int shopOpenHour;
  final int shopCloseHour;
  // Paid searches bought / still unused (home banner: upgrade vs choose a plan).
  final int paidSearches;
  final int searchCredits;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.phoneNumber,
    this.whatsapp,
    this.companyName,
    this.supplierType,
    this.companyLogo,
    this.taxId,
    this.specializations,
    this.scrapyardCarImages = const [],
    this.scrapyardCars = const [],
    this.region,
    this.city,
    this.address,
    this.latitude,
    this.longitude,
    this.avatar,
    required this.points,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.isApproved = true,
    this.verificationDocuments = const [],
    this.verificationStatus = 'approved',
    this.trialEndsAt,
    this.trialActiveNow = false,
    this.shopOpenHour = 10,
    this.shopCloseHour = 16,
    this.paidSearches = 0,
    this.searchCredits = 0,
  });

  bool get trialExpired => trialEndsAt == null || DateTime.now().isAfter(trialEndsAt!);

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final parsedId = json['id'] ?? json['userId'];
    final parsedEmail = json['email'];
    final parsedRole = json['role'];

    if (parsedId == null || parsedId.toString().isEmpty) {
      throw const FormatException('Invalid user profile: missing or empty user id.');
    }
    final emailStr = parsedEmail?.toString() ?? '';
    final phoneStr = json['phoneNumber']?.toString() ?? '';
    if (emailStr.isEmpty && phoneStr.isEmpty) {
      throw const FormatException('Invalid user profile: missing both email and phoneNumber.');
    }
    if (parsedRole == null || (parsedRole != 'customer' && parsedRole != 'supplier' && parsedRole != 'admin' && parsedRole != 'moderator' && parsedRole != 'staff')) {
      throw FormatException('Invalid user profile: unknown or missing role "$parsedRole".');
    }

    List<String> docs = [];
    if (json['verificationDocuments'] != null) {
      if (json['verificationDocuments'] is List) {
        docs = (json['verificationDocuments'] as List).map((e) => e.toString()).toList();
      } else if (json['verificationDocuments'] is String) {
        docs = json['verificationDocuments'].toString().split(',').where((s) => s.trim().isNotEmpty).toList();
      }
    }

    final roleStr = parsedRole.toString();
    final status = json['verificationStatus'] ?? (roleStr == 'supplier' ? 'pending' : 'approved');
    final bool rawApproved = json['isApproved'] != null
        ? (json['isApproved'] == true || json['isApproved'] == 1 || json['isApproved'].toString() == 'true')
        : true;
    final isApprovedSupplier = rawApproved;

    return UserModel(
      id: parsedId.toString(),
      email: emailStr,
      fullName: json['fullName'] ?? 'User',
      role: roleStr,
      phoneNumber: json['phoneNumber'],
      whatsapp: json['whatsapp'],
      companyName: json['companyName'],
      supplierType: json['supplierType'],
      companyLogo: json['companyLogo'],
      taxId: json['taxId'],
      specializations: json['specializations'],
      scrapyardCarImages: (json['scrapyardCarImages'] is List)
          ? (json['scrapyardCarImages'] as List).map((e) => e.toString()).toList()
          : const [],
      scrapyardCars: (json['scrapyardCars'] is List)
          ? (json['scrapyardCars'] as List)
              .whereType<Map>()
              .map((e) => ScrapyardCarPost.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      region: json['region'],
      city: json['city'],
      address: json['address'],
      latitude: json['latitude'] is num ? (json['latitude'] as num).toDouble() : double.tryParse('${json['latitude'] ?? ''}'),
      longitude: json['longitude'] is num ? (json['longitude'] as num).toDouble() : double.tryParse('${json['longitude'] ?? ''}'),
      avatar: json['avatar'],
      points: json['points'] != null ? int.parse(json['points'].toString()) : 0,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      isActive: json['isActive'] != null ? (json['isActive'] == true || json['isActive'] == 1 || json['isActive'].toString() == 'true') : true,
      isApproved: isApprovedSupplier,
      verificationDocuments: docs,
      verificationStatus: status,
      trialEndsAt: json['trialEndsAt'] != null ? DateTime.tryParse(json['trialEndsAt'].toString())?.toLocal() : null,
      trialActiveNow: json['trialActiveNow'] == true,
      shopOpenHour: int.tryParse('${json['shopOpenHour'] ?? 10}') ?? 10,
      shopCloseHour: int.tryParse('${json['shopCloseHour'] ?? 16}') ?? 16,
      paidSearches: int.tryParse('${json['paidSearches'] ?? 0}') ?? 0,
      searchCredits: int.tryParse('${json['searchCredits'] ?? 0}') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'role': role,
      'phoneNumber': phoneNumber,
      'whatsapp': whatsapp,
      'companyName': companyName,
      'companyLogo': companyLogo,
      'taxId': taxId,
      'specializations': specializations,
      'region': region,
      'city': city,
      'address': address,
      'avatar': avatar,
      'points': points,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isActive': isActive,
      'isApproved': isApproved,
      'verificationDocuments': verificationDocuments,
      'verificationStatus': verificationStatus,
      'trialEndsAt': trialEndsAt?.toUtc().toIso8601String(),
      'trialActiveNow': trialActiveNow,
      'shopOpenHour': shopOpenHour,
      'shopCloseHour': shopCloseHour,
      'paidSearches': paidSearches,
      'searchCredits': searchCredits,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? role,
    String? phoneNumber,
    String? whatsapp,
    String? companyName,
    String? companyLogo,
    String? taxId,
    String? specializations,
    String? region,
    String? city,
    String? address,
    String? avatar,
    int? points,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      whatsapp: whatsapp ?? this.whatsapp,
      companyName: companyName ?? this.companyName,
      companyLogo: companyLogo ?? this.companyLogo,
      taxId: taxId ?? this.taxId,
      specializations: specializations ?? this.specializations,
      region: region ?? this.region,
      city: city ?? this.city,
      address: address ?? this.address,
      avatar: avatar ?? this.avatar,
      points: points ?? this.points,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      isApproved: isApproved,
      verificationDocuments: verificationDocuments,
      verificationStatus: verificationStatus,
      trialEndsAt: trialEndsAt,
      trialActiveNow: trialActiveNow,
      shopOpenHour: shopOpenHour,
      shopCloseHour: shopCloseHour,
      paidSearches: paidSearches,
      searchCredits: searchCredits,
    );
  }
}
