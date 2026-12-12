import '../../auth/models/user_model.dart';

/// Request reference as shown everywhere — app screens, pushes, agent tools: SPG- + first 5 characters.
String requestRef(String id) => 'SPG-${(id.length >= 5 ? id.substring(0, 5) : id).toUpperCase()}';

class AccessoryRequest {
  final String id;
  final String? userId;
  final UserModel? user;
  final String vehicleType;
  final String manufactureCountry;
  final String vehicleYear;
  final String vehicleBrand;
  final String vehicleModel;
  final String vehicleEngine;
  final String fuelType;
  final String category;
  final String description;
  final String city;
  final String? region;
  final String address;
  final String? imageUrl;
  final String? vehicleImageUrl;
  final String? phoneNumber;
  final DateTime createdAt;
  final String status; // 'pending', 'matched', 'completed'
  final int quantity;
  final String? partNumber;
  final DateTime? offersDeadline;
  // Supplier view only: this store's answer (pending | offered | declined | unavailable).
  final String? targetStatus;

  /// Short reference shown to users (same as the server's requestRef).
  String get ref => requestRef(id);

  AccessoryRequest({
    required this.id,
    this.userId,
    this.user,
    required this.vehicleType,
    required this.manufactureCountry,
    required this.vehicleYear,
    required this.vehicleBrand,
    required this.vehicleModel,
    required this.vehicleEngine,
    required this.fuelType,
    required this.category,
    required this.description,
    required this.city,
    this.region,
    required this.address,
    this.imageUrl,
    this.vehicleImageUrl,
    this.phoneNumber,
    required this.createdAt,
    this.status = 'pending',
    this.quantity = 1,
    this.partNumber,
    this.offersDeadline,
    this.targetStatus,
  });

  static UserModel? _parseUser(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;
    try {
      return UserModel.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  factory AccessoryRequest.fromJson(Map<String, dynamic> json) {
    return AccessoryRequest(
      id: json['id']?.toString() ?? '',
      userId: json['user'] != null 
          ? json['user']['id']?.toString() 
          : json['userId']?.toString(),
      user: _parseUser(json['user']),
      vehicleType: json['vehicleType'] ?? '',
      manufactureCountry: json['manufactureCountry'] ?? '',
      vehicleYear: json['vehicleYear'] ?? '',
      vehicleBrand: json['vehicleBrand'] ?? '',
      vehicleModel: json['vehicleModel'] ?? '',
      vehicleEngine: json['vehicleEngine'] ?? '',
      fuelType: json['fuelType'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      city: json['city'] ?? '',
      region: json['region'],
      address: json['address'] ?? '',
      imageUrl: json['imageUrl'] ?? json['image'],
      vehicleImageUrl: json['vehicleImageUrl'] ?? json['carImage'],
      phoneNumber: json['phoneNumber'] ?? json['user']?['phoneNumber'],
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      status: json['status'] ?? 'pending',
      quantity: int.tryParse('${json['quantity'] ?? 1}') ?? 1,
      partNumber: json['partNumber']?.toString(),
      offersDeadline: json['offersDeadline'] != null ? DateTime.tryParse(json['offersDeadline'].toString()) : null,
      targetStatus: json['targetStatus']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'vehicleType': vehicleType,
      'manufactureCountry': manufactureCountry,
      'vehicleYear': vehicleYear,
      'vehicleBrand': vehicleBrand,
      'vehicleModel': vehicleModel,
      'vehicleEngine': vehicleEngine,
      'fuelType': fuelType,
      'category': category,
      'description': description,
      'city': city,
      'region': region,
      'address': address,
      'imageUrl': imageUrl,
      'vehicleImageUrl': vehicleImageUrl,
      'phoneNumber': phoneNumber,
      'createdAt': createdAt.toIso8601String(),
      'status': status,
      'quantity': quantity,
      'partNumber': partNumber,
    };
  }
}
