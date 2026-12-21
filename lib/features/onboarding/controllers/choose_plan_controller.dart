import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/config/app_config.dart';
import '../../../routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/services/auth_api_service.dart';
import '../../points/widgets/payment_checkout_dialog.dart';
import '../../../core/services/in_app_popup_service.dart';

/// Customers buy one thing: showing the store behind an offer ('search_normal'; price and text come from the admin).
class ChoosePlanController extends GetxController {
  final isLoading = true.obs;
  final plan = Rx<Map<String, dynamic>>(_defaultPlan);

  @override
  void onInit() {
    super.onInit();
    fetchPlan();
  }

  @override
  void onReady() {
    super.onReady();
    if (Get.isRegistered<InAppPopupService>()) {
      InAppPopupService.to.checkAndShowPopup(page: 'choose_plan');
    }
  }

  String name(bool isArabic) => '${plan.value[isArabic ? 'nameAr' : 'nameEn'] ?? ''}';

  List<String> features(bool isArabic) {
    final raw = plan.value[isArabic ? 'featuresAr' : 'featuresEn'];
    final lines = raw is List ? raw : '${raw ?? ''}'.split('\n');
    return lines.map((e) => '$e'.trim()).where((e) => e.isNotEmpty).toList();
  }

  double get price => (plan.value['price'] as num?)?.toDouble() ?? 10;

  /// "10" rather than "10.0".
  String get priceLabel => price % 1 == 0 ? '${price.toInt()}' : price.toStringAsFixed(1);

  Future<void> fetchPlan() async {
    final result = await Get.find<AuthApiService>().getPaymentPlans();
    final found = (result.data ?? const []).whereType<Map>().where((p) => p['planId'] == 'search_normal').firstOrNull;
    if (found != null) {
      plan.value = {..._defaultPlan, ...Map<String, dynamic>.from(found)..removeWhere((_, v) => v == null)};
    }
    isLoading.value = false;
  }

  Future<void> skip() async {
    try {
      final authController = Get.find<AuthController>();
      await authController.markPlansAsSeen();
    } catch (_) {}
    Get.offAllNamed(AppRoutes.dashboard);
  }

  void openCheckout(BuildContext context) {
    if (!AppConfig.allowInAppCheckout) return;
    PaymentCheckoutDialog.show(
      context,
      planId: 'search_normal',
      planName: name(Get.locale?.languageCode == 'ar'),
      amountLYD: price,
    );
  }

  static const _defaultPlan = <String, dynamic>{
    'planId': 'search_normal',
    'nameEn': 'Normal Search',
    'nameAr': 'البحث العادي',
    'price': 10.0,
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
  };
}
