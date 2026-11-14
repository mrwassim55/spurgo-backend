import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/marketplace_item_model.dart';
import '../services/marketplace_api_service.dart';
import '../../auth/controllers/auth_controller.dart';

class MarketplaceController extends GetxController {
  final MarketplaceApiService _apiService = Get.isRegistered<MarketplaceApiService>()
      ? Get.find<MarketplaceApiService>()
      : Get.put(MarketplaceApiService());

  final RxList<MarketplaceItemModel> items = <MarketplaceItemModel>[].obs;
  final RxList<MarketplaceItemModel> featuredItems = <MarketplaceItemModel>[].obs;
  final RxList<String> categories = <String>['الكل'].obs;
  final RxList<String> makes = <String>['الكل'].obs;

  final RxString selectedCategory = 'الكل'.obs;
  final RxString selectedMake = 'الكل'.obs;
  final RxString selectedCondition = 'all'.obs;
  final RxString searchQuery = ''.obs;

  final RxBool isLoading = false.obs;
  final RxBool isFeaturedLoading = false.obs;
  final RxBool isSubmittingInquiry = false.obs;

  final searchController = TextEditingController();
  Timer? _debounceTimer;

  static const String defaultSupportPhone = '+218910000001';

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    searchController.dispose();
    super.onClose();
  }

  Future<void> loadAll() async {
    await Future.wait([
      fetchFeatured(),
      fetchCategories(),
      fetchMakes(),
      fetchItems(),
    ]);
  }

  Future<void> fetchItems() async {
    try {
      isLoading.value = true;
      final response = await _apiService.getItems(
        search: searchQuery.value,
        make: selectedMake.value,
        category: selectedCategory.value,
        condition: selectedCondition.value,
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        List<dynamic> rawList = [];
        if (data is Map && data['items'] is List) {
          rawList = data['items'];
        } else if (data is List) {
          rawList = data;
        }
        items.assignAll(
          rawList.map((j) => MarketplaceItemModel.fromJson(j as Map<String, dynamic>)).toList(),
        );
      }
    } catch (e) {
      debugPrint('Error fetching marketplace items: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchFeatured() async {
    try {
      isFeaturedLoading.value = true;
      final response = await _apiService.getFeaturedItems();
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> list = response.data is List ? response.data : [];
        featuredItems.assignAll(
          list.map((j) => MarketplaceItemModel.fromJson(j as Map<String, dynamic>)).toList(),
        );
      }
    } catch (e) {
      debugPrint('Error fetching featured items: $e');
    } finally {
      isFeaturedLoading.value = false;
    }
  }

  Future<void> fetchCategories() async {
    try {
      final response = await _apiService.getCategories();
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> list = response.data is List ? response.data : [];
        final parsed = list.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
        categories.assignAll(['الكل', ...parsed]);
      }
    } catch (e) {
      debugPrint('Error fetching categories: $e');
    }
  }

  Future<void> fetchMakes() async {
    try {
      final response = await _apiService.getMakes();
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> list = response.data is List ? response.data : [];
        final parsed = list.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
        makes.assignAll(['الكل', ...parsed]);
      }
    } catch (e) {
      debugPrint('Error fetching makes: $e');
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      fetchItems();
    });
  }

  void selectCategory(String cat) {
    if (selectedCategory.value == cat) return;
    selectedCategory.value = cat;
    fetchItems();
  }

  void selectMake(String make) {
    if (selectedMake.value == make) return;
    selectedMake.value = make;
    fetchItems();
  }

  void selectCondition(String cond) {
    if (selectedCondition.value == cond) return;
    selectedCondition.value = cond;
    fetchItems();
  }

  void clearFilters() {
    searchController.clear();
    searchQuery.value = '';
    selectedCategory.value = 'الكل';
    selectedMake.value = 'الكل';
    selectedCondition.value = 'all';
    fetchItems();
  }

  /// Launch WhatsApp with pre-filled message requesting to buy the item
  Future<void> openWhatsApp(MarketplaceItemModel item) async {
    String phone = item.contactWhatsapp ?? item.contactPhone ?? defaultSupportPhone;
    phone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (!phone.startsWith('218') && phone.length == 9) {
      phone = '218$phone';
    }

    final String title = item.titleAr.isNotEmpty ? item.titleAr : (item.titleEn ?? 'قطعة غيار');
    final String partInfo = item.partNumber != null && item.partNumber!.isNotEmpty
        ? ' (رقم القطعة: ${item.partNumber})'
        : '';
    final String carInfo = item.compatibilityText(true);

    final String message =
        'السلام عليكم سبورجو، أود الاستفسار وشراء هذه القطعة المعروضة في سوق سبورجو:\n\n'
        '• القطعة: $title$partInfo\n'
        '• المركبة المتوافقة: $carInfo\n'
        '• الحالة: ${item.conditionLabel(true)}\n'
        '• السعر: ${item.price.toStringAsFixed(0)} ${item.currency}\n'
        '• المدينة: ${item.city}\n'
        '• رقم المعرف: #${item.id.substring(0, item.id.length > 8 ? 8 : item.id.length)}\n\n'
        'هل القطعة متوفرة حالياً للتسليم أو الشحن؟';

    final Uri url = Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(message)}');
    try {
      final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!launched) {
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint('Could not launch WhatsApp: $e');
      Get.snackbar(
        'تنبيه',
        'تعذر فتح تطبيق واتساب. يمكنك التواصل عبر الهاتف: $phone',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF0F172A),
        colorText: Colors.white,
      );
    }
  }

  /// Direct call to piece supplier / Spurgo desk
  Future<void> callPhone(MarketplaceItemModel item) async {
    final String phone = item.contactPhone ?? item.contactWhatsapp ?? defaultSupportPhone;
    final Uri url = Uri.parse('tel:$phone');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Could not launch dialer: $e');
      Get.snackbar(
        'تنبيه',
        'رقم الهاتف: $phone',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF0F172A),
        colorText: Colors.white,
      );
    }
  }

  /// Submit purchase / reservation inquiry via backend
  Future<bool> submitInquiry({
    required MarketplaceItemModel item,
    required String name,
    required String phone,
    String? city,
    String? notes,
  }) async {
    try {
      isSubmittingInquiry.value = true;
      final response = await _apiService.submitInquiry(
        itemId: item.id,
        customerName: name,
        customerPhone: phone,
        city: city ?? item.city,
        notes: notes,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar(
          'تم إرسال طلب الشراء بنجاح',
          'سيتواصل معك فريق سبورجو فوراً لتأكيد التفاصيل وموعد الاستلام.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFF059669),
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
          icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
        );
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error submitting inquiry: $e');
      Get.snackbar(
        'خطأ',
        'تعذر إرسال الطلب، يرجى التواصل مباشرة عبر واتساب.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
      );
      return false;
    } finally {
      isSubmittingInquiry.value = false;
    }
  }

  /// Helper to get user profile name & phone if logged in
  Map<String, String> getCurrentUserInfo() {
    if (Get.isRegistered<AuthController>()) {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null) {
        return {
          'name': user.fullName,
          'phone': user.phoneNumber ?? user.whatsapp ?? '',
          'city': user.city ?? 'طرابلس',
        };
      }
    }
    return {'name': '', 'phone': '', 'city': 'طرابلس'};
  }
}
