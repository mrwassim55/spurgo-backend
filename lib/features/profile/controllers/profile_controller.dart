import 'package:get/get.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../auth/models/user_model.dart';
import '../../auth/services/auth_api_service.dart';
import '../services/profile_api_service.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/services/in_app_popup_service.dart';

class ProfileController extends GetxController {
  final ProfileApiService _profileService = Get.find<ProfileApiService>();
  final AuthController _authController = Get.find<AuthController>();

  RxBool get isLoading => _authController.isLoading;
  Rxn<UserModel> get currentUser => _authController.currentUser;

  @override
  void onReady() {
    super.onReady();
    if (Get.isRegistered<InAppPopupService>()) {
      InAppPopupService.to.checkAndShowPopup(page: 'profile');
    }
  }

  Future<void> logout() => _authController.logout();

  Future<void> deleteAccount() async {
    final res = await Get.find<AuthApiService>().deleteAccount();
    if (!res.isSuccess) return AppSnackbar.error(res.error ?? 'Error');
    await _authController.logout();
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    _authController.isLoading.value = true;
    final result = await _profileService.updateProfile(data);
    _authController.isLoading.value = false;

    if (result.isSuccess) {
      _authController.currentUser.value = UserModel.fromJson(result.data!);
      AppSnackbar.success('Profile updated successfully!');
      return true;
    } else {
      AppSnackbar.error(result.error!);
      return false;
    }
  }

  Future<String?> uploadAvatar(String filePath) async {
    _authController.isLoading.value = true;
    final result = await _profileService.uploadImage(filePath);
    _authController.isLoading.value = false;

    if (result.isSuccess) {
      return result.data!['url'];
    } else {
      AppSnackbar.error('Failed to upload avatar: ${result.error}');
      return null;
    }
  }
}
