import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';
import '../../../core/utils/app_storage.dart';

class OnboardingController extends GetxController {
  late final PageController pageController;
  final currentPage = 0.obs;
  final totalPages = 4;
  final selectedRole = 'customer'.obs; // 'customer' or 'supplier'

  @override
  void onInit() {
    super.onInit();
    // Role selection is now the first (rightmost in RTL) screen at index 0.
    currentPage.value = 0;
    pageController = PageController(initialPage: 0);
  }

  void selectRole(String role) {
    selectedRole.value = role;
  }

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void next() async {
    if (currentPage.value < totalPages - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      await AppStorage.setBool('onboarding_completed', true);
      // Final page navigation based on selected profile
      if (selectedRole.value == 'customer') {
        Get.toNamed(AppRoutes.registerCustomer);
      } else {
        Get.toNamed(AppRoutes.registerSupplier);
      }
    }
  }

  void previous() => pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );

  void skip() async {
    await AppStorage.setBool('onboarding_completed', true);
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
