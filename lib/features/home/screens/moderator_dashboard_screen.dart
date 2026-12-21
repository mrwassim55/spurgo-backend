import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/web/web_shell.dart';
import '../controllers/moderator_controller.dart';
import '../widgets/moderator_sidebar.dart';
import '../widgets/moderator_overview_tab.dart';
import '../widgets/moderator_users_tab.dart';
import '../widgets/moderator_matches_tab.dart';
import '../widgets/moderator_flags_tab.dart';
import '../widgets/admin_verify_suppliers_tab.dart';

class ModeratorDashboardScreen extends StatelessWidget {
  const ModeratorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ModeratorController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        title: Obx(() {
          String titleText = 'mod_console'.tr;
          switch (controller.selectedViewIndex.value) {
            case 0:
              titleText = 'moderator_dashboard_title'.tr;
              break;
            case 1:
              titleText = 'users_management'.tr;
              break;
            case 2:
              titleText = 'assigned_matches'.tr;
              break;
            case 3:
              titleText = 'flags_screen'.tr;
              break;
            case 4:
              titleText = 'verify_new_suppliers'.tr;
              break;
            default:
              titleText = 'mod_console'.tr;
          }
          return Text(
            titleText,
            style: GoogleFonts.cairo(
              color: const Color(0xFFFF7A00),
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          );
        }),
        centerTitle: true,
      ),
      drawer: isDesktopWeb(context) ? null : ModeratorSidebar(controller: controller),
      body: Obx(() {
        return IndexedStack(
          index: controller.selectedViewIndex.value,
          children: [
            ModeratorOverviewTab(controller: controller),
            ModeratorUsersTab(controller: controller),
            ModeratorMatchesTab(controller: controller),
            ModeratorFlagsTab(controller: controller),
            const AdminVerifySuppliersTab(),
          ],
        );
      }),
      bottomNavigationBar: isDesktopWeb(context) ? null : Obx(() {
        final currentIndex = controller.selectedViewIndex.value;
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
                    icon: Icons.dashboard_rounded,
                    unselectedIcon: Icons.dashboard_outlined,
                    label: 'bottom_home'.tr,
                    onTap: () => controller.selectedViewIndex.value = 0,
                  ),
                  _buildNavItem(
                    index: 1,
                    currentIndex: currentIndex,
                    icon: Icons.people_alt_rounded,
                    unselectedIcon: Icons.people_alt_outlined,
                    label: 'bottom_users'.tr,
                    onTap: () => controller.selectedViewIndex.value = 1,
                  ),
                  _buildNavItem(
                    index: 2,
                    currentIndex: currentIndex,
                    icon: Icons.sync_alt_rounded,
                    unselectedIcon: Icons.sync_alt_outlined,
                    label: 'bottom_matches'.tr,
                    onTap: () => controller.selectedViewIndex.value = 2,
                  ),
                  _buildNavItem(
                    index: 3,
                    currentIndex: currentIndex,
                    icon: Icons.flag_rounded,
                    unselectedIcon: Icons.flag_outlined,
                    label: 'bottom_reports'.tr,
                    onTap: () => controller.selectedViewIndex.value = 3,
                  ),
                  _buildNavItem(
                    index: 4,
                    currentIndex: currentIndex,
                    icon: Icons.verified_user_rounded,
                    unselectedIcon: Icons.verified_user_outlined,
                    label: 'bottom_verify'.tr,
                    onTap: () => controller.selectedViewIndex.value = 4,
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
    required VoidCallback onTap,
  }) {
    final isSelected = currentIndex == index;

    return Expanded(
      child: InkWell(
        onTap: onTap,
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
