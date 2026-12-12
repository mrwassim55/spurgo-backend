import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../routes/app_routes.dart';
import '../models/accessory_request_model.dart';
import 'package:spurgo/features/requests/services/request_api_service.dart';
import '../../../core/widgets/common_widgets.dart';

import '../../auth/controllers/auth_controller.dart';
import '../../../core/utils/phone_validator.dart';
import '../../../core/services/in_app_popup_service.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/config/api_endpoints.dart';
import '../../../core/utils/app_storage.dart';

class CreateRequestController extends GetxController {
  // Step 1: Scan State
  final List<String> selectedImages = <String>[].obs;
  final RxMap<String, dynamic> aiResults = <String, dynamic>{}.obs;
  final RxBool isScanning = false.obs;
  final RxBool hasAcceptedSuggestions = false.obs;
  final RxBool isSubmitting = false.obs;

  // Form State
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

  final selectedCategory = 'Accessories'.obs;
  final availableCategories = <String>[
    'Accessories',
    'Engine Parts',
    'Body Parts',
    'Brake System',
    'Suspension',
    'Electrical',
    'Transmission',
    'Cooling & AC',
    'Filters & Fluids',
    'Wheels & Tires',
  ].obs;
  final partDescription = ''.obs;
  final selectedRegion = ''.obs;
  final selectedCity = ''.obs;
  final detailedAddress = ''.obs;
  final rxPhoneCode = '+218'.obs;
  final phoneNumber = ''.obs;

  late final TextEditingController vehicleBrandCtrl;
  late final TextEditingController modelNameCtrl;
  late final TextEditingController manufactureYearCtrl;
  late final TextEditingController engineSizeCtrl;
  late final TextEditingController partDescriptionCtrl;
  late final TextEditingController cityCtrl;
  late final TextEditingController addressCtrl;
  late final TextEditingController manufactureCountryOtherCtrl;
  late final TextEditingController phoneCtrl;
  // Client doc §4: quantity + optional part number.
  final TextEditingController quantityCtrl = TextEditingController(text: '1');
  final TextEditingController partNumberCtrl = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;
    final parsedPhone = PhoneValidator.parsePhoneNumber(user?.phoneNumber);
    rxPhoneCode.value = parsedPhone['code']!;
    phoneNumber.value = parsedPhone['number']!;
    if ((user?.region ?? '').trim().isNotEmpty) {
      selectedRegion.value = user!.region!.trim();
    }
    if ((user?.city ?? '').trim().isNotEmpty) {
      selectedCity.value = user!.city!.trim();
    }

    // Check if we are reordering an existing request
    if (Get.arguments is AccessoryRequest) {
      final req = Get.arguments as AccessoryRequest;
      selectedVehicleType.value = req.vehicleType.isNotEmpty ? req.vehicleType : 'Car';
      manufactureCountryOther.value = req.manufactureCountry;
      vehicleBrand.value = req.vehicleBrand;
      modelName.value = req.vehicleModel;
      manufactureYear.value = req.vehicleYear;
      engineSize.value = req.vehicleEngine;
      selectedFuelType.value = req.fuelType.isNotEmpty ? req.fuelType : 'Petrol';
      selectedCategory.value = req.category.isNotEmpty ? req.category : 'Accessories';
      partDescription.value = req.description;
      selectedRegion.value = req.region ?? '';
      selectedCity.value = req.city;
      detailedAddress.value = req.address;
      if (req.phoneNumber != null && req.phoneNumber!.isNotEmpty) {
        final reqParsed = PhoneValidator.parsePhoneNumber(req.phoneNumber);
        rxPhoneCode.value = reqParsed['code']!;
        phoneNumber.value = reqParsed['number']!;
      }
    }

    _initControllers();
    fetchDynamicCategories();
    loadDraft();
    // Autosave the form as a draft while the customer types (shown under «المسودة» in «طلباتي»).
    for (final rx in <RxString>[vehicleBrand, modelName, manufactureYear, engineSize, partDescription, selectedRegion, selectedCity, phoneNumber]) {
      debounce(rx, (_) => saveDraft(), time: const Duration(milliseconds: 800));
    }
  }

  // Drafts --------------------------------------------------------------------------------
  // ponytail: one draft slot, kept on the device; photos aren't kept (picked files are temporary).
  // Move to a list / the server if customers need several drafts or drafts across devices.
  static const _draftKey = 'request_draft_v1';
  final draft = Rxn<Map<String, dynamic>>();

  Future<void> loadDraft() async {
    try {
      final raw = await AppStorage.getString(_draftKey);
      draft.value = raw == null ? null : Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      draft.value = null;
    }
  }

  Future<void> saveDraft() async {
    final hasContent = [vehicleBrand.value, modelName.value, partDescription.value].any((v) => v.trim().isNotEmpty);
    if (!hasContent) return;
    final data = <String, dynamic>{
      'vehicleType': selectedVehicleType.value,
      'country': selectedCountry.value,
      'brandOrigin': brandOriginCountry.value,
      'brand': vehicleBrand.value,
      'model': modelName.value,
      'year': manufactureYear.value,
      'engine': engineSize.value,
      'fuel': selectedFuelType.value,
      'category': selectedCategory.value,
      'description': partDescription.value,
      'region': selectedRegion.value,
      'city': selectedCity.value,
      'address': detailedAddress.value,
      'phoneCode': rxPhoneCode.value,
      'phone': phoneNumber.value,
      'quantity': quantityCtrl.text,
      'partNumber': partNumberCtrl.text,
      'savedAt': DateTime.now().toIso8601String(),
    };
    draft.value = data;
    await AppStorage.setString(_draftKey, jsonEncode(data));
  }

  Future<void> clearDraft() async {
    draft.value = null;
    await AppStorage.instance.delete(key: _draftKey);
  }

  /// Refills the wizard from the saved draft (text fields through their controllers so the screens update).
  void applyDraft(Map<String, dynamic> d) {
    String v(String k) => (d[k] ?? '').toString();
    if (v('vehicleType').isNotEmpty) selectedVehicleType.value = v('vehicleType');
    if (v('country').isNotEmpty) selectedCountry.value = v('country');
    if (v('brandOrigin').isNotEmpty) brandOriginCountry.value = v('brandOrigin');
    if (v('fuel').isNotEmpty) selectedFuelType.value = v('fuel');
    if (v('category').isNotEmpty) selectedCategory.value = v('category');
    selectedRegion.value = v('region');
    if (v('phoneCode').isNotEmpty) rxPhoneCode.value = v('phoneCode');
    vehicleBrandCtrl.text = v('brand');
    modelNameCtrl.text = v('model');
    manufactureYearCtrl.text = v('year');
    engineSizeCtrl.text = v('engine');
    partDescriptionCtrl.text = v('description');
    cityCtrl.text = v('city');
    addressCtrl.text = v('address');
    phoneCtrl.text = v('phone');
    quantityCtrl.text = v('quantity').isEmpty ? '1' : v('quantity');
    partNumberCtrl.text = v('partNumber');
  }

  Future<void> fetchDynamicCategories() async {
    try {
      final dioClient = DioClient();
      final response = await dioClient.get(
        ApiEndpoints.categories,
        queryParameters: {'scope': 'requests'},
      );
      if (response.statusCode == 200 && response.data is List) {
        final List<dynamic> list = response.data;
        final names = list
            .map((c) => c is Map ? (c['nameEn'] ?? c['nameAr'] ?? '').toString() : c.toString())
            .where((s) => s.isNotEmpty)
            .toList();
        if (names.isNotEmpty) {
          availableCategories.assignAll(names);
          if (!availableCategories.contains(selectedCategory.value) && availableCategories.isNotEmpty) {
            selectedCategory.value = availableCategories.first;
          }
        }
      }
    } catch (_) {}
  }

  @override
  void onReady() {
    super.onReady();
    if (Get.isRegistered<InAppPopupService>()) {
      InAppPopupService.to.checkAndShowPopup(page: 'create_request');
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
    if (_isDisposed(cityCtrl)) {
      cityCtrl = TextEditingController(text: selectedCity.value)
        ..addListener(() => selectedCity.value = cityCtrl.text);
    }
    if (_isDisposed(addressCtrl)) {
      addressCtrl = TextEditingController(text: detailedAddress.value)
        ..addListener(() => detailedAddress.value = addressCtrl.text);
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
    cityCtrl = TextEditingController(text: selectedCity.value)
      ..addListener(() => selectedCity.value = cityCtrl.text);
    addressCtrl = TextEditingController(text: detailedAddress.value)
      ..addListener(() => detailedAddress.value = addressCtrl.text);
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

  // Step 2 Form validation
  /// First thing still blocking step 2, as a message for the user (null when the form is complete).
  String? get step2Missing {
    final ar = Get.locale?.languageCode == 'ar';
    String need(String fieldAr, String fieldEn) => ar ? 'يرجى إدخال $fieldAr' : 'Please fill in: $fieldEn';
    if (vehicleBrand.value.trim().isEmpty) return need('علامة السيارة التجارية', 'Vehicle brand');
    if (modelName.value.trim().isEmpty) return need('اسم الطراز', 'Model name');
    if (manufactureYear.value.trim().isEmpty) return need('سنة الصنع', 'Manufacture year');
    if (engineSize.value.trim().isEmpty) return need('حجم المحرك', 'Engine size');
    if (selectedCategory.value.isEmpty) return need('قسم القطعة', 'Part category');
    if (partDescription.value.trim().isEmpty) return need('وصف القطعة', 'Part description');
    if (selectedRegion.value.trim().isEmpty) return need('المنطقة', 'Region');
    if (selectedCity.value.trim().isEmpty) return need('المدينة', 'City');
    return PhoneValidator.validate(rxPhoneCode.value, phoneNumber.value);
  }

  bool get isStep2Valid {
    final phoneErr = PhoneValidator.validate(rxPhoneCode.value, phoneNumber.value);
    return vehicleBrand.value.trim().isNotEmpty && 
        modelName.value.trim().isNotEmpty &&
        manufactureYear.value.trim().isNotEmpty &&
        engineSize.value.trim().isNotEmpty &&
        selectedCategory.value.isNotEmpty && 
        partDescription.value.trim().isNotEmpty && 
        selectedRegion.value.trim().isNotEmpty && 
        selectedCity.value.trim().isNotEmpty &&
        phoneErr == null;
  }

  // Navigation logic
  Future<void> nextStep() async {
    if (Get.currentRoute == AppRoutes.createRequestStep1) {
      Get.toNamed(AppRoutes.createRequestStep2);
    } else if (Get.currentRoute == AppRoutes.createRequestStep2) {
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
      Get.toNamed(AppRoutes.createRequestStep3);
    }
  }

  void previousStep() {
    Get.back();
  }

  // Step 1: Piece / Accessory Photo
  void removeAccessoryPhoto() {
    selectedImages.clear();
  }

  Future<void> pickAccessoryPhoto() async {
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
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Step 2: Car / Vehicle Photo
  final List<String> selectedCarImages = <String>[].obs;

  void removeCarPhoto() {
    selectedCarImages.clear();
  }

  Future<void> pickCarPhoto() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (image == null) return;
      selectedCarImages.clear();
      selectedCarImages.add(image.path);
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Smart Search: User attaches product/part photo for visual matching by stores & market rep
  Future<void> pickImageAndScan() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image == null) return;

      selectedImages.clear();
      selectedImages.add(image.path);
      isScanning.value = false;
      aiResults.clear();
      hasAcceptedSuggestions.value = false;
    } catch (e) {
      isScanning.value = false;
      Get.snackbar(
        'error'.tr,
        e.toString(),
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
                        Get.toNamed(AppRoutes.createRequestStep2);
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
      'request_suggestions_applied_desc'.tr,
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
      'request_suggestions_discarded_desc'.tr,
      backgroundColor: Colors.grey.shade800,
      colorText: Colors.white,
    );
  }

  Future<void> submitRequest() async {
    if (isSubmitting.value) return;
    if (partDescription.value.isEmpty) {
      Get.snackbar(
        'required_field_title'.tr,
        'part_description_required_desc'.tr,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isSubmitting.value = true;

    try {
      Get.dialog(
        const LoadingWidget(),
        barrierDismissible: false,
      );

      final apiService = Get.find<RequestApiService>();
      
      String country = selectedCountry.value;
      if (country == 'Other' && manufactureCountryOther.value.isNotEmpty) {
        country = manufactureCountryOther.value;
      }

      // If an accessory/part image is attached (local file), upload it first
      String? uploadedImageUrl;
      if (selectedImages.isNotEmpty) {
        final imgPath = selectedImages.first;
        if (imgPath.startsWith('http') || imgPath.startsWith('/uploads/')) {
          uploadedImageUrl = imgPath;
        } else {
          try {
            final uploadResp = await apiService.uploadImage(imgPath);
            if (uploadResp.data != null && uploadResp.data['url'] != null) {
              uploadedImageUrl = uploadResp.data['url'].toString();
            }
          } catch (e) {
            print('Request image upload error: $e');
          }
        }
      }

      // If a car image is attached (local file), upload it
      String? uploadedCarImageUrl;
      if (selectedCarImages.isNotEmpty) {
        final imgPath = selectedCarImages.first;
        if (imgPath.startsWith('http') || imgPath.startsWith('/uploads/')) {
          uploadedCarImageUrl = imgPath;
        } else {
          try {
            final uploadResp = await apiService.uploadImage(imgPath);
            if (uploadResp.data != null && uploadResp.data['url'] != null) {
              uploadedCarImageUrl = uploadResp.data['url'].toString();
            }
          } catch (e) {
            print('Car image upload error: $e');
          }
        }
      }

      final requestData = {
        'vehicleType': selectedVehicleType.value,
        'manufactureCountry': country,
        'brandOriginCountry': brandOriginCountry.value,
        'vehicleYear': manufactureYear.value,
        'vehicleBrand': vehicleBrand.value,
        'vehicleModel': modelName.value,
        'vehicleEngine': engineSize.value,
        'fuelType': selectedFuelType.value,
        'category': selectedCategory.value,
        'description': partDescription.value,
        'region': selectedRegion.value,
        'city': selectedCity.value,
        'address': '',
        'imageUrl': uploadedImageUrl ?? uploadedCarImageUrl,
        'vehicleImageUrl': uploadedCarImageUrl,
        'phoneNumber': rxPhoneCode.value + phoneNumber.value.trim(),
        'quantity': (int.tryParse(quantityCtrl.text.trim()) ?? 1).clamp(1, 999),
        if (partNumberCtrl.text.trim().isNotEmpty) 'partNumber': partNumberCtrl.text.trim(),
      };

      await apiService.createRequest(requestData);
      await clearDraft(); // sent: it's no longer a draft
      quantityCtrl.text = '1';
      partNumberCtrl.clear();

      if (Get.isDialogOpen ?? false) Get.back(); // Close loading dialog safely
      isSubmitting.value = false;
      Get.toNamed(AppRoutes.createRequestSuccess);
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back(); // Close loading dialog safely
      isSubmitting.value = false;
      Get.snackbar(
        'error'.tr,
        'request_submit_failed_desc'.tr,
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
