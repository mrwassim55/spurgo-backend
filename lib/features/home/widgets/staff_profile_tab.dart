import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/widgets/custom_confirm_dialog.dart';
import '../../../routes/app_routes.dart';
import '../../profile/screens/support_screen.dart';
import '../controllers/staff_controller.dart';

/// Dedicated Profile tab for Spurgo Mandoub (مندوب سبورغو) accounts.
/// Contains only delegate-relevant identity, live workload stats, settings, and sign out.
class StaffProfileTab extends StatelessWidget {
  final StaffController controller;
  final ValueChanged<int> onSelectTab;

  const StaffProfileTab({
    super.key,
    required this.controller,
    required this.onSelectTab,
  });

  static const _orange = Color(0xFFFF7A00);
  static const _orangeSoft = Color(0xFFFFF7ED);
  static const _orangeBorder = Color(0xFFFFEDD5);
  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _line = Color(0xFFE2E8F0);
  static const _bg = Color(0xFFF8FAFC);
  static const _green = Color(0xFF16A34A);
  static const _blue = Color(0xFF2563EB);

  bool get _isAr => (Get.locale?.languageCode ?? 'ar').startsWith('ar');

  Widget _chevron() => Directionality(
        textDirection: TextDirection.ltr,
        child: Icon(
          _isAr ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
          size: 16,
          color: _muted,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.1,
      child: Obx(() {
        final user = controller.authController.currentUser.value;
        final fullName = (user?.fullName ?? '').trim();
        final email = (user?.email ?? '').trim();
        final phone = (user?.phoneNumber ?? '').trim();
        final initial =
            fullName.isNotEmpty ? fullName[0].toUpperCase() : 'S';

        return RefreshIndicator(
          color: _orange,
          onRefresh: () async {
            await Future.wait([
              controller.authController.refreshProfile(),
              controller.refreshAll(),
            ]);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              // 1. Mandoub Identity Card (with Spurgo 3px orange top bar)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _line, width: 1.2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: Stack(
                    children: [
                      const PositionedDirectional(
                        top: 0,
                        start: 0,
                        end: 0,
                        child: SizedBox(
                          height: 3,
                          child: ColoredBox(color: _orange),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                        child: Column(
                          children: [
                            // Avatar + Role Badge
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _orange,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    initial,
                                    style: GoogleFonts.cairo(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                PositionedDirectional(
                                  bottom: -4,
                                  end: -4,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: _green,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.verified_rounded,
                                      size: 13,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              fullName.isNotEmpty
                                  ? fullName
                                  : 'spurgo_agent'.tr,
                              style: GoogleFonts.cairo(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: _ink,
                                height: 1.2,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _orangeSoft,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: _orangeBorder),
                              ),
                              child: Text(
                                'spurgo_agent'.tr,
                                style: GoogleFonts.cairo(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: _orange,
                                ),
                              ),
                            ),
                            if (email.isNotEmpty || phone.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                [email, phone]
                                    .where((s) => s.isNotEmpty)
                                    .join('  ·  '),
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _muted,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    Get.toNamed(AppRoutes.editProfile),
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  size: 16,
                                  color: _orange,
                                ),
                                label: Text(
                                  _isAr
                                      ? 'تعديل الملف الشخصي'
                                      : 'Edit profile',
                                  style: GoogleFonts.cairo(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: _orange,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: _orangeSoft,
                                  side: const BorderSide(
                                    color: _orangeBorder,
                                    width: 1.2,
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // 2. Live Mandoub Activity Summary Bar (3 compact tappable stats)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _line, width: 1.2),
                ),
                child: Row(
                  children: [
                    _statCell(
                      value: '${controller.requests.length}',
                      label: 'agent_requests'.tr,
                      color: _blue,
                      onTap: () => onSelectTab(0),
                    ),
                    _vDivider(),
                    _statCell(
                      value: '${controller.withOffersCount}',
                      label: _isAr ? 'بها عروض' : 'With offers',
                      color: _green,
                      onTap: () {
                        controller.statusFilter.value = 'with_offers';
                        onSelectTab(0);
                      },
                    ),
                    _vDivider(),
                    _statCell(
                      value: '${controller.matches.length}',
                      label: 'system_matches'.tr,
                      color: _orange,
                      onTap: () => onSelectTab(1),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 3. Support & Legal Section
              _sectionTitle(_isAr ? 'الدعم والمساعدة' : 'Support & Legal'),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _line, width: 1.2),
                ),
                child: Column(
                  children: [
                    _menuTile(
                      icon: Icons.support_agent_rounded,
                      iconBg: _ink,
                      title: _isAr ? 'الاتصال بالدعم' : 'Contact Support',
                      onTap: () => Get.to(() => const SupportScreen()),
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    _menuTile(
                      icon: Icons.description_outlined,
                      iconBg: const Color(0xFF334155),
                      title: _isAr ? 'الشروط والأحكام' : 'Terms & Conditions',
                      onTap: () => Get.toNamed(AppRoutes.terms),
                    ),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    _menuTile(
                      icon: Icons.privacy_tip_outlined,
                      iconBg: const Color(0xFF475569),
                      title: _isAr ? 'سياسة الخصوصية' : 'Privacy Policy',
                      onTap: () => Get.toNamed(AppRoutes.privacy),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // 4. Sign Out Button (full-opacity solid red matching all accounts)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      final confirm = await CustomConfirmDialog.show(
                        title: 'sign_out'.tr,
                        message: _isAr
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
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _vDivider() => Container(
        width: 1,
        height: 30,
        color: _line,
      );

  Widget _statCell({
    required String value,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: color,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cairo(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 15,
          decoration: BoxDecoration(
            color: _orange,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          text,
          style: GoogleFonts.cairo(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
      ],
    );
  }

  Widget _menuTile({
    required IconData icon,
    required Color iconBg,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(icon, size: 17, color: Colors.white),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _bg,
                shape: BoxShape.circle,
                border: Border.all(color: _line),
              ),
              child: _chevron(),
            ),
          ],
        ),
      ),
    );
  }
}
