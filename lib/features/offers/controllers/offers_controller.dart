import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/offer_api_service.dart';
import '../models/offer_model.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../requests/models/accessory_request_model.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/services/in_app_popup_service.dart';

class OffersController extends GetxController {
  final OfferApiService _apiService = Get.find<OfferApiService>();

  final RxList<Offer> allOffers = <Offer>[].obs;
  final RxList<Offer> customerOffers = <Offer>[].obs;
  // Offers stores sent on the customer's own requests (customerOffers also holds catalogue listings that match them).
  final RxSet<String> directOfferIds = <String>{}.obs;
  List<Offer> get offersOnMyRequests => customerOffers.where((o) => directOfferIds.contains(o.id)).toList();
  final RxList<Offer> _allSystemOffersCache = <Offer>[].obs;
  final RxBool isLoading = false.obs;

  // Search variables for Customers
  final customerSearchController = TextEditingController();
  final RxString customerSearchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchMyOffers();
      fetchOffersForCustomerRequests();
    });
  }

  @override
  void onReady() {
    super.onReady();
    if (Get.isRegistered<InAppPopupService>()) {
      InAppPopupService.to.checkAndShowPopup(page: 'offers');
    }
  }

  Future<void> fetchMyOffers() async {
    if (Get.find<AuthController>().currentUser.value == null) {
      return;
    }
    try {
      isLoading.value = true;
      final response = await _apiService.getMyOffers();
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        allOffers.assignAll(
          data.map((json) => Offer.fromJson(json)).toList(),
        );
        // Sort by date descending
        allOffers.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
    } catch (e) {
      print('Error fetching my offers: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void clear() {
    allOffers.clear();
    customerOffers.clear();
    directOfferIds.clear();
    _allSystemOffersCache.clear();
  }

  int get activeOffersCount {
    return allOffers.where((o) {
      final s = o.status.toLowerCase();
      return s == 'pending' && o.completedAt == null;
    }).length;
  }

  int get completedOffersCount {
    return allOffers.where((o) {
      final s = o.status.toLowerCase();
      return s == 'accepted' || s == 'completed' || o.completedAt != null;
    }).length;
  }

  int get completedThisMonthCount {
    final now = DateTime.now();
    return allOffers.where((o) {
      final s = o.status.toLowerCase();
      final isCompleted = s == 'accepted' || s == 'completed' || o.completedAt != null;
      if (!isCompleted) return false;
      final dt = (o.completedAt ?? o.createdAt).toLocal();
      return dt.year == now.year && dt.month == now.month;
    }).length;
  }

  // Helper to normalize and check engine compatibility
  // Returns a compatibility level: 'exact', 'close', 'incompatible'
  String _engineCompatibilityLevel(String reqEngine, String offEngine) {
    reqEngine = reqEngine.toLowerCase().trim();
    offEngine = offEngine.toLowerCase().trim();
    
    if (reqEngine.isEmpty || offEngine.isEmpty) {
      return 'exact'; // Assume compatible if one is missing (soft match)
    }
    
    if (reqEngine == offEngine) return 'exact';

    // 1. Electric/EV check — hard incompatible
    final isReqEV = reqEngine.contains('electric') || reqEngine.contains(' ev') || reqEngine == 'ev';
    final isOffEV = offEngine.contains('electric') || offEngine.contains(' ev') || offEngine == 'ev';
    if (isReqEV != isOffEV) return 'incompatible';

    // 2. Hybrid check — hard incompatible
    final isReqHybrid = reqEngine.contains('hybrid') || reqEngine.contains('phev');
    final isOffHybrid = offEngine.contains('hybrid') || offEngine.contains('phev');
    if (isReqHybrid != isOffHybrid) return 'incompatible';

    // 3. Diesel check — hard incompatible
    final isReqDiesel = reqEngine.contains('diesel');
    final isOffDiesel = offEngine.contains('diesel');
    if (isReqDiesel != isOffDiesel) return 'incompatible';

    // 4. Numeric displacement check (e.g. 1.0 vs 1.2 = close, 1.0 vs 3.0 = incompatible)
    final displacementRegex = RegExp(r'\b(\d+\.\d+)(?:l|liters?|cc)?\b');
    final reqMatch = displacementRegex.firstMatch(reqEngine);
    final offMatch = displacementRegex.firstMatch(offEngine);
    if (reqMatch != null && offMatch != null) {
      final reqDisp = double.tryParse(reqMatch.group(1)!) ?? 0;
      final offDisp = double.tryParse(offMatch.group(1)!) ?? 0;
      final diff = (reqDisp - offDisp).abs();
      if (diff >= 1.0) return 'incompatible'; // Very different engines
      if (diff > 0.01) return 'close'; // Similar but not exact (e.g. 1.0 vs 1.2)
    }

    // 5. Cylinder counts (V6, V8, L4, I4)
    final reqV6 = reqEngine.contains('v6') || reqEngine.contains('v-6') || reqEngine.contains('6 cylinder') || reqEngine.contains('6cyl');
    final offV6 = offEngine.contains('v6') || offEngine.contains('v-6') || offEngine.contains('6 cylinder') || offEngine.contains('6cyl');
    if (reqV6 != offV6) return 'incompatible';

    final reqV8 = reqEngine.contains('v8') || reqEngine.contains('v-8') || reqEngine.contains('8 cylinder') || reqEngine.contains('8cyl');
    final offV8 = offEngine.contains('v8') || offEngine.contains('v-8') || offEngine.contains('8 cylinder') || offEngine.contains('8cyl');
    if (reqV8 != offV8) return 'incompatible';

    final reqL4 = reqEngine.contains('l4') || reqEngine.contains('i4') || reqEngine.contains('4 cylinder') || reqEngine.contains('4cyl');
    final offL4 = offEngine.contains('l4') || offEngine.contains('i4') || offEngine.contains('4 cylinder') || offEngine.contains('4cyl');
    if (reqL4 != offL4) return 'incompatible';

    return 'exact';
  }

  // Backward-compatible wrapper
  bool _areEnginesCompatible(String reqEngine, String offEngine) {
    return _engineCompatibilityLevel(reqEngine, offEngine) != 'incompatible';
  }

  // Fallback helper to extract engine tokens from free text
  String _extractEngineFromText(String text) {
    text = text.toLowerCase();
    final displacementRegex = RegExp(r'\b(\d\.\d)\s*(?:l|liters?|cc)?\b');
    final dispMatch = displacementRegex.firstMatch(text);
    
    final cylindersRegex = RegExp(r'\b(v6|v8|l4|i4|v-6|v-8)\b');
    final cylMatch = cylindersRegex.firstMatch(text);
    
    final evMatch = text.contains('electric') || text.contains(' ev ') || text.contains(' ev,') || text.contains(' ev.');
    final hybridMatch = text.contains('hybrid');
    final dieselMatch = text.contains('diesel');
    
    final List<String> parts = [];
    if (dispMatch != null) parts.add(dispMatch.group(0)!);
    if (cylMatch != null) parts.add(cylMatch.group(1)!);
    if (evMatch) parts.add('electric');
    if (hybridMatch) parts.add('hybrid');
    if (dieselMatch) parts.add('diesel');
    
    return parts.join(' ');
  }

  // Token-based similarity (Jaccard similarity)
  double _tokenSimilarity(String str1, String str2) {
    str1 = str1.toLowerCase().replaceAll(RegExp(r'[-_]'), ' ').trim();
    str2 = str2.toLowerCase().replaceAll(RegExp(r'[-_]'), ' ').trim();
    
    if (str1.isEmpty || str2.isEmpty) return 0.0;
    if (str1 == str2) return 1.0;
    
    final tokens1 = str1.split(RegExp(r'\W+')).where((t) => t.isNotEmpty).toSet();
    final tokens2 = str2.split(RegExp(r'\W+')).where((t) => t.isNotEmpty).toSet();
    
    if (tokens1.isEmpty || tokens2.isEmpty) return 0.0;
    
    final intersection = tokens1.intersection(tokens2).length;
    final union = tokens1.union(tokens2).length;
    
    return intersection / union;
  }

  // Spelling similarity based on Levenshtein distance
  double _spellingSimilarity(String s1, String s2) {
    s1 = s1.toLowerCase().replaceAll(RegExp(r'\W+'), '').trim();
    s2 = s2.toLowerCase().replaceAll(RegExp(r'\W+'), '').trim();
    if (s1.isEmpty || s2.isEmpty) return 0.0;
    if (s1 == s2) return 1.0;
    
    final len1 = s1.length;
    final len2 = s2.length;
    List<int> prev = List<int>.generate(len2 + 1, (i) => i);
    List<int> curr = List<int>.filled(len2 + 1, 0);
    
    for (int i = 0; i < len1; i++) {
      curr[0] = i + 1;
      for (int j = 0; j < len2; j++) {
        final cost = s1[i] == s2[j] ? 0 : 1;
        curr[j + 1] = _min3(
          curr[j] + 1,        // insertion
          prev[j + 1] + 1,    // deletion
          prev[j] + cost,     // substitution
        );
      }
      prev = List<int>.from(curr);
    }
    
    final dist = prev[len2];
    final maxLen = len1 > len2 ? len1 : len2;
    return 1.0 - (dist / maxLen);
  }

  int _min3(int a, int b, int c) {
    int m = a;
    if (b < m) m = b;
    if (c < m) m = c;
    return m;
  }

  // Check if either string is a clean substring of the other (alphanumeric only)
  bool _isSubMatch(String str1, String str2) {
    str1 = str1.toLowerCase().replaceAll(RegExp(r'\W+'), '').trim();
    str2 = str2.toLowerCase().replaceAll(RegExp(r'\W+'), '').trim();
    if (str1.isEmpty || str2.isEmpty) return false;
    return str1.contains(str2) || str2.contains(str1);
  }

  // Extract cleaned keywords (removing common stop words)
  Set<String> _extractKeywords(String text) {
    final stopWords = {
      'for', 'the', 'and', 'with', 'to', 'in', 'of', 'a', 'an', 'is', 'are', 'car', 'auto', 
      'vehicle', 'part', 'parts', 'accessory', 'accessories', 'new', 'original', 'oem', 'good',
      'high', 'quality', 'genuine', 'replacement', 'fit', 'fits', 'compatible'
    };
    
    text = text.toLowerCase().replaceAll(RegExp(r'[-_.,;:!?()/]'), ' ');
    final tokens = text.split(RegExp(r'\s+')).where((t) => t.trim().length > 2).map((t) => t.trim()).toSet();
    
    return tokens.difference(stopWords);
  }

  String _extractCountryFromText(String text) {
    text = text.toLowerCase();
    if (text.contains('germany') || text.contains('german') || text.contains('ألماني') || text.contains('الماني')) return 'germany';
    if (text.contains('japan') || text.contains('japanese') || text.contains('ياباني')) return 'japan';
    if (text.contains('usa') || text.contains('american') || text.contains('أمريكي') || text.contains('امريكي') || text.contains('united states')) return 'usa';
    if (text.contains('korea') || text.contains('korean') || text.contains('كوري')) return 'korea';
    if (text.contains('china') || text.contains('chinese') || text.contains('صيني')) return 'china';
    return '';
  }

  List<Map<String, String>> getMismatchedDetails(AccessoryRequest req, Offer offer) {
    final List<Map<String, String>> mismatches = [];

    // Normalize request fields
    final reqBrand = req.vehicleBrand.toLowerCase().trim();
    final reqModel = req.vehicleModel.toLowerCase().trim();
    final reqYear = req.vehicleYear.toLowerCase().trim();
    final reqEngine = req.vehicleEngine.toLowerCase().trim();
    final reqFuel = req.fuelType.toLowerCase().trim();
    final reqCountry = req.manufactureCountry.toLowerCase().trim();

    // Normalize offer fields with fallbacks
    final desc = offer.description.toLowerCase();
    final notes = (offer.notes ?? '').toLowerCase();

    var offBrand = (offer.vehicleBrand ?? offer.request?.vehicleBrand ?? '').toLowerCase().trim();
    if (offBrand.isEmpty && reqBrand.isNotEmpty && (desc.contains(reqBrand) || notes.contains(reqBrand))) {
      offBrand = reqBrand;
    }

    var offModel = (offer.vehicleModel ?? offer.request?.vehicleModel ?? '').toLowerCase().trim();
    if (offModel.isEmpty && reqModel.isNotEmpty && (desc.contains(reqModel) || notes.contains(reqModel))) {
      offModel = reqModel;
    }

    var offYear = (offer.vehicleYear ?? offer.request?.vehicleYear ?? '').toLowerCase().trim();
    if (offYear.isEmpty) {
      final yearRegex = RegExp(r'\b(20\d{2}|19\d{2})\b');
      final match = yearRegex.firstMatch('$desc $notes');
      if (match != null) offYear = match.group(1)!;
    }

    var offEngine = (offer.vehicleEngine ?? offer.request?.vehicleEngine ?? '').toLowerCase().trim();
    if (offEngine.isEmpty) {
      offEngine = _extractEngineFromText('$desc $notes');
    }

    var offFuel = (offer.fuelType ?? offer.request?.fuelType ?? '').toLowerCase().trim();
    if (offFuel.isEmpty) {
      if (desc.contains('diesel') || notes.contains('diesel')) offFuel = 'diesel';
      else if (desc.contains('petrol') || notes.contains('petrol') || desc.contains('gasoline') || notes.contains('gasoline')) offFuel = 'petrol';
      else if (desc.contains('electric') || notes.contains('electric') || desc.contains(' ev') || notes.contains(' ev')) offFuel = 'electric';
      else if (desc.contains('hybrid') || notes.contains('hybrid')) offFuel = 'hybrid';
    }

    final reqCountryNorm = _extractCountryFromText(req.manufactureCountry).isNotEmpty
        ? _extractCountryFromText(req.manufactureCountry)
        : reqCountry;

    var offCountry = _extractCountryFromText(offer.manufactureCountry ?? '');
    if (offCountry.isEmpty) {
      offCountry = _extractCountryFromText('$desc $notes');
    }
    if (offCountry.isEmpty && offer.request != null) {
      offCountry = _extractCountryFromText(offer.request!.manufactureCountry);
    }

    // 1. Brand check
    if (reqBrand.isNotEmpty && offBrand.isNotEmpty && !_isSubMatch(reqBrand, offBrand) && _tokenSimilarity(reqBrand, offBrand) < 0.2) {
      mismatches.add({
        'field': 'brand',
        'requestValue': req.vehicleBrand,
        'offerValue': offer.vehicleBrand ?? 'Other',
      });
    }

    // 2. Model check
    if (reqModel.isNotEmpty && offModel.isNotEmpty && !_isSubMatch(reqModel, offModel) && _tokenSimilarity(reqModel, offModel) < 0.2) {
      mismatches.add({
        'field': 'model',
        'requestValue': req.vehicleModel,
        'offerValue': offer.vehicleModel ?? 'Other',
      });
    }

    // 3. Year check
    if (reqYear.isNotEmpty && offYear.isNotEmpty) {
      final ry = int.tryParse(reqYear);
      final oy = int.tryParse(offYear);
      if (ry != null && oy != null && (ry - oy).abs() > 1) {
        mismatches.add({
          'field': 'year',
          'requestValue': req.vehicleYear,
          'offerValue': offYear.toUpperCase(),
        });
      }
    }

    // 4. Engine compatibility check
    if (reqEngine.isNotEmpty && offEngine.isNotEmpty && !_areEnginesCompatible(reqEngine, offEngine)) {
      mismatches.add({
        'field': 'engine',
        'requestValue': req.vehicleEngine,
        'offerValue': offEngine.toUpperCase(),
      });
    }

    // 5. Fuel check
    if (reqFuel.isNotEmpty && offFuel.isNotEmpty && reqFuel != offFuel) {
      mismatches.add({
        'field': 'fuel_type',
        'requestValue': req.fuelType,
        'offerValue': offFuel.toUpperCase(),
      });
    }

    // 6. Country check (compare normalized country keys so "Germany (European)" == "GERMANY")
    if (reqCountryNorm.isNotEmpty &&
        offCountry.isNotEmpty &&
        reqCountryNorm != offCountry) {
      mismatches.add({
        'field': 'manufacture_country',
        'requestValue': req.manufactureCountry,
        'offerValue': offer.manufactureCountry?.trim().isNotEmpty == true
            ? offer.manufactureCountry!.trim()
            : offCountry,
      });
    }

    // 7. Location check
    if (req.city.trim().isNotEmpty &&
        offer.city.trim().isNotEmpty &&
        req.city.trim().toLowerCase() != offer.city.trim().toLowerCase()) {
      mismatches.add({
        'field': 'location',
        'requestValue': req.city,
        'requestRegion': req.region ?? '',
        'offerValue': offer.city,
        'offerRegion': offer.region,
      });
    }

    return mismatches;
  }

  // Smart Recommendation Algorithm: calculates a fuzzy compatibility score based on ALL data
  // NOTE: Self-exclusion is handled by the caller, NOT here — this is a pure scoring function
  int calculateOfferMatchScore(AccessoryRequest req, Offer offer) {

    // Normalize request strings
    final reqBrand = req.vehicleBrand.toLowerCase().trim();
    final reqModel = req.vehicleModel.toLowerCase().trim();
    final reqCategory = req.category.toLowerCase().trim();
    final reqCategoryTr = req.category.tr.toLowerCase().trim();
    final reqYearStr = req.vehicleYear.toLowerCase().trim();
    final reqEngine = req.vehicleEngine.toLowerCase().trim();
    final reqFuel = req.fuelType.toLowerCase().trim();
    final reqCountry = req.manufactureCountry.toLowerCase().trim();

    // Normalize offer strings
    var offBrand = (offer.vehicleBrand ?? offer.request?.vehicleBrand ?? '').toLowerCase().trim();
    var offModel = (offer.vehicleModel ?? offer.request?.vehicleModel ?? '').toLowerCase().trim();
    var offCategory = (offer.category ?? offer.request?.category ?? '').toLowerCase().trim();
    var offCategoryTr = (offer.category ?? offer.request?.category ?? '').tr.toLowerCase().trim();
    final offYearStr = (offer.vehicleYear ?? offer.request?.vehicleYear ?? '').toLowerCase().trim();
    var offEngine = (offer.vehicleEngine ?? offer.request?.vehicleEngine ?? '').toLowerCase().trim();
    final offFuel = (offer.fuelType ?? offer.request?.fuelType ?? '').toLowerCase().trim();

    final desc = offer.description.toLowerCase();
    final notes = (offer.notes ?? '').toLowerCase();

    // Soft fallbacks: extract brand/model/engine/country from description/notes if empty
    if (offBrand.isEmpty && reqBrand.isNotEmpty) {
      if (desc.contains(reqBrand) || notes.contains(reqBrand)) offBrand = reqBrand;
    }
    if (offModel.isEmpty && reqModel.isNotEmpty) {
      if (desc.contains(reqModel) || notes.contains(reqModel)) offModel = reqModel;
    }
    if (offCategory.isEmpty && reqCategory.isNotEmpty) {
      if (desc.contains(reqCategory) || notes.contains(reqCategory) || desc.contains(reqCategoryTr) || notes.contains(reqCategoryTr)) {
        offCategory = reqCategory;
      }
    }
    if (offEngine.isEmpty) {
      final extracted = _extractEngineFromText('$desc $notes');
      if (extracted.isNotEmpty) offEngine = extracted;
    }
    final offCountry = _extractCountryFromText('$desc $notes');

    // 2. Strict Constraints: Brand & Model Mismatch
    if (reqBrand.isNotEmpty && offBrand.isNotEmpty) {
      final brandSim = _tokenSimilarity(reqBrand, offBrand);
      final isBrandSub = _isSubMatch(reqBrand, offBrand);
      final spellSim = _spellingSimilarity(reqBrand, offBrand);
      if (brandSim < 0.1 && !isBrandSub && spellSim < 0.7) {
        return 0; // Completely different brands (e.g. Toyota vs BMW)
      }
    }
    if (reqModel.isNotEmpty && offModel.isNotEmpty) {
      final modelSim = _tokenSimilarity(reqModel, offModel);
      final isModelSub = _isSubMatch(reqModel, offModel);
      final spellSim = _spellingSimilarity(reqModel, offModel);
      if (modelSim < 0.1 && !isModelSub && spellSim < 0.7) {
        return 0; // Completely different models
      }
    }

    int score = 0;

    // Evaluate Brand (Max 25)
    if (reqBrand.isNotEmpty && offBrand.isNotEmpty) {
      final brandSim = _tokenSimilarity(reqBrand, offBrand);
      final spellSim = _spellingSimilarity(reqBrand, offBrand);
      if (brandSim == 1.0 || spellSim == 1.0) {
        score += 25;
      } else if (brandSim >= 0.5 || _isSubMatch(reqBrand, offBrand) || spellSim >= 0.7) {
        score += 20;
      } else if (brandSim >= 0.2 || spellSim >= 0.5) {
        score += 10;
      }
    } else if (reqBrand.isNotEmpty || offBrand.isNotEmpty) {
      score += 10;
    }

    // Evaluate Model (Max 25)
    if (reqModel.isNotEmpty && offModel.isNotEmpty) {
      final modelSim = _tokenSimilarity(reqModel, offModel);
      final spellSim = _spellingSimilarity(reqModel, offModel);
      if (modelSim == 1.0 || spellSim == 1.0) {
        score += 25;
      } else if (modelSim >= 0.5 || _isSubMatch(reqModel, offModel) || spellSim >= 0.7) {
        score += 20;
      } else if (modelSim >= 0.2 || spellSim >= 0.5) {
        score += 10;
      }
    } else if (reqModel.isNotEmpty || offModel.isNotEmpty) {
      score += 10;
    }

    // Evaluate Category (Max 20)
    if (reqCategory.isNotEmpty && offCategory.isNotEmpty) {
      if (reqCategory == offCategory || reqCategoryTr == offCategoryTr || _isSubMatch(reqCategory, offCategory)) {
        score += 20;
      } else if (_tokenSimilarity(reqCategory, offCategory) >= 0.3) {
        score += 15;
      } else {
        // Different categories but still could be relevant — give small credit
        score += 5;
      }
    } else {
      if (reqCategory.isNotEmpty && (desc.contains(reqCategory) || notes.contains(reqCategory) || desc.contains(reqCategoryTr) || notes.contains(reqCategoryTr))) {
        score += 15;
      } else {
        score += 5; // Missing category = small benefit of doubt
      }
    }

    // Evaluate Year Proximity (Max 10)
    if (reqYearStr.isNotEmpty && offYearStr.isNotEmpty) {
      final reqYear = int.tryParse(reqYearStr);
      final offYear = int.tryParse(offYearStr);
      if (reqYear != null && offYear != null) {
        final diff = (reqYear - offYear).abs();
        if (diff == 0) {
          score += 10;
        } else if (diff <= 2) {
          score += 8;
        } else if (diff <= 5) {
          score += 5;
        }
      }
    } else {
      score += 5;
    }

    // Evaluate Geographic Proximity (Max 10)
    if (req.city.isNotEmpty && offer.city.isNotEmpty) {
      if (req.city == offer.city) {
        score += 10;
      } else if (req.region != null && req.region == offer.region) {
        score += 6;
      } else {
        score += 2;
      }
    } else {
      score += 5;
    }

    // Evaluate Description Keywords Overlap (Max 20)
    final reqKeywords = _extractKeywords(req.description);
    final offKeywords = _extractKeywords('$desc $notes ${offer.category ?? ''}');
    if (reqKeywords.isNotEmpty && offKeywords.isNotEmpty) {
      final overlap = reqKeywords.intersection(offKeywords).length;
      if (overlap >= 3) {
        score += 20;
      } else if (overlap == 2) {
        score += 15;
      } else if (overlap == 1) {
        score += 10;
      }
    }

    // --- Soft Mismatch Penalties (instead of rejecting completely) ---
    // Engine displacement or configuration mismatch
    if (reqEngine.isNotEmpty && offEngine.isNotEmpty) {
      final engineLevel = _engineCompatibilityLevel(reqEngine, offEngine);
      if (engineLevel == 'incompatible') {
        score -= 20; // Completely different engine type
      } else if (engineLevel == 'close') {
        score -= 8; // Similar displacement (e.g. 1.0 vs 1.2) — softer penalty
      }
    }
    // Fuel type mismatch: -20 penalty
    if (reqFuel.isNotEmpty && offFuel.isNotEmpty && reqFuel != offFuel) {
      score -= 20;
    }
    // Manufacture country mismatch: -15 penalty
    if (reqCountry.isNotEmpty && offCountry.isNotEmpty && reqCountry != offCountry) {
      score -= 15;
    }
    // Large Year difference (>3 years): -15 penalty
    if (reqYearStr.isNotEmpty && offYearStr.isNotEmpty) {
      final reqYear = int.tryParse(reqYearStr);
      final offYear = int.tryParse(offYearStr);
      if (reqYear != null && offYear != null && (reqYear - offYear).abs() > 3) {
        score -= 15;
      }
    }

    return score < 0 ? 0 : score;
  }

  // Dynamic matching system: fetches and compiles all offers responding to this customer's requests
  Future<void> fetchOffersForCustomerRequests() async {
    if (Get.find<AuthController>().currentUser.value == null) {
      return;
    }
    try {
      isLoading.value = true;
      final requestsController = Get.find<RequestsController>();
      
      // Ensure customer's requests are up to date
      await requestsController.fetchMyRequests();
      
      final customerRequests = requestsController.myRequests;
      final List<Offer> compiledOffers = [];
      final directIds = <String>{};

      // 1. Fetch all offers in the system to extract relevant store items
      final allOffersResponse = await _apiService.getAllOffers();
      List<Offer> allSystemOffers = [];
      if (allOffersResponse.statusCode == 200) {
        final List<dynamic> data = allOffersResponse.data;
        allSystemOffers = data.map((json) => Offer.fromJson(json)).toList();
      }
      // Cache for customer search feature
      _allSystemOffersCache.assignAll(allSystemOffers);

      // 2. Loop requests and match them against direct offer responses & general store offers
      for (final req in customerRequests) {
        // Get direct proposal offers submitted for this specific request (always compile them)
        final directResponse = await _apiService.getOffersByRequest(req.id);
        if (directResponse.statusCode == 200) {
          final List<dynamic> data = directResponse.data;
          final directOffers = data.map((json) {
            final o = Offer.fromJson(json);
            return Offer(
              id: o.id,
              requestId: req.id,
              request: req, // Explicitly attach the request object
              supplier: o.supplier,
              price: o.price,
              condition: o.condition,
              deliveryTime: o.deliveryTime,
              notes: o.notes,
              description: o.description,
              city: o.city,
              region: o.region,
              status: o.status,
              createdAt: o.createdAt,
              quantity: o.quantity,
              inStore: o.inStore,
              vehicleBrand: o.vehicleBrand,
              vehicleModel: o.vehicleModel,
              vehicleYear: o.vehicleYear,
              vehicleEngine: o.vehicleEngine,
              fuelType: o.fuelType,
              category: o.category,
              vehicleType: o.vehicleType,
              manufactureCountry: o.manufactureCountry,
              brandOriginCountry: o.brandOriginCountry,
              phoneNumber: o.phoneNumber,
              locked: o.locked, // keep the server's mask flag
              completedAt: o.completedAt,
              ratingRequestedAt: o.ratingRequestedAt,
              rating: o.rating,
              imageUrl: o.imageUrl,
              deliveryAvailable: o.deliveryAvailable,
              exchangeAvailable: o.exchangeAvailable,
            );
          }).toList();
          compiledOffers.addAll(directOffers);
          directIds.addAll(directOffers.map((o) => o.id));
        }

        // Search general store offers ONLY if the request is not completed
        final isCompleted = req.status.toLowerCase() == 'completed';
        if (!isCompleted) {
          final matchedStoreOffers = allSystemOffers.where((offer) {
            final isStoreListing = offer.requestId == null || offer.inStore;
            if (!isStoreListing) return false;

            if (offer.requestId == req.id) return false;

            // Self-exclusion: disabled for local testing convenience so users can test matching with one account
            // if (offer.supplier?.id == currentUserId) return false;

            final matchScore = calculateOfferMatchScore(req, offer);
            // Lowered matching threshold to 25 to support soft-matching warning offers!
            return matchScore >= 25;
          }).toList();

          final mappedStoreOffers = matchedStoreOffers.map((o) {
            return Offer(
              id: o.id,
              requestId: req.id,
              request: req,
              supplier: o.supplier,
              price: o.price,
              condition: o.condition,
              deliveryTime: o.deliveryTime,
              notes: o.notes,
              description: o.description,
              city: o.city,
              region: o.region,
              status: o.status,
              createdAt: o.createdAt,
              quantity: o.quantity,
              inStore: o.inStore,
              vehicleBrand: o.vehicleBrand,
              vehicleModel: o.vehicleModel,
              vehicleYear: o.vehicleYear,
              vehicleEngine: o.vehicleEngine,
              fuelType: o.fuelType,
              category: o.category,
              vehicleType: o.vehicleType,
              manufactureCountry: o.manufactureCountry,
              brandOriginCountry: o.brandOriginCountry,
              phoneNumber: o.phoneNumber,
              locked: o.locked, // keep the server's mask flag
              completedAt: o.completedAt,
              ratingRequestedAt: o.ratingRequestedAt,
              rating: o.rating,
              imageUrl: o.imageUrl,
              deliveryAvailable: o.deliveryAvailable,
              exchangeAvailable: o.exchangeAvailable,
            );
          }).toList();

          compiledOffers.addAll(mappedStoreOffers);
        }
      }

      // Deduplicate by offer ID to keep compilation clean
      final seenIds = <String>{};
      final uniqueOffers = compiledOffers.where((o) => seenIds.add(o.id)).toList();

      // Dynamic Sorting: Active requests first, highest match score next, then lower prices
      uniqueOffers.sort((a, b) {
        final reqA = a.request;
        final reqB = b.request;

        final isACompleted = reqA != null && reqA.status.toLowerCase() == 'completed';
        final isBCompleted = reqB != null && reqB.status.toLowerCase() == 'completed';

        // completed requests should go to the bottom
        if (isACompleted != isBCompleted) {
          return isACompleted ? 1 : -1;
        }

        // Direct proposals get a massive fixed boost
        int scoreA = (reqA != null && a.requestId == reqA.id) ? 1000 : 0;
        int scoreB = (reqB != null && b.requestId == reqB.id) ? 1000 : 0;

        // Compute fuzzy scores for general store matches
        if (scoreA == 0 && reqA != null) scoreA = calculateOfferMatchScore(reqA, a);
        if (scoreB == 0 && reqB != null) scoreB = calculateOfferMatchScore(reqB, b);

        // Priority 1: Match Score (Descending)
        final scoreComparison = scoreB.compareTo(scoreA);
        if (scoreComparison != 0) return scoreComparison;

        // Priority 2: Price (Ascending - lower price first)
        return a.price.compareTo(b.price);
      });

      directOfferIds.assignAll(directIds);
      customerOffers.assignAll(uniqueOffers);
    } catch (e) {
      print('Error compiling customer offers: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Filter for Store Inventory (Offers NOT tied to a request or marked as inStore)
  List<Offer> get storeInventory => 
      allOffers.where((o) => o.requestId == null || o.inStore).toList();

  // Filter for Active/Pending Trackable Offers
  List<Offer> get activeOffers => 
      allOffers.where((o) => o.status == 'pending' || o.status == 'accepted').toList();

  // Filter for History (Completed/Rejected)
  List<Offer> get historyOffers => 
      allOffers.where((o) => o.status == 'rejected' || o.status == 'withdrawn').toList();

  Future<void> updateQuantity(String id, int quantity) async {
    if (quantity < 0) return;

    final index = allOffers.indexWhere((o) => o.id == id);
    if (index == -1) return;

    final old = allOffers[index];
    if (old.quantity == quantity) return;

    // Optimistically update local state immediately for instant smooth feedback
    allOffers[index] = Offer(
      id: old.id,
      requestId: old.requestId,
      request: old.request,
      supplier: old.supplier,
      price: old.price,
      condition: old.condition,
      deliveryTime: old.deliveryTime,
      notes: old.notes,
      description: old.description,
      city: old.city,
      region: old.region,
      status: old.status,
      createdAt: old.createdAt,
      quantity: quantity,
      inStore: old.inStore,
      vehicleBrand: old.vehicleBrand,
      vehicleModel: old.vehicleModel,
      vehicleYear: old.vehicleYear,
      vehicleEngine: old.vehicleEngine,
      fuelType: old.fuelType,
      category: old.category,
      vehicleType: old.vehicleType,
      manufactureCountry: old.manufactureCountry,
      brandOriginCountry: old.brandOriginCountry,
    );
    allOffers.refresh();

    try {
      final response = await _apiService.updateQuantity(id, quantity);
      if (response.statusCode != 200 && response.statusCode != 204) {
        // Rollback if request was not successful
        allOffers[index] = old;
        allOffers.refresh();
        Get.snackbar(
          'Error',
          'Failed to update quantity.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFDC2626),
          colorText: Colors.white,
          margin: const EdgeInsets.all(12),
          borderRadius: 8,
        );
      }
    } catch (e) {
      print('Error updating quantity: $e');
      // Rollback on network failure
      allOffers[index] = old;
      allOffers.refresh();
      Get.snackbar(
        'Error',
        'Failed to update quantity.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 8,
      );
    }
  }

  Future<bool> deleteOffer(String id) async {
    try {
      isLoading.value = true;
      final response = await _apiService.deleteOffer(id);
      if (response.statusCode == 200 || response.statusCode == 204) {
        allOffers.removeWhere((o) => o.id == id);
        customerOffers.removeWhere((o) => o.id == id);
        Get.snackbar(
          'Success',
          'Offer permanently deleted',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF4CAF50),
          colorText: Colors.white,
        );
        return true;
      }
    } catch (e) {
      print('Error deleting offer: $e');
      Get.snackbar(
        'Error',
        'Failed to delete offer. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFD32F2F),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
    return false;
  }

  // Helper to check if an offer matches a text query
  bool _offerMatchesTextQuery(Offer offer, String query) {
    final category = (offer.category ?? '').toLowerCase();
    final categoryTr = (offer.category ?? '').tr.toLowerCase();
    final brand = (offer.vehicleBrand ?? '').toLowerCase();
    final model = (offer.vehicleModel ?? '').toLowerCase();
    final desc = offer.description.toLowerCase();
    final city = offer.city.toLowerCase();
    final region = offer.region.toLowerCase();
    final notes = (offer.notes ?? '').toLowerCase();
    final condition = offer.condition.toLowerCase();
    final year = (offer.vehicleYear ?? '').toLowerCase();
    final engine = (offer.vehicleEngine ?? '').toLowerCase();
    final fuel = (offer.fuelType ?? '').toLowerCase();
    final supplierName = (offer.supplier?.companyName ?? offer.supplier?.fullName ?? '').toLowerCase();

    return category.contains(query) ||
        categoryTr.contains(query) ||
        brand.contains(query) ||
        model.contains(query) ||
        desc.contains(query) ||
        notes.contains(query) ||
        condition.contains(query) ||
        year.contains(query) ||
        engine.contains(query) ||
        fuel.contains(query) ||
        supplierName.contains(query) ||
        city.contains(query) ||
        region.contains(query);
  }

  List<Offer> get filteredCustomerOffers {
    final query = customerSearchQuery.value.toLowerCase().trim();

    if (query.isEmpty) {
      return customerOffers;
    }

    // When user searches, search BOTH the pre-matched offers AND all system offers
    // This ensures the customer can discover any offer in the system

    // First: filter the pre-matched customer offers
    final matchedResults = customerOffers.where((offer) =>
        _offerMatchesTextQuery(offer, query)).toList();

    // Second: search ALL system offers for additional results the matching didn't catch
    final matchedIds = matchedResults.map((o) => o.id).toSet();
    final additionalResults = _allSystemOffersCache.where((offer) {
      // Skip offers already in matched results
      if (matchedIds.contains(offer.id)) return false;
      // Skip own offers: disabled for local testing convenience
      // if (offer.supplier?.id == currentUserId) return false;
      // Must match the search query
      return _offerMatchesTextQuery(offer, query);
    }).toList();

    // Combine: matched offers first (higher priority), then additional search results
    return [...matchedResults, ...additionalResults];
  }

  @override
  void onClose() {
    customerSearchController.dispose();
    super.onClose();
  }
}
