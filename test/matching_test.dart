import 'dart:io' show HttpOverrides;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:spurgo/features/auth/controllers/auth_controller.dart';
import 'package:spurgo/features/auth/models/user_model.dart';
import 'package:spurgo/features/offers/controllers/offers_controller.dart';
import 'package:spurgo/features/offers/models/offer_model.dart';
import 'package:spurgo/features/offers/services/offer_api_service.dart';
import 'package:spurgo/features/requests/controllers/requests_controller.dart';
import 'package:spurgo/features/requests/models/accessory_request_model.dart';
import 'package:spurgo/features/requests/services/request_api_service.dart';
import 'package:dio/dio.dart' as dio;
import 'package:spurgo/core/utils/location_helper.dart';

// Fake classes to stub away dependency requirements during test execution
class FakeOfferApiService extends GetxService implements OfferApiService {
  @override
  Future<dio.Response> createOffer(Map<String, dynamic> data) async => dio.Response(requestOptions: dio.RequestOptions(), statusCode: 200);
  @override
  Future<dio.Response> getMyOffers() async => dio.Response(requestOptions: dio.RequestOptions(), statusCode: 200, data: []);
  @override
  Future<dio.Response> getAllOffers() async => dio.Response(requestOptions: dio.RequestOptions(), statusCode: 200, data: []);
  @override
  Future<dio.Response> getOffersByRequest(String id) async => dio.Response(requestOptions: dio.RequestOptions(), statusCode: 200, data: []);
  @override
  Future<dio.Response> deleteOffer(String id) async => dio.Response(requestOptions: dio.RequestOptions(), statusCode: 204);
  @override
  Future<dio.Response> updateQuantity(String id, int quantity) async => dio.Response(requestOptions: dio.RequestOptions(), statusCode: 200);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeRequestApiService extends GetxService implements RequestApiService {
  @override
  Future<dio.Response> createRequest(Map<String, dynamic> data) async => dio.Response(requestOptions: dio.RequestOptions(), statusCode: 200);
  @override
  Future<dio.Response> getMyRequests() async => dio.Response(requestOptions: dio.RequestOptions(), statusCode: 200, data: []);
  @override
  Future<dio.Response> getAllRequests() async => dio.Response(requestOptions: dio.RequestOptions(), statusCode: 200, data: []);
  @override
  Future<dio.Response> deleteRequest(String id) async => dio.Response(requestOptions: dio.RequestOptions(), statusCode: 204);
  @override
  Future<dio.Response> uploadImage(String filePath) async => dio.Response(requestOptions: dio.RequestOptions(), statusCode: 200, data: {'url': '/uploads/test.jpg'});
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuthController extends GetxController implements AuthController {
  @override
  final isLoading = false.obs;
  @override
  final currentUser = Rxn<UserModel>();

  @override
  Future<void> login({required String email, required String password}) async {}
  @override
  Future<void> register(Map<String, dynamic> data) async {}
  Future<void> updateProfile(Map<String, dynamic> data) async {}
  @override
  Future<void> logout() async {}
  Future<bool> checkAuth() async => true;
  @override
  Future<void> checkAuthStatus() async {}
  @override
  Future<bool> refreshProfile() async => true;
  @override
  Future<void> checkSession() async {}
  @override
  Future<void> markPlansAsSeen() async {}
  @override
  Future<bool> verifyOtp(String email, String code) async => true;
  @override
  Future<bool> resendOtp(String email) async => true;
  @override
  Future<void> forgotPassword(String email) async {}
  @override
  Future<bool> verifyResetOtp(String email, String code) async => true;
  @override
  Future<void> resetPassword({required String resetToken, required String newPassword, required String confirmPassword}) async {}
}

void main() {
  setUp(() {
    Get.reset();
    
    // Register stubbed API services so the Controllers don't throw on creation
    Get.put<OfferApiService>(FakeOfferApiService());
    Get.put<RequestApiService>(FakeRequestApiService());
    Get.put<AuthController>(FakeAuthController());
    
    // Put controllers in Get
    Get.put(RequestsController());
    Get.put(OffersController());
  });

  tearDown(() {
    Get.reset();
  });

  group('Fuzzy Matching Engine Tests', () {
    test('Engine displacement mismatch should be detected as a mismatch and apply a penalty', () {
      final offersController = Get.find<OffersController>();

      final request = AccessoryRequest(
        id: 'req-1',
        userId: 'user-1',
        vehicleType: 'Sedan',
        manufactureCountry: 'Germany',
        vehicleYear: '2020',
        vehicleBrand: 'BMW',
        vehicleModel: '3 Series',
        vehicleEngine: '2.0L',
        fuelType: 'Petrol',
        category: 'Suspension',
        description: 'Rear coil springs',
        city: 'Ramallah',
        address: 'Main St',
        createdAt: DateTime.now(),
      );

      final offer = Offer(
        id: 'off-1',
        price: 250.0,
        condition: 'New',
        deliveryTime: '1 day',
        description: 'BMW 3 Series coil springs',
        city: 'Ramallah',
        region: 'West Bank',
        status: 'pending',
        createdAt: DateTime.now(),
        vehicleBrand: 'BMW',
        vehicleModel: '3 Series',
        vehicleYear: '2020',
        vehicleEngine: '3.0L', // Incompatible engine (3.0L vs 2.0L)
        fuelType: 'Petrol',
        category: 'Suspension',
      );

      final score = offersController.calculateOfferMatchScore(request, offer);
      final mismatches = offersController.getMismatchedDetails(request, offer);

      expect(score, greaterThanOrEqualTo(30));
      expect(mismatches.any((m) => m['field'] == 'engine'), isTrue);
    });

    test('Strict brand mismatch should result in 0 score', () {
      final offersController = Get.find<OffersController>();

      final request = AccessoryRequest(
        id: 'req-2',
        userId: 'user-1',
        vehicleType: 'Sedan',
        manufactureCountry: 'Germany',
        vehicleYear: '2020',
        vehicleBrand: 'BMW',
        vehicleModel: '3 Series',
        vehicleEngine: '2.0L',
        fuelType: 'Petrol',
        category: 'Suspension',
        description: 'Rear coil springs',
        city: 'Ramallah',
        address: 'Main St',
        createdAt: DateTime.now(),
      );

      final offer = Offer(
        id: 'off-2',
        price: 250.0,
        condition: 'New',
        deliveryTime: '1 day',
        description: 'Mercedes C-Class springs',
        city: 'Ramallah',
        region: 'West Bank',
        status: 'pending',
        createdAt: DateTime.now(),
        vehicleBrand: 'Mercedes', // Incompatible brand (Mercedes vs BMW)
        vehicleModel: 'C-Class',
        vehicleYear: '2020',
        vehicleEngine: '2.0L',
        fuelType: 'Petrol',
        category: 'Suspension',
      );

      final score = offersController.calculateOfferMatchScore(request, offer);
      expect(score, equals(0));
    });

    test('Smart engine extraction from description should catch matches and warn mismatches', () {
      final offersController = Get.find<OffersController>();

      final request = AccessoryRequest(
        id: 'req-3',
        userId: 'user-1',
        vehicleType: 'Sedan',
        manufactureCountry: 'Germany',
        vehicleYear: '2020',
        vehicleBrand: 'BMW',
        vehicleModel: '3 Series',
        vehicleEngine: '2.0L',
        fuelType: 'Petrol',
        category: 'Suspension',
        description: 'Rear coil springs',
        city: 'Ramallah',
        address: 'Main St',
        createdAt: DateTime.now(),
      );

      final offerCompatible = Offer(
        id: 'off-3',
        price: 250.0,
        condition: 'New',
        deliveryTime: '1 day',
        description: 'BMW 3 Series 2.0L engine coil springs',
        city: 'Ramallah',
        region: 'West Bank',
        status: 'pending',
        createdAt: DateTime.now(),
        vehicleBrand: 'BMW',
        vehicleModel: '3 Series',
        category: 'Suspension',
      );

      final offerIncompatible = Offer(
        id: 'off-4',
        price: 250.0,
        condition: 'New',
        deliveryTime: '1 day',
        description: 'BMW 3 Series 3.0L engine coil springs',
        city: 'Ramallah',
        region: 'West Bank',
        status: 'pending',
        createdAt: DateTime.now(),
        vehicleBrand: 'BMW',
        vehicleModel: '3 Series',
        category: 'Suspension',
      );

      final scoreComp = offersController.calculateOfferMatchScore(request, offerCompatible);
      final mismatchesComp = offersController.getMismatchedDetails(request, offerCompatible);

      final scoreIncomp = offersController.calculateOfferMatchScore(request, offerIncompatible);
      final mismatchesIncomp = offersController.getMismatchedDetails(request, offerIncompatible);

      expect(scoreComp, greaterThan(50));
      expect(mismatchesComp.any((m) => m['field'] == 'engine'), isFalse);

      expect(scoreIncomp, greaterThanOrEqualTo(30));
      expect(mismatchesIncomp.any((m) => m['field'] == 'engine'), isTrue);
    });

    test('Fuzzy brand/model token overlap should match spelling variations', () {
      final offersController = Get.find<OffersController>();

      final request = AccessoryRequest(
        id: 'req-5',
        userId: 'user-1',
        vehicleType: 'Sedan',
        manufactureCountry: 'Germany',
        vehicleYear: '2020',
        vehicleBrand: 'Mercedes-Benz',
        vehicleModel: 'C-Class',
        vehicleEngine: '2.0L',
        fuelType: 'Petrol',
        category: 'Suspension',
        description: 'Rear coil springs',
        city: 'Ramallah',
        address: 'Main St',
        createdAt: DateTime.now(),
      );

      final offer = Offer(
        id: 'off-5',
        price: 250.0,
        condition: 'New',
        deliveryTime: '1 day',
        description: 'Mercedes Benz C Class coil springs',
        city: 'Ramallah',
        region: 'West Bank',
        status: 'pending',
        createdAt: DateTime.now(),
        vehicleBrand: 'Mercedes Benz',
        vehicleModel: 'C Class',
        vehicleYear: '2020',
        vehicleEngine: '2.0L',
        fuelType: 'Petrol',
        category: 'Suspension',
      );

      final score = offersController.calculateOfferMatchScore(request, offer);
      expect(score, greaterThan(80));
    });

    test('Manufacture country mismatch should be detected as mismatch warning', () {
      final offersController = Get.find<OffersController>();

      final request = AccessoryRequest(
        id: 'req-6',
        userId: 'user-1',
        vehicleType: 'Sedan',
        manufactureCountry: 'Germany',
        vehicleYear: '2020',
        vehicleBrand: 'BMW',
        vehicleModel: '3 Series',
        vehicleEngine: '2.0L',
        fuelType: 'Petrol',
        category: 'Suspension',
        description: 'Rear coil springs',
        city: 'Ramallah',
        address: 'Main St',
        createdAt: DateTime.now(),
      );

      final offer = Offer(
        id: 'off-6',
        price: 250.0,
        condition: 'New',
        deliveryTime: '1 day',
        description: 'BMW 3 Series Japan Spec coil springs',
        city: 'Ramallah',
        region: 'West Bank',
        status: 'pending',
        createdAt: DateTime.now(),
        vehicleBrand: 'BMW',
        vehicleModel: '3 Series',
        vehicleYear: '2020',
        vehicleEngine: '2.0L',
        fuelType: 'Petrol',
        category: 'Suspension',
      );

      final score = offersController.calculateOfferMatchScore(request, offer);
      final mismatches = offersController.getMismatchedDetails(request, offer);

      expect(score, greaterThanOrEqualTo(30));
      expect(mismatches.any((m) => m['field'] == 'manufacture_country'), isTrue);
    });

    test('Spelling typos like cleo vs clio should match successfully using spelling similarity', () {
      final offersController = Get.find<OffersController>();

      final request = AccessoryRequest(
        id: 'req-cleo',
        userId: 'user-1',
        vehicleType: 'Car',
        manufactureCountry: 'France',
        vehicleYear: '2005',
        vehicleBrand: 'cleo',
        vehicleModel: 'cleo classique',
        vehicleEngine: '1.2',
        fuelType: 'Petrol',
        category: 'Accessories',
        description: 'all parts',
        city: 'sousse',
        address: 'sousse',
        createdAt: DateTime.now(),
      );

      final offer = Offer(
        id: 'off-clio',
        price: 100.0,
        condition: 'New',
        deliveryTime: '1-2 days',
        description: 'all parts',
        city: 'sousse',
        region: 'sousse',
        status: 'pending',
        createdAt: DateTime.now(),
        vehicleBrand: 'clio',
        vehicleModel: 'clio classique',
        vehicleYear: '2005',
        vehicleEngine: '1.2',
        fuelType: 'Petrol',
        category: 'Accessories',
      );

      final score = offersController.calculateOfferMatchScore(request, offer);
      expect(score, greaterThanOrEqualTo(50));
    });
  });

  group('Location Helper Tests', () {
    test('reverseGeocode should resolve coordinates via fallback HTTP APIs', () async {
      HttpOverrides.global = null; // a real HTTP call, which the test framework blocks by default
      // Tripoli, Libya coordinates
      final details = await LocationHelper.reverseGeocode(32.8872, 13.1913);
      expect(details['city'], isNotEmpty);
      expect(details['region'], isNotEmpty);
      expect(details['address'], isNotEmpty);
      print('TEST_LOG: Resolved details: $details');
    });
  });

  group('RequestsController matchedRequests tests', () {
    test('German specialization supplier should match BMW request manufactured in Germany', () {
      final authController = Get.find<AuthController>() as FakeAuthController;
      final requestsController = Get.find<RequestsController>();

      // Mock user
      authController.currentUser.value = UserModel(
        id: 'supp-1',
        email: 'supplier@test.com',
        fullName: 'Test Supplier',
        role: 'supplier',
        specializations: 'German',
       
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Mock available requests
      final bmwRequest = AccessoryRequest(
        id: 'req-bmw',
        userId: 'cust-1',
        vehicleType: 'Car',
        manufactureCountry: 'Germany (European)',
        vehicleYear: '2015',
        vehicleBrand: 'BMW',
        vehicleModel: '3 Series',
        vehicleEngine: '2.0L',
        fuelType: 'Petrol',
        category: 'Body Parts',
        description: 'door',
        city: 'Munich',
        address: 'Test Address',
        createdAt: DateTime.now(),
      );

      requestsController.availableRequests.assignAll([bmwRequest]);

      final matched = requestsController.matchedRequests;
      print('TEST_LOG: Matched requests count: ${matched.length}');
      if (matched.isNotEmpty) {
        print('TEST_LOG: First matched request brand: ${matched.first.vehicleBrand}');
      }

      expect(matched.length, equals(1));
      expect(matched.first.id, equals('req-bmw'));
    });

    test('German specialization supplier should match BMW request even if manufactureCountry is China or unspecified', () {
      final authController = Get.find<AuthController>() as FakeAuthController;
      final requestsController = Get.find<RequestsController>();

      // Mock user
      authController.currentUser.value = UserModel(
        id: 'supp-1',
        email: 'supplier@test.com',
        fullName: 'Test Supplier',
        role: 'supplier',
        specializations: 'German',
       
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Mock available requests
      final bmwRequestChina = AccessoryRequest(
        id: 'req-bmw-china',
        userId: 'cust-1',
        vehicleType: 'Car',
        manufactureCountry: 'China (Chinese)', // Custom manufacture location
        vehicleYear: '2015',
        vehicleBrand: 'BMW',
        vehicleModel: '3 Series',
        vehicleEngine: '2.0L',
        fuelType: 'Petrol',
        category: 'Body Parts',
        description: 'door',
        city: 'Munich',
        address: 'Test Address',
        createdAt: DateTime.now(),
      );

      requestsController.availableRequests.assignAll([bmwRequestChina]);

      final matched = requestsController.matchedRequests;
      print('TEST_LOG: Matched requests count for BMW made in China: ${matched.length}');

      expect(matched.length, equals(1));
      expect(matched.first.id, equals('req-bmw-china'));
    });

    test('Supplier demands should never include matched or completed requests', () {
      final authController = Get.find<AuthController>() as FakeAuthController;
      final requestsController = Get.find<RequestsController>();

      // Mock user
      authController.currentUser.value = UserModel(
        id: 'supp-1',
        email: 'supplier@test.com',
        fullName: 'Test Supplier',
        role: 'supplier',
        specializations: 'German',
       
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Mock available requests
      final pendingRequest = AccessoryRequest(
        id: 'req-pending',
        userId: 'cust-1',
        vehicleType: 'Car',
        manufactureCountry: 'Germany (European)',
        vehicleYear: '2015',
        vehicleBrand: 'BMW',
        vehicleModel: '3 Series',
        vehicleEngine: '2.0L',
        fuelType: 'Petrol',
        category: 'Body Parts',
        description: 'door',
        city: 'Munich',
        address: 'Test Address',
        createdAt: DateTime.now(),
        status: 'pending',
      );

      final matchedRequest = AccessoryRequest(
        id: 'req-matched',
        userId: 'cust-1',
        vehicleType: 'Car',
        manufactureCountry: 'Germany (European)',
        vehicleYear: '2015',
        vehicleBrand: 'BMW',
        vehicleModel: '3 Series',
        vehicleEngine: '2.0L',
        fuelType: 'Petrol',
        category: 'Body Parts',
        description: 'door',
        city: 'Munich',
        address: 'Test Address',
        createdAt: DateTime.now(),
        status: 'matched',
      );

      final completedRequest = AccessoryRequest(
        id: 'req-completed',
        userId: 'cust-1',
        vehicleType: 'Car',
        manufactureCountry: 'Germany (European)',
        vehicleYear: '2015',
        vehicleBrand: 'BMW',
        vehicleModel: '3 Series',
        vehicleEngine: '2.0L',
        fuelType: 'Petrol',
        category: 'Body Parts',
        description: 'door',
        city: 'Munich',
        address: 'Test Address',
        createdAt: DateTime.now(),
        status: 'completed',
      );

      requestsController.availableRequests.assignAll([
        pendingRequest,
        matchedRequest,
        completedRequest,
      ]);

      final matched = requestsController.matchedRequests;
      print('TEST_LOG: Matched requests status test count: ${matched.length}');

      expect(matched.length, equals(1));
      expect(matched.first.id, equals('req-pending'));
    });
  });
}
