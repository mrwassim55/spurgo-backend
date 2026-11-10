import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../services/auth_api_service.dart';

/// Registers auth dependencies for any route that needs them.
/// GetX disposes these automatically when the route is removed.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    // Service first — controller depends on it
    Get.lazyPut<AuthApiService>(() => AuthApiService());
    Get.lazyPut<AuthController>(() => AuthController());
  }
}
