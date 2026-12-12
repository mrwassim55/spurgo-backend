import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/network/api_result.dart';
import '../../../routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/services/auth_api_service.dart';
import '../../points/widgets/payment_checkout_dialog.dart';
import '../../../core/services/in_app_popup_service.dart';

class ChoosePlanController extends GetxController {
  final isLoading = true.obs;
  final errorMessage = RxnString();
  final isYearly = false.obs;
  final plans = <Map<String, dynamic>>[].obs;
  final selectedPlanId = 'search_normal'.obs; // Default selected plan
  final selectedCategory = 'search'.obs; // 'search' or 'points'

  @override
  void onInit() {
    super.onInit();
    final preselect = Get.arguments is Map ? Get.arguments['planId'] : null;
    if (preselect is String) {
      selectedPlanId.value = preselect;
      selectedCategory.value = preselect.startsWith('search_') ? 'search' : 'points';
    }
    fetchPlans();
  }

  @override
  void onReady() {
    super.onReady();
    if (Get.isRegistered<InAppPopupService>()) {
      InAppPopupService.to.checkAndShowPopup(page: 'choose_plan');
    }
  }

  void setCategory(String category) {
    selectedCategory.value = category;
    if (category == 'search' && !selectedPlanId.value.startsWith('search_')) {
      selectedPlanId.value = 'search_normal';
    } else if (category == 'points' && selectedPlanId.value.startsWith('search_')) {
      selectedPlanId.value = 'pro';
    }
  }

  List<Map<String, dynamic>> get currentCategoryPlans {
    if (selectedCategory.value == 'search') {
      return plans
          .where((p) =>
              (p['planId'] ?? '').toString().startsWith('search_') &&
              (p['planId'] ?? '').toString() != 'search_smart')
          .toList();
    } else {
      return plans.where((p) => !(p['planId'] ?? '').toString().startsWith('search_')).toList();
    }
  }

  List<Map<String, dynamic>> get searchPlans {
    return plans
        .where((p) =>
            (p['planId'] ?? '').toString().startsWith('search_') &&
            (p['planId'] ?? '').toString() != 'search_smart')
        .toList();
  }

  List<Map<String, dynamic>> get pointsPlans {
    return plans.where((p) => !(p['planId'] ?? '').toString().startsWith('search_')).toList();
  }

  Map<String, dynamic>? get normalSearchPlan {
    for (final p in plans) {
      if ((p['planId'] ?? '').toString() == 'search_normal') return p;
    }
    for (final p in plans) {
      if ((p['planId'] ?? '').toString().startsWith('search_')) return p;
    }
    return null;
  }

  Map<String, dynamic>? get smartSearchPlan {
    for (final p in plans) {
      if ((p['planId'] ?? '').toString() == 'search_smart') return p;
    }
    Map<String, dynamic>? last;
    for (final p in plans) {
      if ((p['planId'] ?? '').toString().startsWith('search_')) last = p;
    }
    return last;
  }

  static List<String> parseFeatures(dynamic raw) {
    if (raw == null) return [];
    if (raw is List) {
      return raw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
    }
    if (raw is String) {
      return raw.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }
    return [];
  }

  List<String> getPlanFeatures(Map<String, dynamic>? plan, bool isArabic) {
    if (plan == null) return [];
    final ar = parseFeatures(plan['featuresAr']);
    final en = parseFeatures(plan['featuresEn']);
    if (isArabic) {
      return ar.isNotEmpty ? ar : en;
    } else {
      return en.isNotEmpty ? en : ar;
    }
  }

  Future<void> fetchPlans() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final AuthApiService authApiService = Get.find<AuthApiService>();
      final ApiResult<List<dynamic>> result = await authApiService.getPaymentPlans();

      final defaultPlans = _getDefaultPlans();
      if (result.isSuccess && result.data != null && result.data!.isNotEmpty) {
        final serverPlans = result.data!.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        
        final Map<String, Map<String, dynamic>> planMap = {};
        for (final def in defaultPlans) {
          planMap[def['planId'].toString()] = Map<String, dynamic>.from(def);
        }

        for (final sp in serverPlans) {
          final pid = (sp['planId'] ?? '').toString();
          if (pid.isEmpty) continue;

          final curr = (sp['currency'] ?? '').toString();
          final rawPrice = (sp['price'] is num) ? (sp['price'] as num).toDouble() : 0.0;
          if (curr == 'USD' || rawPrice == 9.99 || rawPrice == 19.99 || rawPrice == 39.99) {
            continue;
          }

          final base = planMap[pid] ?? {};
          final double price = (sp['price'] is num) ? (sp['price'] as num).toDouble() : ((base['price'] as num?)?.toDouble() ?? 10.0);
          final int points = (sp['points'] is num) ? (sp['points'] as num).toInt() : ((base['points'] as num?)?.toInt() ?? 0);
          final List<String> fAr = parseFeatures(sp['featuresAr']);
          final List<String> fEn = parseFeatures(sp['featuresEn']);

          planMap[pid] = {
            ...base,
            ...sp,
            'price': price,
            'points': points,
            'featuresAr': fAr.isNotEmpty ? fAr : (base['featuresAr'] ?? <String>[]),
            'featuresEn': fEn.isNotEmpty ? fEn : (base['featuresEn'] ?? <String>[]),
          };
        }

        final orderedKeys = ['search_normal', 'search_smart', 'basic', 'pro', 'elite'];
        final List<Map<String, dynamic>> resolved = [];
        for (final k in orderedKeys) {
          if (planMap.containsKey(k)) resolved.add(planMap[k]!);
        }
        for (final entry in planMap.entries) {
          if (!orderedKeys.contains(entry.key)) resolved.add(entry.value);
        }

        plans.value = resolved;
      } else {
        plans.value = defaultPlans;
      }
    } catch (e) {
      plans.value = _getDefaultPlans();
    } finally {
      isLoading.value = false;
    }
  }

  void toggleBillingCycle(bool value) {
    isYearly.value = value;
  }

  void selectPlanId(String planId) {
    selectedPlanId.value = planId;
    if (planId.startsWith('search_')) {
      selectedCategory.value = 'search';
    } else {
      selectedCategory.value = 'points';
    }
  }

  void openMissingPartRequest() {
    Get.toNamed(AppRoutes.createRequestStep1);
  }

  Future<void> skip() async {
    try {
      final authController = Get.find<AuthController>();
      await authController.markPlansAsSeen();
    } catch (_) {}
    Get.offAllNamed(AppRoutes.dashboard);
  }

  void openCheckout(BuildContext context, Map<String, dynamic> plan) {
    final planId = (plan['planId'] ?? 'search_normal').toString();
    final isArabic = Get.locale?.languageCode == 'ar';
    final name = isArabic
        ? (plan['nameAr'] ?? plan['nameEn'] ?? 'search_normal'.tr).toString()
        : (plan['nameEn'] ?? 'search_normal'.tr).toString();

    double basePrice = (plan['price'] is num) ? (plan['price'] as num).toDouble() : 10.0;
    final int points = (plan['points'] is num) ? (plan['points'] as num).toInt() : 0;

    PaymentCheckoutDialog.show(
      context,
      planId: planId,
      planName: name,
      amountLYD: basePrice,
      points: points,
    );
  }

  List<Map<String, dynamic>> _getDefaultPlans() {
    return [
      {
        'planId': 'search_normal',
        'nameEn': 'Normal Search',
        'nameAr': 'البحث العادي',
        'price': 10.0,
        'currency': 'LYD',
        'points': 0,
        'isPopular': false,
        'tagEn': 'STANDARD',
        'tagAr': 'الأساسي',
        'featuresEn': [
          'Unlock the store details of one offer',
          'Search direct marketplace listings',
          'Suitable for common and readily available parts',
        ],
        'featuresAr': [
          'إظهار بيانات المتجر والتواصل المباشر لعرض واحد',
          'البحث في العروض المباشرة والمخزون المتاح',
          'مناسب للقطع الشائعة والمتوفرة بكثرة في السوق',
        ],
      },
      {
        'planId': 'search_smart',
        'nameEn': 'Smart Search',
        'nameAr': 'البحث الذكي',
        'price': 20.0,
        'currency': 'LYD',
        'points': 0,
        'isPopular': true,
        'tagEn': 'RECOMMENDED',
        'tagAr': 'الأكثر طلباً',
        'featuresEn': [
          'Unlock the store details of one offer',
          'Advanced compatibility matching across store network',
          'Priority store alerts and fast response',
          'Ideal for rare or specific parts',
        ],
        'featuresAr': [
          'إظهار بيانات المتجر والتواصل المباشر لعرض واحد',
          'مطابقة ذكية متقدمة مع شبكة المتاجر وتدقيق التوافق',
          'أولوية إرسال وتنبيه المتاجر وسرعة الردود',
          'مناسب للقطع النادرة التي تتطلب دقة عالية',
        ],
      },
      {
        'planId': 'basic',
        'nameEn': '50 Points Package',
        'nameAr': 'باقة 50 نقطة',
        'price': 25.0,
        'currency': 'LYD',
        'points': 50,
        'isPopular': false,
        'tagEn': 'POINTS',
        'tagAr': 'نقاط إضافية',
        'featuresEn': [
          '50 instant reward points added to wallet',
          'Enables unlocking 2 store contacts',
          'Valid for all services with no expiry',
        ],
        'featuresAr': [
          'إضافة 50 نقطة فورية لرصيد المحفظة',
          'تتيح فتح بيانات التواصل لمتجرين إضافيين',
          'صالحة لجميع الخدمات وبدون تاريخ انتهاء',
        ],
      },
      {
        'planId': 'pro',
        'nameEn': '120 Points Package',
        'nameAr': 'باقة 120 نقطة',
        'price': 50.0,
        'currency': 'LYD',
        'points': 120,
        'isPopular': false,
        'tagEn': 'VALUE PACK',
        'tagAr': 'توفير أكبر',
        'featuresEn': [
          '120 points added (includes 20 bonus points)',
          'Enables unlocking 5 store contacts',
          'Priority support and store alerts',
        ],
        'featuresAr': [
          'إضافة 120 نقطة (شاملة 20 نقطة مكافأة)',
          'تتيح فتح بيانات التواصل لـ 5 متاجر',
          'أولوية الدعم الفني وتنبيهات المتاجر',
        ],
      },
      {
        'planId': 'elite',
        'nameEn': '300 Points Package',
        'nameAr': 'باقة 300 نقطة',
        'price': 100.0,
        'currency': 'LYD',
        'points': 300,
        'isPopular': false,
        'tagEn': 'MAX POINTS',
        'tagAr': 'أعلى رصيد',
        'featuresEn': [
          '300 points added (includes 50 bonus points)',
          'Enables unlocking 12 store contacts',
          'Best value for businesses and workshops',
        ],
        'featuresAr': [
          'إضافة 300 نقطة (شاملة 50 نقطة مكافأة)',
          'تتيح فتح بيانات التواصل لـ 12 متجراً',
          'أفضل قيمة للورش والمستخدمين المتكررين',
        ],
      },
    ];
  }
}
