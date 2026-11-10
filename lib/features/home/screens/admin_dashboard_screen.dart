import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';
import '../widgets/admin_sidebar.dart';
import '../widgets/admin_overview_tab.dart';
import 'admin_notifications_screen.dart';
import '../widgets/admin_users_tab.dart';
import '../widgets/admin_add_staff_tab.dart';
import '../widgets/admin_matches_tab.dart';
import '../widgets/admin_flags_tab.dart';
import '../widgets/admin_settings_tab.dart';
import '../widgets/admin_verify_suppliers_tab.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminController());
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        title: Obx(() {
          String titleText = 'admin_dashboard_title'.tr;
          switch (controller.selectedViewIndex.value) {
            case 0:
              titleText = 'admin_dashboard_title'.tr;
              break;
            case 1:
              titleText = 'إدارة المستخدمين';
              break;
            case 2:
              titleText = 'إضافة موظف / مشرف';
              break;
            case 3:
              titleText = 'تتبع المطابقات';
              break;
            case 4:
              titleText = 'البلاغات والانتهاكات';
              break;
            case 5:
              titleText = 'إعدادات النظام';
              break;
            case 6:
              titleText = 'التحقق من الموردين';
              break;
            default:
              titleText = 'لوحة التحكم';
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
        actions: [
          Obx(() {
            final unreadCount = controller.unreadNotificationsCount.value;
            return Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFFFEDD5)),
                    ),
                    child: const Icon(Icons.notifications_rounded, size: 18, color: Color(0xFFFF7A00)),
                  ),
                  onPressed: () {
                    Get.to(() => const AdminNotificationsScreen());
                  },
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        unreadCount.toString(),
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          }),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: const Color(0xFFE2E8F0),
            height: 1,
          ),
        ),
      ),
      drawer: AdminSidebar(controller: controller),
      body: Obx(() {
        return IndexedStack(
          index: controller.selectedViewIndex.value,
          children: [
            AdminOverviewTab(controller: controller),
            AdminUsersTab(controller: controller),
            AdminAddStaffTab(controller: controller),
            AdminMatchesTab(controller: controller),
            AdminFlagsTab(controller: controller),
            AdminSettingsTab(controller: controller),
            const AdminVerifySuppliersTab(),
          ],
        );
      }),
      bottomNavigationBar: Obx(() {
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
                    index: 3,
                    currentIndex: currentIndex,
                    icon: Icons.sync_alt_rounded,
                    unselectedIcon: Icons.sync_alt_outlined,
                    label: 'bottom_matches'.tr,
                    onTap: () => controller.selectedViewIndex.value = 3,
                  ),
                  _buildNavItem(
                    index: 6,
                    currentIndex: currentIndex,
                    icon: Icons.verified_user_rounded,
                    unselectedIcon: Icons.verified_user_outlined,
                    label: 'bottom_verify'.tr,
                    onTap: () => controller.selectedViewIndex.value = 6,
                  ),
                  _buildNavItem(
                    index: -1,
                    currentIndex: [2, 4, 5].contains(currentIndex) ? -1 : -99,
                    icon: Icons.grid_view_rounded,
                    unselectedIcon: Icons.grid_view_outlined,
                    label: 'bottom_menu'.tr,
                    onTap: () {
                      scaffoldKey.currentState?.openDrawer();
                    },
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
