import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/marketplace_item_model.dart';
import '../models/category_model.dart';
import '../services/marketplace_api_service.dart';
import '../../auth/controllers/auth_controller.dart';

class MarketplaceController extends GetxController {
  final MarketplaceApiService _apiService = Get.isRegistered<MarketplaceApiService>()
      ? Get.find<MarketplaceApiService>()
      : Get.put(MarketplaceApiService());

  final RxList<MarketplaceItemModel> items = <MarketplaceItemModel>[].obs;
  final RxList<MarketplaceItemModel> featuredItems = <MarketplaceItemModel>[].obs;
  final RxList<CategoryModel> categoryModels = <CategoryModel>[].obs;
  final RxList<String> categories = <String>['الكل'].obs;
  final RxList<String> makes = <String>['الكل'].obs;

  final RxString selectedCategory = 'الكل'.obs;
  final RxString selectedMake = 'الكل'.obs;
  final RxString selectedCondition = 'all'.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isGridView = true.obs;

  final RxBool isLoading = false.obs;
  final RxBool isFeaturedLoading = false.obs;
  final RxBool isSubmittingInquiry = false.obs;

  final searchController = TextEditingController();
  Timer? _debounceTimer;

  static const String defaultSupportPhone = '+218910000001';

  // Fallback initial catalogue for guaranteed offline stability
  static final List<MarketplaceItemModel> _localCatalog = [
    MarketplaceItemModel(
      id: 'sp-001',
      titleAr: 'صدام أمامي أصلي - تويوتا هايلوكس',
      titleEn: 'OEM Front Bumper - Toyota Hilux',
      partNumber: '52119-0KA90',
      make: 'تويوتا',
      model: 'Hilux',
      yearStart: 2016,
      yearEnd: 2023,
      category: 'قطع الهيكل',
      condition: 'oem',
      price: 350.0,
      originalPrice: 420.0,
      currency: 'د.ل',
      stockQuantity: 4,
      isAvailable: true,
      isFeatured: true,
      description: 'صدام أمامي أصلي وكالة فبريكة، غير مرشوش، جاهز للتركيب فوراً مع الضمان والمعاينة.',
      images: [
        'https://images.unsplash.com/photo-1541899481282-d53bffe3c35d?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1533473359331-0135ef1b58bf?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1494976388531-d1058494cdd8?auto=format&fit=crop&w=800&q=80',
      ],
      city: 'طرابلس',
      contactPhone: '+218910000001',
      contactWhatsapp: '+218910000001',
    ),
    MarketplaceItemModel(
      id: 'sp-002',
      titleAr: 'فحمات فرامل أمامية سيراميك - بي إم دبليو الفئة 5',
      titleEn: 'Ceramic Front Brake Pads - BMW 5 Series',
      partNumber: '34116850885',
      make: 'BMW',
      model: '5 Series',
      yearStart: 2017,
      yearEnd: 2022,
      category: 'نظام المكابح',
      condition: 'new',
      price: 180.0,
      originalPrice: 220.0,
      currency: 'د.ل',
      stockQuantity: 6,
      isAvailable: true,
      isFeatured: true,
      description: 'طقم فحمات فرامل أمامية سيراميك ألماني عالية الأداء، لا تصدر صوتاً وتحافظ على أقراص الفرامل.',
      images: [
        'https://images.unsplash.com/photo-1600793575654-910699b5e4d4?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1486006920555-c77dce18193b?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1555353540-64580b51c258?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1517524008697-84bbe3c3fd98?auto=format&fit=crop&w=800&q=80',
      ],
      city: 'بنغازي',
      contactPhone: '+218910000001',
      contactWhatsapp: '+218910000001',
    ),
    MarketplaceItemModel(
      id: 'sp-003',
      titleAr: 'مساعدين خلفي هيدروليك - مرسيدس E-Class',
      titleEn: 'Rear Hydraulic Shock Absorbers - Mercedes E-Class',
      partNumber: 'A2133200100',
      make: 'مرسيدس',
      model: 'E-Class (W213)',
      yearStart: 2016,
      yearEnd: 2021,
      category: 'نظام التعليق',
      condition: 'oem',
      price: 520.0,
      originalPrice: 600.0,
      currency: 'د.ل',
      stockQuantity: 2,
      isAvailable: true,
      isFeatured: true,
      description: 'مساعد خلفي هيدروليك أصلي مرسيدس بحالة ممتازة فحص كامل مع ضمان التركيب والتجربة.',
      images: [
        'https://images.unsplash.com/photo-1517524008697-84bbe3c3fd98?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1618843479313-40f8afb4b4d8?auto=format&fit=crop&w=800&q=80',
      ],
      city: 'طرابلس',
      contactPhone: '+218910000001',
      contactWhatsapp: '+218910000001',
    ),
    MarketplaceItemModel(
      id: 'sp-004',
      titleAr: 'دينامو شحن أصلي - هيونداي توسان / كيا سبورتاج',
      titleEn: 'OEM Alternator - Hyundai Tucson / Kia Sportage',
      partNumber: '37300-2E400',
      make: 'هيونداي',
      model: 'Tucson',
      yearStart: 2016,
      yearEnd: 2022,
      category: 'الكهرباء والإنارة',
      condition: 'new',
      price: 290.0,
      originalPrice: 340.0,
      currency: 'د.ل',
      stockQuantity: 3,
      isAvailable: true,
      isFeatured: false,
      description: 'دينامو شحن أصلي جديد بالكرتونة لمحركات 2.0L و 2.4L كوري وكالة.',
      images: [
        'https://images.unsplash.com/photo-1486006920555-c77dce18193b?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1580273916550-e323be2ae537?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=800&q=80',
      ],
      city: 'مصراتة',
      contactPhone: '+218910000001',
      contactWhatsapp: '+218910000001',
    ),
    MarketplaceItemModel(
      id: 'sp-005',
      titleAr: 'فوانيس ليد أمامية أصلية - نيسان باترول Y62',
      titleEn: 'LED Headlights Pair - Nissan Patrol Y62',
      partNumber: '26010-1LB0A',
      make: 'نيسان',
      model: 'Patrol Y62',
      yearStart: 2015,
      yearEnd: 2021,
      category: 'الكهرباء والإنارة',
      condition: 'used',
      price: 750.0,
      originalPrice: 880.0,
      currency: 'د.ل',
      stockQuantity: 1,
      isAvailable: true,
      isFeatured: true,
      description: 'زوج فوانيس ليد أمامي أصلي مستعمل بحالة الوكالة خالي من أي خدوش أو كسر مع العدسات والقواعد.',
      images: [
        'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1542282088-72c9c27ed0cd?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1511919884226-fd3cad34687c?auto=format&fit=crop&w=800&q=80',
      ],
      city: 'طرابلس',
      contactPhone: '+218910000001',
      contactWhatsapp: '+218910000001',
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    // Pre-populate with initial data for instant snappy display
    _initLocalData();
    loadAll();
  }

  void _initLocalData() {
    categories.assignAll(['الكل', 'قطع المحرك', 'قطع الهيكل', 'نظام المكابح', 'الكهرباء والإنارة', 'نظام التعليق']);
    makes.assignAll(['الكل', 'تويوتا', 'BMW', 'مرسيدس', 'هيونداي', 'نيسان', 'كيا']);
    _applyLocalFilters();
    featuredItems.assignAll(_localCatalog.where((i) => i.isFeatured).toList());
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
        if (rawList.isNotEmpty) {
          items.assignAll(
            rawList.map((j) => MarketplaceItemModel.fromJson(j as Map<String, dynamic>)).toList(),
          );
          return;
        }
      }
      _applyLocalFilters();
    } catch (e) {
      debugPrint('Error fetching marketplace items: $e');
      _applyLocalFilters();
    } finally {
      isLoading.value = false;
    }
  }

  void _applyLocalFilters() {
    var filtered = _localCatalog.where((item) {
      if (searchQuery.value.isNotEmpty) {
        final q = searchQuery.value.toLowerCase().trim();
        final matchTitle = item.titleAr.toLowerCase().contains(q) || (item.titleEn?.toLowerCase().contains(q) ?? false);
        final matchMake = item.make.toLowerCase().contains(q);
        final matchPart = item.partNumber?.toLowerCase().contains(q) ?? false;
        if (!matchTitle && !matchMake && !matchPart) return false;
      }
      if (selectedMake.value != 'الكل' && selectedMake.value.isNotEmpty) {
        if (!item.make.toLowerCase().contains(selectedMake.value.toLowerCase())) return false;
      }
      if (selectedCategory.value != 'الكل' && selectedCategory.value.isNotEmpty) {
        if (item.category != selectedCategory.value) return false;
      }
      if (selectedCondition.value != 'all' && selectedCondition.value.isNotEmpty) {
        if (item.condition.toLowerCase() != selectedCondition.value.toLowerCase()) return false;
      }
      return true;
    }).toList();

    items.assignAll(filtered);
  }

  Future<void> fetchFeatured() async {
    try {
      isFeaturedLoading.value = true;
      final response = await _apiService.getFeaturedItems();
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> list = response.data is List ? response.data : [];
        if (list.isNotEmpty) {
          featuredItems.assignAll(
            list.map((j) => MarketplaceItemModel.fromJson(j as Map<String, dynamic>)).toList(),
          );
          return;
        }
      }
      featuredItems.assignAll(_localCatalog.where((i) => i.isFeatured).toList());
    } catch (e) {
      debugPrint('Error fetching featured items: $e');
      featuredItems.assignAll(_localCatalog.where((i) => i.isFeatured).toList());
    } finally {
      isFeaturedLoading.value = false;
    }
  }

  Future<void> fetchCategories() async {
    try {
      final response = await _apiService.getCategories(scope: 'marketplace');
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> list = response.data is List ? response.data : [];
        if (list.isNotEmpty) {
          final List<CategoryModel> models = [];
          final List<String> names = [];
          for (final item in list) {
            if (item is Map<String, dynamic>) {
              final cat = CategoryModel.fromJson(item);
              models.add(cat);
              names.add(cat.nameAr);
            } else if (item is Map) {
              final cat = CategoryModel.fromJson(Map<String, dynamic>.from(item));
              models.add(cat);
              names.add(cat.nameAr);
            } else if (item is String && item.isNotEmpty) {
              names.add(item);
            }
          }
          if (models.isNotEmpty) {
            categoryModels.assignAll(models);
          }
          if (names.isNotEmpty) {
            categories.assignAll(['الكل', ...names]);
          }
        }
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
        if (parsed.isNotEmpty) {
          makes.assignAll(['الكل', ...parsed]);
        }
      }
    } catch (e) {
      debugPrint('Error fetching makes: $e');
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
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

  void toggleView() {
    isGridView.value = !isGridView.value;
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
