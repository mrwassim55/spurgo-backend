import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/marketplace_item_model.dart';
import '../models/category_model.dart';
import '../services/marketplace_api_service.dart';
import '../../auth/controllers/auth_controller.dart';

class MarketplaceController extends GetxController {
  final MarketplaceApiService _apiService =
      Get.isRegistered<MarketplaceApiService>()
          ? Get.find<MarketplaceApiService>()
          : Get.put(MarketplaceApiService());

  final RxList<MarketplaceItemModel> items = <MarketplaceItemModel>[].obs;
  final RxList<MarketplaceItemModel> featuredItems =
      <MarketplaceItemModel>[].obs;
  final RxList<CategoryModel> categoryModels = <CategoryModel>[].obs;
  final RxList<String> categories = <String>['الكل'].obs;
  final RxList<String> makes = <String>['الكل'].obs;
  final RxList<String> availableCities = <String>[].obs;

  final RxString selectedCategory = 'الكل'.obs;
  final RxString selectedMake = 'الكل'.obs;
  final RxString selectedCondition = 'all'.obs;
  final RxString selectedSort = 'default'.obs; // default | price_asc | price_desc | discount | newest
  final RxString selectedCity = 'الكل'.obs;
  final RxBool discountOnly = false.obs;
  final RxnDouble minPrice = RxnDouble();
  final RxnDouble maxPrice = RxnDouble();

  final RxString searchQuery = ''.obs;
  final RxBool isGridView = true.obs;

  final RxBool isLoading = true.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isFeaturedLoading = false.obs;
  final RxBool isSubmittingInquiry = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  final searchController = TextEditingController();
  Timer? _debounceTimer;
  int _fetchSeq = 0;
  bool _hasLoadedServerOnce = false;

  static const String defaultSupportPhone = '+218910000001';

  int get activeFilterCount {
    var count = 0;
    if (selectedCondition.value != 'all') count++;
    if (selectedMake.value != 'الكل') count++;
    if (selectedSort.value != 'default') count++;
    if (selectedCity.value != 'الكل') count++;
    if (discountOnly.value) count++;
    if (minPrice.value != null || maxPrice.value != null) count++;
    return count;
  }

  bool get hasActiveFilters =>
      selectedCategory.value != 'الكل' ||
      searchQuery.value.trim().isNotEmpty ||
      activeFilterCount > 0;

  /// Items after applying instant client-side filters (city, discount, price range, sort)
  List<MarketplaceItemModel> get visibleItems =>
      filterClientSide(items.toList());

  List<MarketplaceItemModel> filterClientSide(
    List<MarketplaceItemModel> source, {
    String? sortOverride,
    String? cityOverride,
    bool? discountOnlyOverride,
    double? minPriceOverride,
    double? maxPriceOverride,
    bool useOverridePrices = false,
  }) {
    final city = cityOverride ?? selectedCity.value;
    final discOnly = discountOnlyOverride ?? discountOnly.value;
    final minP = useOverridePrices ? minPriceOverride : minPrice.value;
    final maxP = useOverridePrices ? maxPriceOverride : maxPrice.value;
    final sort = sortOverride ?? selectedSort.value;

    final filtered = source.where((item) {
      if (city != 'الكل' && city.isNotEmpty) {
        if (item.city.trim().toLowerCase() != city.trim().toLowerCase()) {
          return false;
        }
      }
      if (discOnly && !item.hasDiscount) return false;
      if (minP != null && item.price < minP) return false;
      if (maxP != null && item.price > maxP) return false;
      return true;
    }).toList();

    switch (sort) {
      case 'price_asc':
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'discount':
        filtered.sort((a, b) {
          final cmp = b.discountPercentage.compareTo(a.discountPercentage);
          return cmp != 0 ? cmp : a.price.compareTo(b.price);
        });
        break;
      case 'newest':
        filtered.sort((a, b) {
          final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });
        break;
      default:
        break;
    }

    return filtered;
  }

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

  Future<void> loadAll({bool isManualRefresh = false}) async {
    if (isManualRefresh) isRefreshing.value = true;
    try {
      await Future.wait([
        fetchFeatured(),
        fetchCategories(),
        fetchMakes(),
        fetchItems(),
      ]);
    } finally {
      if (isManualRefresh) isRefreshing.value = false;
    }
  }

  void _extractCitiesFrom(List<MarketplaceItemModel> list) {
    final citySet = <String>{...availableCities};
    for (final item in list) {
      final c = item.city.trim();
      if (c.isNotEmpty) citySet.add(c);
    }
    final sorted = citySet.toList()..sort();
    availableCities.assignAll(sorted);
  }

  Future<void> fetchItems() async {
    final int seq = ++_fetchSeq;
    try {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';

      final response = await _apiService.getItems(
        search: searchQuery.value,
        make: selectedMake.value,
        category: selectedCategory.value,
        condition: selectedCondition.value,
      );

      // Discard stale out-of-order response
      if (seq != _fetchSeq) return;

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        List<dynamic> rawList = [];
        if (data is Map && data['items'] is List) {
          rawList = data['items'] as List<dynamic>;
        } else if (data is List) {
          rawList = data;
        }

        final parsed = <MarketplaceItemModel>[];
        for (final entry in rawList) {
          if (entry is Map) {
            try {
              parsed.add(
                MarketplaceItemModel.fromJson(
                  Map<String, dynamic>.from(entry),
                ),
              );
            } catch (e) {
              debugPrint('Skipping malformed marketplace item: $e');
            }
          }
        }

        _hasLoadedServerOnce = true;
        items.assignAll(parsed);
        _extractCitiesFrom(parsed);
      } else {
        hasError.value = true;
        errorMessage.value = 'تعذر تحميل القطع من الخادم';
      }
    } catch (e) {
      if (seq != _fetchSeq) return;
      debugPrint('Error fetching marketplace items: $e');
      hasError.value = true;
      errorMessage.value = _hasLoadedServerOnce
          ? 'تعذر تحديث القائمة، يرجى التحقق من الاتصال بالإنترنت'
          : 'تعذر الاتصال بالخادم، يرجى المحاولة مرة أخرى';
    } finally {
      if (seq == _fetchSeq) {
        isLoading.value = false;
      }
    }
  }

  Future<void> fetchFeatured() async {
    try {
      isFeaturedLoading.value = true;
      final response = await _apiService.getFeaturedItems();
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> list = response.data is List ? response.data : [];
        final parsed = <MarketplaceItemModel>[];
        for (final entry in list) {
          if (entry is Map) {
            try {
              parsed.add(
                MarketplaceItemModel.fromJson(
                  Map<String, dynamic>.from(entry),
                ),
              );
            } catch (_) {}
          }
        }
        featuredItems.assignAll(parsed);
        _extractCitiesFrom(parsed);
      }
    } catch (e) {
      debugPrint('Error fetching featured items: $e');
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
              if (cat.nameAr.trim().isNotEmpty) names.add(cat.nameAr.trim());
            } else if (item is Map) {
              final cat =
                  CategoryModel.fromJson(Map<String, dynamic>.from(item));
              models.add(cat);
              if (cat.nameAr.trim().isNotEmpty) names.add(cat.nameAr.trim());
            } else if (item is String && item.trim().isNotEmpty) {
              names.add(item.trim());
            }
          }
          if (models.isNotEmpty) {
            categoryModels.assignAll(models);
          }
          if (names.isNotEmpty) {
            final deduped = <String>{...names}.toList();
            if (!deduped.contains('الزيوت')) {
              deduped.insert(deduped.length > 1 ? 1 : 0, 'الزيوت');
            }
            categories.assignAll(['الكل', ...deduped]);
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
        final parsed = list
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty && e != 'الكل')
            .toSet()
            .toList();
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
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      fetchItems();
    });
  }

  void selectCategory(String cat) {
    if (selectedCategory.value == cat) return;
    _debounceTimer?.cancel();
    selectedCategory.value = cat;
    fetchItems();
  }

  void selectMake(String make) {
    if (selectedMake.value == make) return;
    _debounceTimer?.cancel();
    selectedMake.value = make;
    fetchItems();
  }

  void selectCondition(String cond) {
    if (selectedCondition.value == cond) return;
    _debounceTimer?.cancel();
    selectedCondition.value = cond;
    fetchItems();
  }

  void selectSort(String sort) {
    selectedSort.value = sort;
  }

  void selectCity(String city) {
    selectedCity.value = city;
  }

  void toggleDiscountOnly() {
    discountOnly.value = !discountOnly.value;
  }

  void clearPriceRange() {
    minPrice.value = null;
    maxPrice.value = null;
  }

  /// Apply all advanced filter sheet choices in a single batch (at most 1 API call)
  void applyFilters({
    required String sort,
    required String condition,
    required String make,
    required String city,
    required bool onlyDiscounted,
    double? min,
    double? max,
  }) {
    final bool needsRefetch =
        selectedCondition.value != condition || selectedMake.value != make;

    selectedSort.value = sort;
    selectedCondition.value = condition;
    selectedMake.value = make;
    selectedCity.value = city;
    discountOnly.value = onlyDiscounted;
    minPrice.value = min;
    maxPrice.value = max;

    if (needsRefetch) {
      _debounceTimer?.cancel();
      fetchItems();
    }
  }

  void toggleView() {
    isGridView.value = !isGridView.value;
  }

  void clearFilters() {
    _debounceTimer?.cancel();
    final bool needsRefetch = searchQuery.value.isNotEmpty ||
        selectedCategory.value != 'الكل' ||
        selectedMake.value != 'الكل' ||
        selectedCondition.value != 'all';

    searchController.clear();
    searchQuery.value = '';
    selectedCategory.value = 'الكل';
    selectedMake.value = 'الكل';
    selectedCondition.value = 'all';
    selectedSort.value = 'default';
    selectedCity.value = 'الكل';
    discountOnly.value = false;
    minPrice.value = null;
    maxPrice.value = null;

    if (needsRefetch || items.isEmpty) {
      fetchItems();
    }
  }

  /// Launch WhatsApp with pre-filled message requesting to buy the item
  Future<void> openWhatsApp(MarketplaceItemModel item) async {
    String phone =
        item.contactWhatsapp ?? item.contactPhone ?? defaultSupportPhone;
    phone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (!phone.startsWith('218') && phone.length == 9) {
      phone = '218$phone';
    }

    final String title =
        item.titleAr.isNotEmpty ? item.titleAr : (item.titleEn ?? 'قطعة غيار');
    final String partInfo =
        item.partNumber != null && item.partNumber!.isNotEmpty
            ? ' (رقم القطعة: ${item.partNumber})'
            : '';
    final String carInfo = item.compatibilityText(true);
    final String shortId =
        item.id.length > 8 ? item.id.substring(0, 8) : item.id;

    final String message =
        'السلام عليكم سبورجو، أود الاستفسار وشراء هذه القطعة المعروضة في سوق سبورجو:\n\n'
        '• القطعة: $title$partInfo\n'
        '• المركبة المتوافقة: $carInfo\n'
        '• الحالة: ${item.conditionLabel(true)}\n'
        '• السعر: ${item.price.toStringAsFixed(0)} ${item.displayCurrency(true)}\n'
        '• المدينة: ${item.city}\n'
        '• رقم المعرف: #$shortId\n\n'
        'هل القطعة متوفرة حالياً للتسليم أو الشحن؟';

    final Uri url =
        Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(message)}');
    try {
      final launched =
          await launchUrl(url, mode: LaunchMode.externalApplication);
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
    final String phone =
        item.contactPhone ?? item.contactWhatsapp ?? defaultSupportPhone;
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
