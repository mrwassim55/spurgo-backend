import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../routes/app_routes.dart';
import '../services/offer_api_service.dart';
import 'package:spurgo/core/services/gemini_api_service.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../requests/models/accessory_request_model.dart';

import '../../auth/controllers/auth_controller.dart';
import '../../../core/utils/phone_validator.dart';
import './offers_controller.dart';
import '../../requests/controllers/requests_controller.dart';

class CreateOfferController extends GetxController {
  final OfferApiService _apiService = Get.find<OfferApiService>();

  // Context
  final requestId = RxnString();
  // Agent (staff) adding an offer on behalf of this store.
  final onBehalfOfSupplierId = RxnString();

  // Step 1: Scan State
  final List<String> selectedImages = <String>[].obs;
  final RxMap<String, dynamic> aiResults = <String, dynamic>{}.obs;
  final RxBool isScanning = false.obs;
  final RxBool hasAcceptedSuggestions = false.obs;
  final RxBool isSubmitting = false.obs;

  // Step 2: Vehicle Specs Form
  final selectedVehicleType = 'Car'.obs;
  final selectedCountry = 'Germany (European)'.obs;
  final brandOriginCountry = 'Germany (European)'.obs;
  final manufactureCountryOther = ''.obs;
  final manufactureCountries = [
    'Germany (European)',
    'Japan (Asian)',
    'USA (American)',
    'South Korea (Asian)',
    'Italy (European)',
    'France (European)',
    'UK (British)',
    'China (Chinese)',
    'Other'
  ];
  final vehicleBrand = ''.obs;
  final modelName = ''.obs;
  final manufactureYear = ''.obs;
  final engineSize = ''.obs;
  final selectedFuelType = 'Petrol'.obs;

  // Step 3: Part & Location Details Form
  final selectedCategory = 'Accessories'.obs;
  final partDescription = ''.obs;
  final selectedRegion = ''.obs;
  final selectedCity = ''.obs;

  // Step 4: Pricing & Terms
  final selectedCondition = 'New'.obs;
  final priceController = TextEditingController();
  final isPriceEntered = false.obs;
  final estimatedDelivery = '1-2 days'.obs;
  final notesController = TextEditingController();
  final selectedQuantity = 1.obs;
  final inStore = false.obs;
  final rxPhoneCode = '+218'.obs;
  final phoneNumber = ''.obs;

  late final TextEditingController vehicleBrandCtrl;
  late final TextEditingController modelNameCtrl;
  late final TextEditingController manufactureYearCtrl;
  late final TextEditingController engineSizeCtrl;
  late final TextEditingController partDescriptionCtrl;
  late final TextEditingController regionCtrl;
  late final TextEditingController cityCtrl;
  late final TextEditingController manufactureCountryOtherCtrl;
  late final TextEditingController phoneCtrl;

  @override
  void onInit() {
    super.onInit();
    
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;
    final parsedPhone = PhoneValidator.parsePhoneNumber(user?.phoneNumber);
    rxPhoneCode.value = parsedPhone['code']!;
    phoneNumber.value = parsedPhone['number']!;

    _initControllers();

    priceController.addListener(() {
      isPriceEntered.value = priceController.text.isNotEmpty;
    });

    initFromArguments(Get.arguments);
  }

  @override
  void onReady() {
    super.onReady();
    initFromArguments(Get.arguments);
  }

  void initFromArguments(dynamic args) {
    if (args == null) return;
    ensureControllersValid();

    if (args is Map) {
      requestId.value = args['requestId']?.toString();
      onBehalfOfSupplierId.value = args['supplierId']?.toString();
      if (args['request'] != null && args['request'] is AccessoryRequest) {
        final request = args['request'] as AccessoryRequest;
        requestId.value = request.id;
        vehicleBrand.value = request.vehicleBrand;
        modelName.value = request.vehicleModel;
        manufactureYear.value = request.vehicleYear;
        engineSize.value = request.vehicleEngine;
        selectedFuelType.value = request.fuelType.isNotEmpty ? request.fuelType : 'Petrol';
        selectedCategory.value = request.category.isNotEmpty ? request.category : 'Accessories';
        partDescription.value = request.description;
        selectedCity.value = request.city;
        selectedRegion.value = request.region ?? '';
        selectedVehicleType.value = request.vehicleType.isNotEmpty ? request.vehicleType : 'Car';
        brandOriginCountry.value = request.manufactureCountry;
        selectedCountry.value = request.manufactureCountry;

        _safeSetControllerText(vehicleBrandCtrl, request.vehicleBrand);
        _safeSetControllerText(modelNameCtrl, request.vehicleModel);
        _safeSetControllerText(manufactureYearCtrl, request.vehicleYear);
        _safeSetControllerText(engineSizeCtrl, request.vehicleEngine);
        _safeSetControllerText(partDescriptionCtrl, request.description);
        _safeSetControllerText(cityCtrl, request.city);
        _safeSetControllerText(regionCtrl, request.region ?? '');
      }
    } else if (args is String) {
      requestId.value = args;
    }
  }

  bool _isDisposed(TextEditingController ctrl) {
    try {
      final _ = ctrl.text;
      return false;
    } catch (_) {
      return true;
    }
  }

  void ensureControllersValid() {
    if (_isDisposed(vehicleBrandCtrl)) {
      vehicleBrandCtrl = TextEditingController(text: vehicleBrand.value)
        ..addListener(() => vehicleBrand.value = vehicleBrandCtrl.text);
    }
    if (_isDisposed(modelNameCtrl)) {
      modelNameCtrl = TextEditingController(text: modelName.value)
        ..addListener(() => modelName.value = modelNameCtrl.text);
    }
    if (_isDisposed(manufactureYearCtrl)) {
      manufactureYearCtrl = TextEditingController(text: manufactureYear.value)
        ..addListener(() => manufactureYear.value = manufactureYearCtrl.text);
    }
    if (_isDisposed(engineSizeCtrl)) {
      engineSizeCtrl = TextEditingController(text: engineSize.value)
        ..addListener(() => engineSize.value = engineSizeCtrl.text);
    }
    if (_isDisposed(partDescriptionCtrl)) {
      partDescriptionCtrl = TextEditingController(text: partDescription.value)
        ..addListener(() => partDescription.value = partDescriptionCtrl.text);
    }
    if (_isDisposed(regionCtrl)) {
      regionCtrl = TextEditingController(text: selectedRegion.value)
        ..addListener(() => selectedRegion.value = regionCtrl.text);
    }
    if (_isDisposed(cityCtrl)) {
      cityCtrl = TextEditingController(text: selectedCity.value)
        ..addListener(() => selectedCity.value = cityCtrl.text);
    }
    if (_isDisposed(manufactureCountryOtherCtrl)) {
      manufactureCountryOtherCtrl = TextEditingController(text: manufactureCountryOther.value)
        ..addListener(() => manufactureCountryOther.value = manufactureCountryOtherCtrl.text);
    }
    if (_isDisposed(phoneCtrl)) {
      phoneCtrl = TextEditingController(text: phoneNumber.value)
        ..addListener(() => phoneNumber.value = phoneCtrl.text);
    }
  }

  void _initControllers() {
    vehicleBrandCtrl = TextEditingController(text: vehicleBrand.value)
      ..addListener(() => vehicleBrand.value = vehicleBrandCtrl.text);
    modelNameCtrl = TextEditingController(text: modelName.value)
      ..addListener(() => modelName.value = modelNameCtrl.text);
    manufactureYearCtrl = TextEditingController(text: manufactureYear.value)
      ..addListener(() => manufactureYear.value = manufactureYearCtrl.text);
    engineSizeCtrl = TextEditingController(text: engineSize.value)
      ..addListener(() => engineSize.value = engineSizeCtrl.text);
    partDescriptionCtrl = TextEditingController(text: partDescription.value)
      ..addListener(() => partDescription.value = partDescriptionCtrl.text);
    regionCtrl = TextEditingController(text: selectedRegion.value)
      ..addListener(() => selectedRegion.value = regionCtrl.text);
    cityCtrl = TextEditingController(text: selectedCity.value)
      ..addListener(() => selectedCity.value = cityCtrl.text);
    manufactureCountryOtherCtrl = TextEditingController(text: manufactureCountryOther.value)
      ..addListener(() => manufactureCountryOther.value = manufactureCountryOtherCtrl.text);
    phoneCtrl = TextEditingController(text: phoneNumber.value)
      ..addListener(() => phoneNumber.value = phoneCtrl.text);
  }

  @override
  void onClose() {
    // When GetX lazyPut with fenix:true is active, we don't dispose controllers prematurely
    super.onClose();
  }

  // Validations
  bool get isStep2Valid =>
      vehicleBrand.value.trim().isNotEmpty &&
      modelName.value.trim().isNotEmpty &&
      manufactureYear.value.trim().isNotEmpty &&
      engineSize.value.trim().isNotEmpty;

  bool get isStep3Valid =>
      partDescription.value.trim().isNotEmpty &&
      selectedCity.value.trim().isNotEmpty &&
      selectedRegion.value.trim().isNotEmpty;

  bool get isStep4Valid {
    final phoneErr = PhoneValidator.validate(rxPhoneCode.value, phoneNumber.value);
    return isPriceEntered.value && phoneErr == null;
  }

  // Navigation
  Future<void> nextStep() async {
    final current = Get.currentRoute;
    if (current == AppRoutes.createOfferStep1) {
      Get.toNamed(AppRoutes.createOfferStep2);
    } else if (current == AppRoutes.createOfferStep2) {
      Get.toNamed(AppRoutes.createOfferStep3);
    } else if (current == AppRoutes.createOfferStep3) {
      Get.toNamed(AppRoutes.createOfferStep4);
    }
  }

  void previousStep() {
    Get.back();
  }

  // AI Scanning Native logic
  Future<void> pickImageAndScan() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (image == null) return;

      selectedImages.clear();
      selectedImages.add(image.path);
      
      isScanning.value = true;
      aiResults.clear();
      hasAcceptedSuggestions.value = false;

      final geminiService = Get.find<GeminiApiService>();
      final results = await geminiService.analyzePartImage(image.path);

      isScanning.value = false;

      if (results != null) {
        aiResults.value = results;
      } else {
        Get.snackbar(
          'scan_failed_title'.tr,
          'scan_failed_desc'.tr,
          backgroundColor: Colors.amber.shade700,
          colorText: Colors.white,
        );
      }
    } on GeminiException {
      isScanning.value = false;
      _showAiUnavailableDialog();
    } catch (e) {
      isScanning.value = false;
      Get.snackbar(
        'error'.tr,
        'scan_error_desc'.trParams({'error': e.toString()}),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _showAiUnavailableDialog() {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 380),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1E0F172A),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Header Icon Badge
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFFF7A00).withOpacity(0.25),
                    width: 1.2,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: Color(0xFFFF7A00),
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title (Constrained, cannot overflow)
              Text(
                'ai_unavailable'.tr,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),

              // Description
              Text(
                'ai_unavailable_desc'.tr,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 22),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF64748B),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        'cancel'.tr,
                        style: GoogleFonts.cairo(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        Get.toNamed(AppRoutes.createOfferStep2);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7A00),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        'fill_manually'.tr,
                        style: GoogleFonts.cairo(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  void _safeClearController(TextEditingController ctrl) {
    try {
      ctrl.clear();
    } catch (_) {}
  }

  void _safeSetControllerText(TextEditingController ctrl, String text) {
    try {
      ctrl.text = text;
    } catch (_) {}
  }

  void applyAiSuggestions() {
    if (aiResults.isEmpty) return;

    ensureControllersValid();

    selectedVehicleType.value = _sanitizeVehicleType(aiResults['vehicleType']);
    selectedCountry.value = _sanitizeCountry(aiResults['manufactureCountry']);
    brandOriginCountry.value = _sanitizeCountry(aiResults['brandOriginCountry']);
    
    _safeSetControllerText(vehicleBrandCtrl, (aiResults['vehicleBrand'] ?? '').toString());
    _safeSetControllerText(modelNameCtrl, (aiResults['modelName'] ?? '').toString());
    _safeSetControllerText(manufactureYearCtrl, (aiResults['manufactureYear'] ?? '').toString());
    _safeSetControllerText(engineSizeCtrl, (aiResults['engineSize'] ?? '').toString());
    selectedFuelType.value = _sanitizeFuelType(aiResults['fuelType']);
    selectedCategory.value = _sanitizeCategory(aiResults['category']);
    
    final partName = (aiResults['partName'] ?? '').toString();
    final desc = (aiResults['description'] ?? '').toString();
    final combinedDesc = partName.isNotEmpty && desc.isNotEmpty ? '$partName: $desc' : (partName.isNotEmpty ? partName : desc);
    _safeSetControllerText(partDescriptionCtrl, combinedDesc);

    hasAcceptedSuggestions.value = true;

    Get.snackbar(
      'suggestions_applied_title'.tr,
      'offer_suggestions_applied_desc'.tr,
      backgroundColor: const Color(0xFFE8F5E9),
      colorText: Colors.green.shade800,
      icon: const Icon(Icons.check_circle_outline, color: Colors.green),
    );
  }

  void discardAiSuggestions() {
    aiResults.clear();
    hasAcceptedSuggestions.value = false;
    
    vehicleBrand.value = '';
    modelName.value = '';
    manufactureYear.value = '';
    engineSize.value = '';
    partDescription.value = '';

    ensureControllersValid();

    _safeClearController(vehicleBrandCtrl);
    _safeClearController(modelNameCtrl);
    _safeClearController(manufactureYearCtrl);
    _safeClearController(engineSizeCtrl);
    _safeClearController(partDescriptionCtrl);
    
    Get.snackbar(
      'suggestions_discarded_title'.tr,
      'offer_suggestions_discarded_desc'.tr,
      backgroundColor: Colors.grey.shade800,
      colorText: Colors.white,
    );
  }

  Future<void> submitOffer() async {
    if (!isPriceEntered.value || priceController.text.trim().isEmpty) {
      Get.snackbar(
        'offer_price'.tr,
        'enter_valid_price'.tr.isNotEmpty ? 'enter_valid_price'.tr : 'Please enter the offer price',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final phoneErr = PhoneValidator.validate(rxPhoneCode.value, phoneNumber.value);
    if (phoneErr != null) {
      Get.snackbar(
        'invalid_phone'.tr,
        phoneErr,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    if (requestId.value != null) {
      // Respond to request: Ask if they also want to list it in their store!
      Get.dialog(
        AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              const Icon(Icons.store_mall_directory_rounded, color: Color(0xFFFF7A00)),
              const SizedBox(width: 12),
              Text('add_to_my_store'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'add_to_store_question'.tr,
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 20),
              Text(
                'initial_quantity'.tr,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      if (selectedQuantity.value > 1) {
                        selectedQuantity.value--;
                      }
                    },
                    icon: const Icon(Icons.remove_circle_outline_rounded, color: Colors.grey, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Obx(() => Text(
                    '${selectedQuantity.value}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  )),
                  const SizedBox(width: 16),
                  IconButton(
                    onPressed: () => selectedQuantity.value++,
                    icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFFFF7A00), size: 28),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Get.back(); // close dialog
                inStore.value = false;
                selectedQuantity.value = 1;
                await _performSubmit();
              },
              child: Text('no_only_offer'.tr, style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A00),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                Get.back(); // close dialog
                inStore.value = true;
                await _performSubmit();
              },
              child: Text('yes_add_to_store'.tr, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        barrierDismissible: false,
      );
    } else {
      // General Listing (directly in store): It is inStore by default!
      inStore.value = true;
      await _performSubmit();
    }
  }

  Future<void> _performSubmit() async {
    if (isSubmitting.value) return;
    print('🚀 [Offer Submission] Starting submission for Request ID: ${requestId.value ?? "None (General Listing)"}');

    isSubmitting.value = true;

    try {
      Get.dialog(
        const LoadingWidget(),
        barrierDismissible: false,
      );

      final offerData = {
        'requestId': requestId.value,
        'price': double.tryParse(priceController.text) ?? 0.0,
        'condition': selectedCondition.value,
        'deliveryTime': estimatedDelivery.value,
        'notes': notesController.text,
        'description': partDescription.value,
        'city': selectedCity.value,
        'region': selectedRegion.value,
        'vehicleType': selectedVehicleType.value,
        'manufactureCountry': selectedCountry.value == 'Other' && manufactureCountryOther.value.isNotEmpty
            ? manufactureCountryOther.value
            : selectedCountry.value,
        'brandOriginCountry': brandOriginCountry.value,
        'vehicleBrand': vehicleBrand.value,
        'vehicleModel': modelName.value,
        'vehicleYear': manufactureYear.value,
        'vehicleEngine': engineSize.value,
        'fuelType': selectedFuelType.value,
        'category': selectedCategory.value,
        'quantity': selectedQuantity.value,
        'inStore': inStore.value,
        'phoneNumber': rxPhoneCode.value + phoneNumber.value.trim(),
        if (onBehalfOfSupplierId.value != null) 'supplierId': onBehalfOfSupplierId.value,
      };

      print('📡 [Offer Submission] Payload: $offerData');
      await _apiService.createOffer(offerData);
      print('✅ [Offer Submission] API Success!');

      // Refresh offers and requests across active controllers
      if (Get.isRegistered<OffersController>()) {
        Get.find<OffersController>().fetchMyOffers();
        Get.find<OffersController>().fetchOffersForCustomerRequests();
      }
      if (Get.isRegistered<RequestsController>()) {
        Get.find<RequestsController>().fetchAllRequests();
      }

      // Reset form state
      priceController.clear();
      notesController.clear();
      requestId.value = null;
      onBehalfOfSupplierId.value = null;

      if (Get.isDialogOpen ?? false) Get.back(); // Close loading safely
      isSubmitting.value = false;
      
      Get.delete<CreateOfferController>();
      Get.toNamed(AppRoutes.createOfferSuccess);
    } catch (e) {
      print('❌ [Offer Submission] EXCEPTION: $e');
      if (Get.isDialogOpen ?? false) Get.back(); // Close loading safely
      isSubmitting.value = false;
      Get.snackbar(
        'error'.tr,
        'offer_submit_failed_desc'.trParams({'details': e.toString()}),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  String _sanitizeCountry(dynamic value) {
    if (value == null) return 'Germany (European)';
    final valStr = value.toString().toLowerCase().trim();
    
    for (final country in manufactureCountries) {
      final baseCountry = country.toLowerCase().split(' ').first;
      if (country.toLowerCase().contains(valStr) || valStr.contains(baseCountry)) {
        return country;
      }
    }
    return 'Other';
  }

  String _sanitizeFuelType(dynamic value) {
    if (value == null) return 'Petrol';
    final valStr = value.toString().toLowerCase().trim();
    if (valStr.contains('petrol') || valStr.contains('gasoline')) return 'Petrol';
    if (valStr.contains('diesel')) return 'Diesel';
    if (valStr.contains('hybrid') || valStr.contains('ev') || valStr.contains('electric')) return 'Hybrid/EV';
    return 'Petrol';
  }

  String _sanitizeVehicleType(dynamic value) {
    if (value == null) return 'Car';
    final valStr = value.toString().toLowerCase().trim();
    if (valStr.contains('car') || valStr.contains('auto') || valStr.contains('sedan') || valStr.contains('suv')) return 'Car';
    if (valStr.contains('truck') || valStr.contains('pickup') || valStr.contains('lorry')) return 'Truck';
    if (valStr.contains('bike') || valStr.contains('motorcycle')) return 'Bike';
    return 'Car';
  }

  String _sanitizeCategory(dynamic value) {
    if (value == null) return 'Accessories';
    final valStr = value.toString().toLowerCase().trim();
    final categories = ['Engine Parts', 'Body Parts', 'Brake System', 'Suspension', 'Electrical', 'Accessories'];
    for (final cat in categories) {
      final baseCat = cat.toLowerCase().split(' ').first;
      if (cat.toLowerCase().contains(valStr) || valStr.contains(baseCat)) {
        return cat;
      }
    }
    return 'Accessories';
  }
}
