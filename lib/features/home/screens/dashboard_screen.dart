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
        } else if (role == 'supplier') {
          return const SupplierDashboardScreen();
        } else {
          return const CustomerDashboardScreen();
        }
      }),
    );
  }
}
