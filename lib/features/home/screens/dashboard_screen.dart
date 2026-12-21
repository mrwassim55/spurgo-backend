import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/dashboard_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import 'customer_dashboard_screen.dart';
import 'supplier_dashboard_screen.dart';
import 'admin_dashboard_screen.dart';
import 'moderator_dashboard_screen.dart';
import 'staff_dashboard_screen.dart';

class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Obx(() {
        final role = authController.currentUser.value?.role;
        if (role == 'admin') {
          return const AdminDashboardScreen();
        } else if (role == 'moderator') {
          return const ModeratorDashboardScreen();
        } else if (role == 'staff') {
          return const StaffDashboardScreen();
        }
        final dashboard = role == 'supplier' ? const SupplierDashboardScreen() : const CustomerDashboardScreen();
        if (!kIsWeb) return dashboard;
        // The browser's Back button returns to the Home tab before it leaves the app.
        return PopScope(
          canPop: controller.currentIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) controller.changeIndex(0);
          },
          child: dashboard,
        );
      }),
    );
  }
}
