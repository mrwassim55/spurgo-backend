import 'package:get/get.dart';
import '../../auth/services/auth_api_service.dart';
import '../../requests/controllers/requests_controller.dart';

class HomeController extends GetxController {
  final isLoading = false.obs;
  // planId → price for the "choose the right plan" banner (prices are edited in admin).
  final searchPrices = <String, num>{
    'search_normal': 10,
    'search_smart': 20,
  }.obs;

  @override
  void onInit() {
    super.onInit();
    // Ensure requests are loaded as soon as the home screen is first mounted
    _refreshData();
    loadSearchPrices();
  }

  void _refreshData() {
    try {
      final req = Get.find<RequestsController>();
      // Delegate to RequestsController — it handles its own debounce guard
      req.fetchMyRequests();
    } catch (_) {}
  }

  Future<void> loadSearchPrices() async {
    if (!Get.isRegistered<AuthApiService>()) return;
    final r = await Get.find<AuthApiService>().getPaymentPlans();
    for (final p in r.data ?? const []) {
      final id = p is Map ? '${p['planId']}' : '';
      if (id.startsWith('search_') && p['price'] is num) searchPrices[id] = p['price'] as num;
    }
  }
}
