import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/admin_controller.dart';

class AdminSidebar extends StatelessWidget {
  final AdminController controller;

  const AdminSidebar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.dark, // iOS: White status bar text/icons
        statusBarIconBrightness: Brightness.light, // Android: White status bar text/icons
      ),
      child: Drawer(
        backgroundColor: Colors.white,
        elevation: 16,
        child: Column(
          children: [
            // Vibrant Brand Orange Gradient Header Container with Dynamic Notch Padding
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.12),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'lib/assets/spurgoLogo.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Spurgo',
                              style: GoogleFonts.cairo(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'لوحة الإدارة العليا',
                                    style: GoogleFonts.cairo(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Obx(() => Text(
                        controller.authController.currentUser.value?.email ?? 'admin@spurgo.com',
                        style: GoogleFonts.cairo(
                          color: Colors.white.withOpacity(0.95),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Sidebar Navigation List with Card Backgrounds
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                children: [
                  _buildSidebarTile(
                    icon: Icons.dashboard_rounded,
                    label: 'dashboard_overview'.tr,
                    index: 0,
                  ),
                  _buildSidebarTile(
                    icon: Icons.people_alt_rounded,
                    label: 'users_management'.tr,
                    index: 1,
                  ),
                  _buildSidebarTile(
                    icon: Icons.verified_user_rounded,
                    label: 'التحقق من الموردين',
                    index: 6,
                  ),
                  Obx(() {
                    final isAdmin = controller.authController.currentUser.value?.role == 'admin';
                    if (!isAdmin) return const SizedBox.shrink();
                    return Column(
                      children: [
                        _buildSidebarTile(
                          icon: Icons.person_add_alt_1_rounded,
                          label: 'add_staff_moderator'.tr,
                          index: 2,
                        ),
                        _buildSidebarTile(
                          icon: Icons.settings_rounded,
                          label: 'system_settings'.tr,
                          index: 5,
                        ),
                      ],
                    );
                  }),
                  _buildSidebarTile(
                    icon: Icons.alt_route_rounded,
                    label: 'track_matches'.tr,
                    index: 3,
                  ),
                  _buildSidebarTile(
                    icon: Icons.flag_rounded,
                    label: 'flags_screen'.tr,
                    index: 4,
                  ),
                ],
              ),
            ),

            // Logout Action Button Footer
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Padding(
              padding: EdgeInsets.fromLTRB(14, 12, 14, 12 + bottomPadding),
              child: InkWell(
                onTap: () {
                  Navigator.pop(context);
                  controller.logout();
                },
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFFECDD3), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFE11D48).withOpacity(0.06),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE4E6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: Color(0xFFE11D48),
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'sign_out'.tr,
                          style: GoogleFonts.cairo(
                            color: const Color(0xFFE11D48),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarTile({
    required IconData icon,
    required String label,
    required int index,
  }) {
    return Obx(() {
      final isSelected = controller.selectedViewIndex.value == index;
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF7ED) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFFE2E8F0),
            width: isSelected ? 1.4 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFFF7A00).withOpacity(0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: InkWell(
          onTap: () {
            controller.selectedViewIndex.value = index;
            Get.back();
          },
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFF7A00).withOpacity(0.12) : Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF475569),
                    size: 19,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.cairo(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? const Color(0xFFFF7A00) : const Color(0xFF0F172A),
                      fontSize: 13.5,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF7A00),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
