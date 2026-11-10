import 'package:get/get.dart';
import '../../requests/controllers/requests_controller.dart';

class HomeController extends GetxController {
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Ensure requests are loaded as soon as the home screen is first mounted
    _refreshData();
  }

  void _refreshData() {
    try {
      final req = Get.find<RequestsController>();
      // Delegate to RequestsController — it handles its own debounce guard
      req.fetchMyRequests();
    } catch (_) {}
  }
}
