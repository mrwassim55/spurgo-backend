import 'package:get/get.dart';
import '../controllers/listings_controller.dart';
import '../services/listings_api_service.dart';

/// Registers listings dependencies for any route that needs them.
class ListingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ListingsApiService>(() => ListingsApiService());
    Get.lazyPut<ListingsController>(() => ListingsController());
  }
}
