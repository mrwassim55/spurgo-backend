import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/custom_confirm_dialog.dart';
import '../controllers/staff_controller.dart';

class StaffSidebar extends StatelessWidget {
  final StaffController controller;
  final ValueChanged<int>? onSelectTab;

  const StaffSidebar({
    super.key,
    required this.controller,
    this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Drawer(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        child: Column(
          children: [
            // Branded Spurgo Mandoub Header
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(20, topPadding + 16, 20, 20),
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
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.14),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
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
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'spurgo_agent'.tr,
                                style: GoogleFonts.cairo(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Obx(() {
                    final user = controller.authController.currentUser.value;
                    final fullName = user?.fullName ?? '';
                    final email = user?.email ?? 'staff@spurgo.com';
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (fullName.trim().isNotEmpty)
                          Text(
                            fullName,
                            style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        Text(
                          email,
                          style: GoogleFonts.cairo(
                            color: Colors.white.withOpacity(0.88),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                children: [
                  Obx(() => _SidebarTile(
                        icon: Icons.inbox_rounded,
                        label: 'agent_requests'.tr,
                        badge: controller.requests.length,
                        highlighted: true,
                        onTap: () {
                          Get.back();
                          onSelectTab?.call(0);
                        },
                      )),
                  Obx(() => _SidebarTile(
                        icon: Icons.sync_alt_rounded,
                        label: 'system_matches'.tr,
                        badge: controller.matches.length,
                        onTap: () {
                          Get.back();
                          onSelectTab?.call(1);
                        },
                      )),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                  ),
                  _SidebarTile(
                    icon: Icons.person_outline_rounded,
                    label: 'profile'.tr,
                    onTap: () {
                      Get.back();
                      onSelectTab?.call(2);
                    },
                  ),
                ],
              ),
            ),

            // Logout Tile (matches ProfileScreen & CustomerMenuScreen)
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Padding(
              padding: EdgeInsets.fromLTRB(14, 12, 14, 12 + bottomPadding),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      final isAr =
                          (Get.locale?.languageCode ?? 'ar').startsWith('ar');
                      Navigator.pop(context);
                      final confirm = await CustomConfirmDialog.show(
                        title: 'sign_out'.tr,
                        message: isAr
                            ? 'هل أنت متأكد من رغبتك في تسجيل الخروج؟'
                            : 'Are you sure you want to log out?',
                        confirmText: 'sign_out'.tr,
                        cancelText: 'cancel'.tr,
                        icon: Icons.logout_rounded,
                        iconColor: const Color(0xFFEF4444),
                        iconBgColor: const Color(0xFFFEF2F2),
                        confirmButtonColor: const Color(0xFFEF4444),
                      );
                      if (confirm == true) {
                        controller.logout();
                      }
                    },
                    borderRadius: BorderRadius.circular(6),
                    splashColor: Colors.white.withOpacity(0.15),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.logout_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'sign_out'.tr,
                            style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int badge;
  final bool highlighted;
  final VoidCallback onTap;

  const _SidebarTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFF7A00);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: highlighted ? const Color(0xFFFFF7ED) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: highlighted ? const Color(0xFFFDBA74) : const Color(0xFFE2E8F0),
          width: highlighted ? 1.3 : 1.2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: highlighted
                      ? orange.withOpacity(0.14)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  icon,
                  color: highlighted ? orange : const Color(0xFF475569),
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.cairo(
                    fontWeight: highlighted ? FontWeight.w800 : FontWeight.w700,
                    color: highlighted ? orange : const Color(0xFF0F172A),
                    fontSize: 13.5,
                  ),
                ),
              ),
              if (badge > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: highlighted
                        ? orange
                        : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$badge',
                    style: GoogleFonts.cairo(
                      color: highlighted ? Colors.white : const Color(0xFF334155),
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      height: 1.2,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
