import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../points/screens/points_history_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/custom_confirm_dialog.dart';
import '../../../core/utils/app_storage.dart';
import '../../../core/services/libya_location_repository.dart';
import '../../../core/widgets/support_bottom_sheet.dart';

import '../../../core/widgets/spurgo_top_bar.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: SpurgoTopBar(
        showBackButton: Navigator.canPop(context),
        backgroundColor: Colors.white,
        showBottomBorder: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Get.find<AuthController>().refreshProfile();
        },
        color: const Color(0xFFFF7A00),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            children: [
              // Profile Header Card
              _buildProfileHeroCard(),

              const SizedBox(height: 14),

              // Quick Account Action Shortcuts Bar
              _buildQuickShortcutsBar(context),

              const SizedBox(height: 20),

              // Settings Sections
              Obx(() {
                final role = controller.currentUser.value?.role;
                return _buildSettingsGroup(_tr('account_settings', 'Account Settings', 'إعدادات الحساب'), [
                  if (role == 'customer')
                    _buildSettingsTile(
                      icon: Icons.stars_rounded,
                      title: _tr('points_plans', 'Points & Plans', 'النقاط والخطط'),
                      subtitle: _tr('manage_subscription', 'Manage plans and buy points', 'إدارة الاشتراك وشراء النقاط'),
                      iconColor: const Color(0xFFFF7A00),
                      iconBgColor: const Color(0xFFFFF7ED),
                      onTap: () => Get.toNamed(AppRoutes.choosePlan),
                    ),
                  if (role == 'customer')
                    _buildSettingsTile(
                      icon: Icons.history_rounded,
                      title: _tr('requests_history', 'Requests History', 'سجل الطلبات'),
                      subtitle: _tr('view_past_calls', 'View past service calls', 'عرض مكالمات الخدمة السابقة'),
                      iconColor: const Color(0xFF3B82F6),
                      iconBgColor: const Color(0xFFEFF6FF),
                      onTap: () => Get.toNamed(AppRoutes.requestHistory),
                    ),
                  _buildSettingsTile(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'wallet_points'.tr,
                    subtitle: 'wallet_points_desc'.tr,
                    iconColor: const Color(0xFF10B981),
                    iconBgColor: const Color(0xFFECFDF5),
                    onTap: () => Get.to(() => const PointsHistoryScreen()),
                  ),
                  _buildSettingsTile(
                    icon: Icons.language_rounded,
                    title: _tr('language', 'Language', 'اللغة'),
                    subtitle: Get.locale?.languageCode == 'ar' ? _tr('arabic', 'Arabic', 'العربية') : _tr('english_us', 'English (US)', 'English (US)'),
                    iconColor: const Color(0xFF8B5CF6),
                    iconBgColor: const Color(0xFFF3E8FF),
                    onTap: () => _showLanguageDialog(context),
                  ),
                ]);
              }),

              const SizedBox(height: 16),

              _buildSettingsGroup(_tr('support', 'Support', 'الدعم والمساعدة'), [
                _buildSettingsTile(
                  icon: Icons.help_outline_rounded,
                  title: _tr('contact_support', 'Contact Support', 'التواصل مع الدعم'),
                  iconColor: const Color(0xFF64748B),
                  iconBgColor: const Color(0xFFF1F5F9),
                  onTap: () => showSupportBottomSheet(context),
                ),
                _buildSettingsTile(
                  icon: Icons.description_outlined,
                  title: _tr('terms_conditions', 'Terms & Conditions', 'الشروط والأحكام'),
                  iconColor: const Color(0xFF64748B),
                  iconBgColor: const Color(0xFFF1F5F9),
                  onTap: () => Get.toNamed(AppRoutes.terms),
                ),
                _buildSettingsTile(
                  icon: Icons.security_rounded,
                  title: _tr('privacy_policy', 'Privacy Policy', 'سياسة الخصوصية'),
                  iconColor: const Color(0xFF64748B),
                  iconBgColor: const Color(0xFFF1F5F9),
                  onTap: () => Get.toNamed(AppRoutes.privacy),
                ),
              ]),

              const SizedBox(height: 20),

              // Logout Button
              _buildLogoutButton(context),

              const SizedBox(height: 24),
              Text(
                'Spurgo Elite v1.0 • Build 1092',
                style: GoogleFonts.cairo(fontSize: 11.5, color: const Color(0xFF94A3B8), fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickShortcutsBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Row(
        children: [
          _buildShortcutTile(
            icon: Icons.history_rounded,
            color: const Color(0xFFFF7A00),
            bgColor: const Color(0xFFFFF7ED),
            title: _tr('requests_history', 'History', 'سجل الطلبات'),
            onTap: () => Get.toNamed(AppRoutes.requestHistory),
          ),
          Container(width: 1, height: 26, color: const Color(0xFFE2E8F0)),
          _buildShortcutTile(
            icon: Icons.local_offer_rounded,
            color: const Color(0xFF3B82F6),
            bgColor: const Color(0xFFEFF6FF),
            title: _tr('offers', 'Offers', 'العروض'),
            onTap: () => Get.toNamed(AppRoutes.offersHub),
          ),
          Container(width: 1, height: 26, color: const Color(0xFFE2E8F0)),
          _buildShortcutTile(
            icon: Icons.support_agent_rounded,
            color: const Color(0xFF10B981),
            bgColor: const Color(0xFFECFDF5),
            title: _tr('support', 'Support', 'الدعم الفوري'),
            onTap: () => showSupportBottomSheet(context),
          ),
        ],
      ),
    );
  }

  Widget _buildShortcutTile({
    required IconData icon,
    required Color color,
    required Color bgColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        splashColor: color.withOpacity(0.08),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: color.withOpacity(0.2)),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeroCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFF7A00).withOpacity(0.3), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 3.5,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                  ),
                ),
              ),
            ),
            Obx(() {
              final currentUser = controller.currentUser.value;
              final role = currentUser?.role;
              final avatarUrl = currentUser?.avatar;
              final isSupplierOrAdmin = role == 'admin' || role == 'supplier';

              return Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF7A00),
                            shape: BoxShape.circle,
                          ),
                          child: ClipOval(
                            child: SafeNetworkAvatar(
                              url: avatarUrl,
                              radius: 40,
                              fallbackIcon: Icons.person_rounded,
                              iconColor: Colors.white, // WHITE user icon
                              iconSize: 42,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981), // GREEN VERIFIED BADGE
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.5),
                            ),
                            child: const Icon(Icons.verified_rounded, color: Colors.white, size: 14),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      currentUser?.fullName ?? _tr('guest_user', 'Valued Customer', 'عميل محترم'),
                      style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A), height: 1.2),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentUser?.email ?? currentUser?.phoneNumber ?? '',
                      style: GoogleFonts.cairo(fontSize: 12.5, color: const Color(0xFF64748B)),
                      textAlign: TextAlign.center,
                    ),
                    (() {
                      final locRepo = Get.find<LibyaLocationRepository>();
                      final locString = [
                        locRepo.getCityName(currentUser?.region, currentUser?.city),
                        locRepo.getRegionName(currentUser?.region),
                      ].where((s) => s.isNotEmpty).join(', ');

                      if (locString.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.location_on_rounded, size: 14, color: Color(0xFFFF7A00)),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                locString,
                                style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF64748B), fontWeight: FontWeight.w600),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    })(),
                    if (role == 'customer') ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFFFEDD5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.stars_rounded, color: Color(0xFFFF7A00), size: 16),
                            const SizedBox(width: 6),
                            Text(
                              '${currentUser?.points ?? 0} ${_tr('points_label', 'Points', 'نقاط')}',
                              style: GoogleFonts.cairo(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFFFF7A00),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                    ] else ...[
                      const SizedBox(height: 18),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isSupplierOrAdmin)
                          Expanded(
                            child: SizedBox(
                              height: 40,
                              child: OutlinedButton.icon(
                                onPressed: () => Get.toNamed(AppRoutes.editProfile),
                                icon: const Icon(Icons.edit_rounded, size: 16, color: Color(0xFFFF7A00)),
                                label: Text(
                                  _tr('edit_profile', 'Edit Profile', 'تعديل الملف الشخصي'),
                                  style: GoogleFonts.cairo(fontSize: 12.5, fontWeight: FontWeight.bold, color: const Color(0xFFFF7A00)),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFFFF7A00), width: 1.2),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                ),
                              ),
                            ),
                          )
                        else ...[
                          Expanded(
                            child: SizedBox(
                              height: 40,
                              child: OutlinedButton.icon(
                                onPressed: () => Get.toNamed(AppRoutes.editProfile),
                                icon: const Icon(Icons.edit_rounded, size: 16, color: Color(0xFFFF7A00)),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _tr('edit_profile', 'Edit Profile', 'تعديل الملف الشخصي'),
                                    style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFFFF7A00)),
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Color(0xFFFF7A00), width: 1.2),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 40,
                              child: ElevatedButton.icon(
                                onPressed: () => Get.toNamed(AppRoutes.choosePlan),
                                icon: const Icon(Icons.stars_rounded, size: 16, color: Colors.white),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _tr('buy_more_points', 'Buy Points', 'شراء المزيد من النقاط'),
                                    style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFF7A00),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3.5,
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFFFF7A00),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.cairo(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
          ),
          child: Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1)
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
              ]
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required Color iconColor,
    required Color iconBgColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: iconColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: iconColor.withOpacity(0.15)),
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.cairo(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                        height: 1.2,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Directionality(
                  textDirection: TextDirection.ltr,
                  child: Icon(
                    Icons.chevron_left_rounded, // FORCED LEFT CHEVRON <
                    size: 13,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    final logoutLabel = _tr('log_out', 'Log Out', 'تسجيل الخروج');
    final confirmMsg = _tr('are_you_sure_logout', 'Are you sure you want to log out?', 'هل أنت متأكد من رغبتك في تسجيل الخروج؟');
    final cancelLabel = _tr('cancel', 'Cancel', 'إلغاء');

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFEE2E2), width: 1.2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            final confirm = await CustomConfirmDialog.show(
              title: logoutLabel,
              message: confirmMsg,
              confirmText: logoutLabel,
              cancelText: cancelLabel,
              icon: Icons.logout_rounded,
              iconColor: const Color(0xFFEF4444),
              iconBgColor: const Color(0xFFFEF2F2),
              confirmButtonColor: const Color(0xFFEF4444),
            );
            if (confirm == true) {
              await controller.logout();
            }
          },
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.logout_rounded, color: Color(0xFFEF4444), size: 18),
                const SizedBox(width: 8),
                Text(
                  logoutLabel,
                  style: GoogleFonts.cairo(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFEF4444),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('select_language', 'Select Language', 'اختر اللغة'),
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text(_tr('english_us', 'English (US)', 'English (US)'), style: GoogleFonts.cairo()),
                  trailing: Get.locale?.languageCode == 'en'
                      ? const Icon(Icons.check_circle_rounded, color: Color(0xFFFF7A00))
                      : null,
                  onTap: () async {
                    await AppStorage.setString('language_code', 'en');
                    Get.updateLocale(const Locale('en'));
                    Get.back();
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(_tr('arabic', 'Arabic', 'العربية'), style: GoogleFonts.cairo()),
                  trailing: Get.locale?.languageCode == 'ar'
                      ? const Icon(Icons.check_circle_rounded, color: Color(0xFFFF7A00))
                      : null,
                  onTap: () async {
                    await AppStorage.setString('language_code', 'ar');
                    Get.updateLocale(const Locale('ar'));
                    Get.back();
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(_tr('cancel', 'Cancel', 'إلغاء'), style: GoogleFonts.cairo(color: const Color(0xFF64748B))),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
