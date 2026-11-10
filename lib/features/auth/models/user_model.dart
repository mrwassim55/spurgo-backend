class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String role;
  final String? phoneNumber;
  final String? whatsapp;
  final String? companyName;
  final String? companyLogo;
  final String? taxId;
  final String? specializations;
  final String? region;
  final String? city;
  final String? address;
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

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.phoneNumber,
    this.whatsapp,
    this.companyName,
    this.companyLogo,
    this.taxId,
    this.specializations,
    this.region,
    this.city,
    this.address,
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
  });

  bool get trialExpired => trialEndsAt == null || DateTime.now().isAfter(trialEndsAt!);

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final parsedId = json['id'] ?? json['userId'];
    final parsedEmail = json['email'];
    final parsedRole = json['role'];

    if (parsedId == null || parsedId.toString().isEmpty) {
      throw const FormatException('Invalid user profile: missing or empty user id.');
    }
    if (parsedEmail == null || parsedEmail.toString().isEmpty) {
      throw const FormatException('Invalid user profile: missing or empty email.');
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

    final status = json['verificationStatus'] ?? (parsedRole.toString() == 'supplier' ? 'pending' : 'approved');
    final roleStr = parsedRole.toString();
    final bool rawApproved = json['isApproved'] != null
        ? (json['isApproved'] == true || json['isApproved'] == 1 || json['isApproved'].toString() == 'true')
        : (roleStr != 'supplier');
    final isApprovedSupplier = (roleStr == 'supplier') ? (rawApproved && status == 'approved') : rawApproved;

    return UserModel(
      id: parsedId.toString(),
      email: parsedEmail.toString(),
      fullName: json['fullName'] ?? 'User',
      role: roleStr,
      phoneNumber: json['phoneNumber'],
      whatsapp: json['whatsapp'],
      companyName: json['companyName'],
      companyLogo: json['companyLogo'],
      taxId: json['taxId'],
      specializations: json['specializations'],
      region: json['region'],
      city: json['city'],
      address: json['address'],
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
    );
  }
}
