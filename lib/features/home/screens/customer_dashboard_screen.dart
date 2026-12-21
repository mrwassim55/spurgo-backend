import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/web/web_shell.dart';
import '../controllers/dashboard_controller.dart';
import 'home_screen.dart';
import '../../marketplace/screens/marketplace_screen.dart';
import '../../requests/screens/my_requests_screen.dart';
import '../../offers/screens/recommended_offers_screen.dart';

class CustomerDashboardScreen extends GetView<DashboardController> {
  const CustomerDashboardScreen({super.key});

  // Home · Market · Offers · My requests.
  static const List<Widget> _screens = [
    HomeScreen(),
    MarketplaceScreen(),
    RecommendedOffersScreen(),
    MyRequestsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Obx(() {
        final currentIndex = controller.currentIndex.clamp(0, _screens.length - 1);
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
      bottomNavigationBar: isDesktopWeb(context) ? null : Obx(() {
        final currentIndex = controller.currentIndex.clamp(0, _screens.length - 1);
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: const Border(
              top: BorderSide(
                color: Color(0xFFE2E8F0),
                width: 1.2,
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
                    icon: Icons.sell_rounded,
                    unselectedIcon: Icons.sell_outlined,
                    label: 'bottom_offers'.tr,
                  ),
                  _buildNavItem(
                    index: 3,
                    currentIndex: currentIndex,
                    icon: Icons.assignment_rounded,
                    unselectedIcon: Icons.assignment_outlined,
                    label: 'bottom_my_requests'.tr,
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
        child: Center(
          heightFactor: 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFFFF7ED) : Colors.transparent,
              borderRadius: BorderRadius.circular(5),
              border: isSelected
                  ? Border.all(color: const Color(0xFFFFEDD5), width: 1)
                  : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 46,
                  height: 28,
                  child: Center(
                    child: Icon(
                      isSelected ? icon : unselectedIcon,
                      color: isSelected
                          ? const Color(0xFFFF7A00)
                          : const Color(0xFF64748B),
                      size: 23,
                    ),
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
                    color: isSelected
                        ? const Color(0xFFFF7A00)
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
