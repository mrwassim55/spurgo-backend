import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/dashboard_controller.dart';
import 'home_screen.dart';
import '../../marketplace/screens/marketplace_screen.dart';
import '../../requests/screens/requests_screen.dart';
import '../../offers/screens/recommended_offers_screen.dart';
import 'customer_menu_screen.dart';
import 'track_screen.dart';
import '../../../routes/app_routes.dart';
import '../../auth/controllers/auth_controller.dart';

class CustomerDashboardScreen extends GetView<DashboardController> {
  const CustomerDashboardScreen({super.key});

  static const List<Widget> _screens = [
    HomeScreen(),
    MarketplaceScreen(),
    RequestsScreen(),
    RecommendedOffersScreen(),
    TrackScreen(),
    CustomerMenuScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Obx(() {
        final currentIndex = controller.currentIndex;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeInOut,
          switchOutCurve: Curves.easeInOut,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          child: KeyedSubtree(
            key: ValueKey<int>(currentIndex),
            child: _screens[currentIndex],
          ),
        );
      }),
      floatingActionButton: Obx(() {
        final authController = Get.find<AuthController>();
        final user = authController.currentUser.value;
        final points = user?.points ?? 0;
        final hasEnough = points >= 10;

        return FloatingActionButton(
          elevation: 0,
          highlightElevation: 0,
          focusElevation: 0,
          hoverElevation: 0,
          disabledElevation: 0,
          onPressed: () => Get.toNamed(AppRoutes.createRequestStep1),
          backgroundColor: const Color(0xFFFF7A00),
          shape: const CircleBorder(),
          child: Icon(
            hasEnough ? Icons.add_rounded : Icons.lock_rounded,
            color: Colors.white,
            size: hasEnough ? 26 : 20,
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        final currentIndex = controller.currentIndex;
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: const Border(
              top: BorderSide(
                color: Color(0xFFE2E8F0),
                width: 1.5,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  _buildNavItem(
                    index: 0,
                    currentIndex: currentIndex,
                    icon: Icons.home_rounded,
                    unselectedIcon: Icons.home_outlined,
                    label: 'bottom_home'.tr,
                  ),
                  _buildNavItem(
                    index: 1,
                    currentIndex: currentIndex,
                    icon: Icons.storefront_rounded,
                    unselectedIcon: Icons.storefront_outlined,
                    label: 'bottom_marketplace'.tr,
                  ),
                  _buildNavItem(
                    index: 2,
                    currentIndex: currentIndex,
                    icon: Icons.build_rounded,
                    unselectedIcon: Icons.build_outlined,
                    label: 'bottom_requests'.tr,
                  ),
                  _buildNavItem(
                    index: 3,
                    currentIndex: currentIndex,
                    icon: Icons.local_offer_rounded,
                    unselectedIcon: Icons.local_offer_outlined,
                    label: 'bottom_offers'.tr,
                  ),
                  _buildNavItem(
                    index: 4,
                    currentIndex: currentIndex,
                    icon: Icons.local_shipping_rounded,
                    unselectedIcon: Icons.local_shipping_outlined,
                    label: 'bottom_track'.tr,
                  ),
                  _buildNavItem(
                    index: 5,
                    currentIndex: currentIndex,
                    icon: Icons.grid_view_rounded,
                    unselectedIcon: Icons.grid_view_outlined,
                    label: 'bottom_menu'.tr,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildNavItem({
    required int index,
    required int currentIndex,
    required IconData icon,
    required IconData unselectedIcon,
    required String label,
  }) {
    final isSelected = currentIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => controller.changeIndex(index),
        splashColor: const Color(0xFFFF7A00).withOpacity(0.08),
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              height: 3,
              width: isSelected ? 24 : 0,
              decoration: BoxDecoration(
                color: const Color(0xFFFF7A00),
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              width: 46,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFFF3E0) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isSelected ? icon : unselectedIcon,
                color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF64748B),
                size: 21,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cairo(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
