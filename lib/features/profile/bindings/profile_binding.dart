import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../services/profile_api_service.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileApiService>(() => ProfileApiService());
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}
