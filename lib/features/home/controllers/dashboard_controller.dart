import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../../core/utils/app_storage.dart';
import '../../../routes/app_routes.dart';
import '../../auth/screens/upload_supplier_documents_screen.dart';
import '../../auth/screens/supplier_pending_approval_screen.dart';
import '../../../core/services/in_app_popup_service.dart';

class DashboardController extends GetxController {
  final _currentIndex = 0.obs;
  int get currentIndex => _currentIndex.value;
  final isFabMenuOpen = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Read initial index if passed as routing argument or parameter
    if (Get.arguments is Map && Get.arguments['initialIndex'] != null) {
      _currentIndex.value = Get.arguments['initialIndex'];
    } else if (Get.parameters['tab'] != null) {
      _currentIndex.value = int.tryParse(Get.parameters['tab']!) ?? 0;
    }
    // Trigger initial tab data load after current build frame!
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final authController = Get.find<AuthController>();
        final user = authController.currentUser.value;
        if (user != null && user.role == 'supplier' && (!user.isApproved || user.verificationStatus != 'approved')) {
          if (user.verificationDocuments.isEmpty) {
            Get.offAll(() => const UploadSupplierDocumentsScreen());
            return;
          } else {
            Get.offAll(() => const SupplierPendingApprovalScreen());
            return;
          }
        }
      } catch (_) {}

      _refreshCurrentTabData(_currentIndex.value);
      _checkAndShowWelcomePopup();
      if (Get.isRegistered<InAppPopupService>()) {
        InAppPopupService.to.checkAndShowPopup(page: 'home');
      }
    });
  }

  void changeIndex(int index) {
    _currentIndex.value = index;
    isFabMenuOpen.value = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshCurrentTabData(index);
    });
  }

  void toggleFabMenu() {
    isFabMenuOpen.value = !isFabMenuOpen.value;
  }

  void _refreshCurrentTabData(int index) {
    try {
      final authController = Get.find<AuthController>();
      final isSupplier = authController.currentUser.value?.role == 'supplier';

      final requestsCtrl = Get.isRegistered<RequestsController>()
          ? Get.find<RequestsController>()
          : Get.put(RequestsController());

      if (isSupplier) {
        if (index == 0) {
          requestsCtrl.fetchAllRequests();
        } else if (index == 1) {
          requestsCtrl.fetchAllRequests();
          if (Get.isRegistered<OffersController>()) {
            Get.find<OffersController>().fetchMyOffers();
          } else {
            Get.put(OffersController());
          }
        }
      } else {
        if (index == 0) {
          requestsCtrl.fetchMyRequests();
        } else if (index == 1) {
          requestsCtrl.fetchMyRequests();
        } else if (index == 2) {
          if (Get.isRegistered<OffersController>()) {
            Get.find<OffersController>().fetchMyOffers();
          } else {
            Get.put(OffersController());
          }
        }
      }
    } catch (e) {
      print('Dashboard refresh error: $e');
    }
  }

  Future<void> _checkAndShowWelcomePopup() async {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;
    
    // Points popup should ONLY ever show for signed-in 'customer' users!
    // Never show for supplier, admin, moderator, staff, or logged-out state (user == null)
    if (user == null || user.role != 'customer') {
      return;
    }
    final hasShown = await AppStorage.getBool('has_shown_points_congrats', defaultValue: false);
    final points = user.points;

    if (!hasShown) {
      await AppStorage.setBool('has_shown_points_congrats', true);
      _showWelcomeDialog(
        title: 'welcome_spurgo_title'.tr,
        subtitle: 'welcome_spurgo_subtitle'.tr,
        buttonText: 'awesome'.tr,
        showBuyPoints: points == 0,
      );
    } else {
      _showWelcomeDialog(
        title: 'welcome_back_dialog_title'.tr,
        subtitle: 'welcome_back_dialog_subtitle'.trParams({'points': points.toString()}),
        buttonText: 'continue_btn'.tr,
        showBuyPoints: points == 0,
      );
    }
  }

  void _showWelcomeDialog({
    required String title,
    required String subtitle,
    required String buttonText,
    bool showBuyPoints = false,
  }) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 18,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon Badge
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7A00).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.stars_rounded,
                  color: Color(0xFFFF7A00),
                  size: 38,
                ),
              ),
              const SizedBox(height: 16),
              // Title
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              // Message
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFFF7A00),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'welcome_desc'.tr,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  color: const Color(0xFF64748B),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 18),
              
              if (showBuyPoints) ...[
                // Primary Buy More Points CTA
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      Get.toNamed(AppRoutes.choosePlan);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A00),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      'buy_more_points'.tr,
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Secondary Cancel/Continue TextButton
                TextButton(
                  onPressed: () {
                    Get.back();
                    _checkLocationAndShowPopup();
                  },
                  child: Text(
                    buttonText,
                    style: GoogleFonts.cairo(
                      color: const Color(0xFF64748B),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ] else
                // Standard Single Action Button
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      _checkLocationAndShowPopup();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A00),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      buttonText,
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  void _checkLocationAndShowPopup() {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser.value;
    if (user == null) return;

    // Only prompt customers and suppliers
    if (user.role != 'customer' && user.role != 'supplier') return;

    // Location is missing if address, city, or region is missing
    final cityEmpty = user.city == null || user.city!.trim().isEmpty;
    final regionEmpty = user.region == null || user.region!.trim().isEmpty;

    if (cityEmpty || regionEmpty) {
      _showLocationReminderDialog();
    }
  }

  void _showLocationReminderDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon Badge
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFFEDD5), width: 1.2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.location_on_rounded,
                    color: Color(0xFFFF7A00),
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Title
              Text(
                'set_your_location_title'.tr,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              // Missing Info Tag
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFFFEDD5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: Color(0xFFFF7A00),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'location_details_missing'.tr,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFC2410C),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Description
              Text(
                'location_reminder_desc'.tr,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  color: const Color(0xFF64748B),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              
              // Primary Action Button (CTA)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Get.back(); // Dismiss dialog
                    Get.toNamed(AppRoutes.editProfile);
                  },
                  icon: const Icon(Icons.near_me_rounded, size: 18),
                  label: Text(
                    'set_address_btn'.tr,
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A00),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Secondary "Later" Button with a little bit gray background
              SizedBox(
                width: double.infinity,
                height: 44,
                child: TextButton(
                  onPressed: () => Get.back(),
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFF1F5F9),
                    foregroundColor: const Color(0xFF475569),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.0),
                    ),
                  ),
                  child: Text(
                    'later_btn'.tr,
                    style: GoogleFonts.cairo(
                      color: const Color(0xFF475569),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }
}
