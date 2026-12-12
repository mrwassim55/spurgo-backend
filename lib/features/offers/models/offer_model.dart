import '../../requests/models/accessory_request_model.dart';
import '../../auth/models/user_model.dart';

class Offer {
  final String id;
  final String? requestId;
  final AccessoryRequest? request;
  final UserModel? supplier;
  final double price;
  final String condition;
  final String deliveryTime;
  final String? notes;
  final String description;
  final String city;
  final String region;
  final String status;
  final DateTime createdAt;
  final int quantity;
  final bool inStore;
  final String? vehicleBrand;
  final String? vehicleModel;
  final String? vehicleYear;
  final String? vehicleEngine;
  final String? fuelType;
  final String? category;
  final String? vehicleType;
  final String? manufactureCountry;
  final String? brandOriginCountry;
  final String? phoneNumber;
  // Server hides the store (name/phone) until the customer unlocks this offer.
  final bool locked;
  final DateTime? completedAt;
  final DateTime? ratingRequestedAt;
  final int? rating;
  // Store's photo of the actual part, and what it offers on top (delivery / exchange).
  final String? imageUrl;
  final bool deliveryAvailable;
  final bool exchangeAvailable;

  Offer({
    required this.id,
    this.requestId,
    this.request,
    this.supplier,
    required this.price,
    required this.condition,
    required this.deliveryTime,
    this.notes,
    required this.description,
    required this.city,
    required this.region,
    required this.status,
    required this.createdAt,
    this.quantity = 1,
    this.inStore = false,
    this.vehicleBrand,
    this.vehicleModel,
    this.vehicleYear,
    this.vehicleEngine,
    this.fuelType,
    this.category,
    this.vehicleType,
    this.manufactureCountry,
    this.brandOriginCountry,
    this.phoneNumber,
    this.locked = false,
    this.completedAt,
    this.ratingRequestedAt,
    this.rating,
    this.imageUrl,
    this.deliveryAvailable = false,
    this.exchangeAvailable = false,
  });

  static UserModel? _parseSupplier(dynamic raw) {
    if (raw is! Map<String, dynamic> || raw['id'] == null) return null;
    try {
      return UserModel.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  static DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());

  factory Offer.fromJson(Map<String, dynamic> json) {
    return Offer(
      id: json['id'] ?? '',
      requestId: json['requestId'] ?? json['request']?['id'],
      request: json['request'] != null ? AccessoryRequest.fromJson(json['request']) : null,
      supplier: json['locked'] == true ? null : _parseSupplier(json['supplier']),
      price: json['price'] != null 
          ? (double.tryParse(json['price'].toString()) ?? 0.0)
          : 0.0,
      condition: json['condition'] ?? 'New',
      deliveryTime: json['deliveryTime'] ?? '',
      notes: json['notes'],
      description: json['description'] ?? '',
      city: json['city'] ?? '',
      region: json['region'] ?? '',
      status: json['status'] ?? 'pending',
      createdAt: json['createdAt'] != null 
          ? (DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      quantity: json['quantity'] != null ? int.tryParse(json['quantity'].toString()) ?? 1 : 1,
      inStore: json['inStore'] ?? false,
      vehicleBrand: json['vehicleBrand'],
      vehicleModel: json['vehicleModel'],
      vehicleYear: json['vehicleYear'],
      vehicleEngine: json['vehicleEngine'],
      fuelType: json['fuelType'],
      category: json['category'],
      vehicleType: json['vehicleType'],
      manufactureCountry: json['manufactureCountry'],
      brandOriginCountry: json['brandOriginCountry'],
      phoneNumber: json['phoneNumber'] ?? json['supplier']?['phoneNumber'],
      locked: json['locked'] == true,
      completedAt: _date(json['completedAt']),
      ratingRequestedAt: _date(json['ratingRequestedAt']),
      rating: json['rating'] != null ? int.tryParse(json['rating'].toString()) : null,
      imageUrl: (json['imageUrl'] ?? '').toString().trim().isEmpty ? null : json['imageUrl'].toString(),
      deliveryAvailable: json['deliveryAvailable'] == true || json['deliveryAvailable'] == 1,
      exchangeAvailable: json['exchangeAvailable'] == true || json['exchangeAvailable'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requestId': requestId,
      'price': price,
      'condition': condition,
      'deliveryTime': deliveryTime,
      'notes': notes,
      'description': description,
      'city': city,
      'region': region,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'quantity': quantity,
      'inStore': inStore,
      'vehicleBrand': vehicleBrand,
      'vehicleModel': vehicleModel,
      'vehicleYear': vehicleYear,
      'vehicleEngine': vehicleEngine,
      'fuelType': fuelType,
      'category': category,
      'vehicleType': vehicleType,
      'manufactureCountry': manufactureCountry,
      'brandOriginCountry': brandOriginCountry,
      'phoneNumber': phoneNumber,
    };
  }
}
