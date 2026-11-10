import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../auth/controllers/auth_controller.dart';
import 'customer_menu_screen.dart';
import 'supplier_menu_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Obx(() {
      final isSupplier = authController.currentUser.value?.role == 'supplier';
      if (isSupplier) {
        return const SupplierMenuScreen();
      } else {
        return const CustomerMenuScreen();
      }
    });
  }
}
