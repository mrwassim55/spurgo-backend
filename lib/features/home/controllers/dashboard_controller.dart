import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../requests/controllers/requests_controller.dart';
import '../../offers/controllers/offers_controller.dart';
import '../../../core/utils/app_storage.dart';
import '../../../routes/app_routes.dart';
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
      _refreshCurrentTabData(_currentIndex.value);
      _remindAboutLocation();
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
        if (index == 0 || index == 1) {
          requestsCtrl.fetchAllRequests();
          if (Get.isRegistered<OffersController>()) {
            Get.find<OffersController>().fetchMyOffers();
          } else {
            Get.put(OffersController());
          }
        }
      } else {
        // Customer tabs: 0 home · 1 market · 2 offers · 3 my requests
        if (index == 0) {
          requestsCtrl.fetchMyRequests();
        } else if (index == 2 || index == 3) {
          // Offers on my requests (also reloads the requests themselves)
          if (Get.isRegistered<OffersController>()) {
            Get.find<OffersController>().fetchOffersForCustomerRequests();
          } else {
            Get.put(OffersController());
          }
        }
      }
    } catch (e) {
      print('Dashboard refresh error: $e');
    }
  }

  /// Asks customers for a missing location. In the browser only once: a refresh would bring it back every time.
  Future<void> _remindAboutLocation() async {
    if (Get.find<AuthController>().currentUser.value?.role != 'customer') return;
    const key = 'has_shown_points_congrats'; // old name, kept so nobody is asked again after updating
    final asked = await AppStorage.getBool(key, defaultValue: false);
    if (asked && kIsWeb) return;
    await AppStorage.setBool(key, true);
    _checkLocationAndShowPopup();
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
