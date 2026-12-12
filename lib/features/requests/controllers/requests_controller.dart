import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/request_api_service.dart';
import '../models/accessory_request_model.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../../core/utils/car_data.dart';
import '../../../core/services/in_app_popup_service.dart';

class RequestsController extends GetxController {
  final RequestApiService _apiService = Get.find<RequestApiService>();

  final RxList<AccessoryRequest> myRequests = <AccessoryRequest>[].obs;
  final RxList<AccessoryRequest> availableRequests = <AccessoryRequest>[].obs;
  final RxBool isLoading = false.obs;

  // Active tab in supplier Requests screen: 0 = Relevant Requests, 1 = My Requests
  final RxInt selectedTab = 0.obs;

  // Active filter in customer RequestHistoryScreen: 'all' | 'pending' | 'offers'
  final RxString historyFilter = 'all'.obs;

  DateTime? _lastFetched;

  @override
  void onInit() {
    super.onInit();
    
    // Debounce supplier search text input to optimize performance with large list filtering
    debounce(supplierSearchQuery, (String val) {
      debouncedSearchQuery.value = val;
    }, time: const Duration(milliseconds: 300));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchMyRequests();
      fetchAllRequests();
      // Reactive hook: fetch supplier's store offers to enable smart matchedRequests filters
      try {
        Get.find<OffersController>().fetchMyOffers();
      } catch (_) {}
    });
  }

  @override
  void onReady() {
    super.onReady();
    if (Get.isRegistered<InAppPopupService>()) {
      InAppPopupService.to.checkAndShowPopup(page: 'requests');
    }
  }

  Future<void> fetchMyRequests() async {
    if (Get.find<AuthController>().currentUser.value == null) {
      return;
    }
    try {
      isLoading.value = true;
      final response = await _apiService.getMyRequests();
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        myRequests.assignAll(
          data.map((json) => AccessoryRequest.fromJson(json)).toList(),
        );
        myRequests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
    } catch (e) {
      print('Error fetching my requests: $e');
    } finally {
      _lastFetched = DateTime.now();
      isLoading.value = false;
    }
  }

  Future<void> fetchAllRequests() async {
    if (Get.find<AuthController>().currentUser.value == null) {
      return;
    }
    try {
      isLoading.value = true;
      final isSupplier = Get.find<AuthController>().currentUser.value?.role == 'supplier';
      final response = isSupplier ? await _apiService.getTargetedRequests() : await _apiService.getAllRequests();
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        availableRequests.assignAll(
          data.map((json) => AccessoryRequest.fromJson(json)).toList(),
        );
        availableRequests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
    } catch (e) {
      print('Error fetching all requests: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void clear() {
    myRequests.clear();
    availableRequests.clear();
    _lastFetched = null;
  }

  List<AccessoryRequest> get recentRequests => 
      myRequests.take(5).toList();

  int get todaysRequestsCount {
    final now = DateTime.now();
    return availableRequests.where((r) {
      final dt = r.createdAt.toLocal();
      return dt.year == now.year && dt.month == now.month && dt.day == now.day;
    }).length;
  }

  int get totalAvailableCount => availableRequests.length;


  /// Deduce country of origin from vehicle brand name
  String? _deduceBrandCountry(String vehicleBrand) {
    final brandLower = vehicleBrand.toLowerCase().trim();
    if (brandLower.isEmpty) return null;

    // 1. Check direct matches in countryBrands
    for (final entry in countryBrands.entries) {
      final country = entry.key;
      final brands = entry.value;
      for (final brand in brands) {
        if (brand.toLowerCase().trim() == brandLower) {
          return country;
        }
      }
    }

    // 2. Check brandArabicAliases
    for (final entry in brandArabicAliases.entries) {
      final canonicalBrand = entry.key;
      final aliases = entry.value;
      if (aliases.any((alias) => alias.toLowerCase().trim() == brandLower)) {
        // Find which country this canonicalBrand belongs to
        for (final countryEntry in countryBrands.entries) {
          if (countryEntry.value.any((b) => b.toLowerCase().trim() == canonicalBrand.toLowerCase().trim())) {
            return countryEntry.key;
          }
        }
      }
    }

    // 3. Fallback: fuzzy/contains match in brandArabicAliases
    for (final entry in brandArabicAliases.entries) {
      final canonicalBrand = entry.key;
      final aliases = entry.value;
      if (aliases.any((alias) => brandLower.contains(alias.toLowerCase().trim()) || alias.toLowerCase().trim().contains(brandLower))) {
        for (final countryEntry in countryBrands.entries) {
          if (countryEntry.value.any((b) => b.toLowerCase().trim() == canonicalBrand.toLowerCase().trim())) {
            return countryEntry.key;
          }
        }
      }
    }

    return null;
  }

  /// Check if a request's manufactureCountry matches a specialization.

  // The server now decides which stores receive a request (GET /requests/targeted).
  // Show the open ones this store hasn't declined.
  List<AccessoryRequest> get matchedRequests => availableRequests
      .where((r) => r.status == 'pending' && r.targetStatus != 'declined' && r.targetStatus != 'unavailable')
      .toList();

  List<AccessoryRequest> get recommendedRequests => 
      matchedRequests.take(5).toList();

  Future<bool> deleteRequest(String id) async {
    try {
      isLoading.value = true;
      final response = await _apiService.deleteRequest(id);
      if (response.statusCode == 200 || response.statusCode == 204) {
        myRequests.removeWhere((req) => req.id == id);
        availableRequests.removeWhere((req) => req.id == id);
        Get.snackbar(
          'Success',
          'Request permanently deleted',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF4CAF50),
          colorText: Colors.white,
        );
        return true;
      }
    } catch (e) {
      print('Error deleting request: $e');
      Get.snackbar(
        'Error',
        'Failed to delete request. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
    return false;
  }

  // Search and Filter variables for Suppliers
  final supplierSearchController = TextEditingController();
  final RxString supplierSearchQuery = ''.obs;
  final RxString debouncedSearchQuery = ''.obs;

  // Main Filter states
  final RxString demandsQuickFilter = 'all'.obs; // 'all', 'pending', 'offered', 'near_me'
  final RxList<String> filterBrandOrigins = <String>[].obs;
  final RxList<String> filterBrands = <String>[].obs;
  final RxList<String> filterManufactureCountries = <String>[].obs;
  final RxString filterCity = ''.obs;
  final RxBool filterNearMe = false.obs;
  final RxString filterSortOrder = 'newest'.obs; // 'newest' or 'oldest'

  // Temporary filter states for the UI sheet
  final tempBrandOrigins = <String>[].obs;
  final tempBrands = <String>[].obs;
  final tempManufactureCountries = <String>[].obs;
  final tempCity = ''.obs;
  final tempNearMe = false.obs;
  final tempSortOrder = 'newest'.obs;

  int get activeFiltersCount {
    int count = 0;
    if (filterBrandOrigins.isNotEmpty) count++;
    if (filterBrands.isNotEmpty) count++;
    if (filterManufactureCountries.isNotEmpty) count++;
    if (filterCity.value.isNotEmpty) count++;
    if (filterNearMe.value) count++;
    if (filterSortOrder.value != 'newest') count++;
    return count;
  }

  void clearFilters() {
    demandsQuickFilter.value = 'all';
    filterBrandOrigins.clear();
    filterBrands.clear();
    filterManufactureCountries.clear();
    filterCity.value = '';
    filterNearMe.value = false;
    filterSortOrder.value = 'newest';

    // Also clear temp
    tempBrandOrigins.clear();
    tempBrands.clear();
    tempManufactureCountries.clear();
    tempCity.value = '';
    tempNearMe.value = false;
    tempSortOrder.value = 'newest';
  }

  void resetTempFilters() {
    tempBrandOrigins.assignAll(filterBrandOrigins);
    tempBrands.assignAll(filterBrands);
    tempManufactureCountries.assignAll(filterManufactureCountries);
    tempCity.value = filterCity.value;
    tempNearMe.value = filterNearMe.value;
    tempSortOrder.value = filterSortOrder.value;
  }

  void applyFilters() {
    filterBrandOrigins.assignAll(tempBrandOrigins);
    filterBrands.assignAll(tempBrands);
    filterManufactureCountries.assignAll(tempManufactureCountries);
    filterCity.value = tempCity.value;
    filterNearMe.value = tempNearMe.value;
    filterSortOrder.value = tempSortOrder.value;
  }

  static const List<String> staticBrandOrigins = [
    'Germany (European)',
    'Japan (Asian)',
    'USA (American)',
    'South Korea (Asian)',
    'Italy (European)',
    'France (European)',
    'UK (British)',
    'China (Chinese)',
  ];

  static const List<String> staticManufactureCountries = [
    'Germany',
    'Japan',
    'USA',
    'South Korea',
    'Italy',
    'France',
    'UK',
    'China',
    'Taiwan',
    'Thailand',
    'Mexico',
    'Canada',
    'Turkey',
    'Spain',
  ];

  static const List<String> staticCities = [
    'Tripoli',
    'Benghazi',
    'Misrata',
    'Dubai',
    'Abu Dhabi',
    'Sharjah',
    'Riyadh',
    'Jeddah',
  ];

  List<String> get availableBrandOrigins => staticBrandOrigins;

  List<String> get availableBrandNames => brandModels.keys.toList()..sort();

  List<String> get availableManufactureCountries => staticManufactureCountries;

  List<String> get availableCities => staticCities;

  List<AccessoryRequest> get filteredRequests {
    final query = debouncedSearchQuery.value.toLowerCase().trim();
    
    // Only display pending requests
    var list = availableRequests.where((req) => req.status == 'pending').toList();

    // 1. Text Search Query
    if (query.isNotEmpty) {
      list = list.where((req) {
        final category = req.category.toLowerCase();
        final categoryTr = req.category.tr.toLowerCase();
        final brand = req.vehicleBrand.toLowerCase();
        final model = req.vehicleModel.toLowerCase();
        final desc = req.description.toLowerCase();
        final city = req.city.toLowerCase();
        final address = req.address.toLowerCase();

        return category.contains(query) ||
            categoryTr.contains(query) ||
            brand.contains(query) ||
            model.contains(query) ||
            desc.contains(query) ||
            city.contains(query) ||
            address.contains(query);
      }).toList();
    }

    // 2. Filter by Brand Origin (using our _deduceBrandCountry helper!)
    if (filterBrandOrigins.isNotEmpty) {
      list = list.where((req) {
        final deducedOrigin = _deduceBrandCountry(req.vehicleBrand);
        return filterBrandOrigins.any((origin) =>
            (deducedOrigin != null && deducedOrigin.toLowerCase().contains(origin.toLowerCase())) ||
            req.manufactureCountry.toLowerCase().contains(origin.toLowerCase()));
      }).toList();
    }

    // 3. Filter by Brand Name
    if (filterBrands.isNotEmpty) {
      list = list.where((req) {
        final reqBrand = req.vehicleBrand.toLowerCase().trim();
        return filterBrands.any((brand) {
          final bLower = brand.toLowerCase().trim();
          if (reqBrand == bLower || reqBrand.contains(bLower) || bLower.contains(reqBrand)) {
            return true;
          }
          final aliases = brandArabicAliases[brand];
          if (aliases != null && aliases.any((alias) => reqBrand.contains(alias.toLowerCase().trim()))) {
            return true;
          }
          return false;
        });
      }).toList();
    }

    // 4. Filter by Manufacture Country
    if (filterManufactureCountries.isNotEmpty) {
      list = list.where((req) {
        final reqCountry = req.manufactureCountry.toLowerCase().trim();
        return filterManufactureCountries.any((country) =>
            reqCountry.contains(country.toLowerCase().trim()));
      }).toList();
    }

    // 5. Filter by City
    if (filterCity.value.isNotEmpty) {
      list = list.where((req) => req.city.toLowerCase().trim() == filterCity.value.toLowerCase().trim()).toList();
    }

    // 6. Filter by Near Me (Supplier's City)
    if (filterNearMe.value) {
      final supplierCity = Get.find<AuthController>().currentUser.value?.city?.toLowerCase().trim() ?? '';
      if (supplierCity.isNotEmpty) {
        list = list.where((req) {
          final reqCity = req.city.toLowerCase().trim();
          return reqCity.contains(supplierCity) || supplierCity.contains(reqCity);
        }).toList();
      }
    }

    // 7. Sort Order
    if (filterSortOrder.value == 'newest') {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else if (filterSortOrder.value == 'oldest') {
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }

    return list;
  }

  /// Demands list for SupplierDemandsScreen applying both sheet filters and quick status pills.
  List<AccessoryRequest> get filteredDemands {
    var list = filteredRequests
        .where((r) =>
            r.targetStatus != 'declined' && r.targetStatus != 'unavailable')
        .toList();

    final quick = demandsQuickFilter.value;
    if (quick == 'pending') {
      list = list
          .where((r) => r.targetStatus == null || r.targetStatus == 'pending')
          .toList();
    } else if (quick == 'offered') {
      list = list.where((r) => r.targetStatus == 'offered').toList();
    } else if (quick == 'near_me') {
      final supplierCity =
          Get.find<AuthController>().currentUser.value?.city?.toLowerCase().trim() ??
              '';
      if (supplierCity.isNotEmpty) {
        list = list.where((r) {
          final reqCity = r.city.toLowerCase().trim();
          return reqCity.isNotEmpty &&
              (reqCity.contains(supplierCity) || supplierCity.contains(reqCity));
        }).toList();
      }
    }

    return list;
  }

  @override
  void onClose() {
    supplierSearchController.dispose();
    super.onClose();
  }

  /// Store answer without an offer: 'decline' | 'unavailable' (client doc §7).
  Future<bool> respondToRequest(String requestId, String action) async {
    try {
      await _apiService.respondToRequest(requestId, action);
      await fetchAllRequests();
      return true;
    } catch (e) {
      print('Error responding to request: $e');
      return false;
    }
  }
}
