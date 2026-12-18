import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../points/screens/points_history_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/profile_controller.dart';
import '../../../routes/app_routes.dart';
import 'support_screen.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/custom_confirm_dialog.dart';
import '../../../core/services/libya_location_repository.dart';

import '../../../core/config/app_config.dart';
import '../../../core/widgets/spurgo_top_bar.dart';
import '../../home/screens/supplier_menu_screen.dart';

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
    final isSupplier = Get.isRegistered<AuthController>() &&
        Get.find<AuthController>().currentUser.value?.role == 'supplier';
    if (isSupplier) {
      return SupplierMenuScreen(showBackButton: Navigator.canPop(context));
    }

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
                  if (role == 'customer' && AppConfig.allowInAppCheckout)
                    _buildSettingsTile(
                      icon: Icons.stars_rounded,
                      title: _tr('points_plans', 'Points & Plans', 'النقاط والخطط'),
                      subtitle: _tr('manage_subscription', 'Manage plans and buy points', 'إدارة الاشتراك وشراء النقاط'),
                      iconColor: const Color(0xFFFF7A00),
                      iconBgColor: const Color(0xFFFFF7ED),
                      onTap: () => Get.toNamed(AppRoutes.choosePlan),
                    ),
                  if (role == 'customer' && AppConfig.allowInAppCheckout)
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
                  // App Store 5.1.1(v): account deletion must be reachable in the app.
                  if (role != 'admin')
                    _buildSettingsTile(
                      icon: Icons.delete_forever_rounded,
                      title: _tr('delete_account', 'Delete My Account', 'حذف حسابي'),
                      subtitle: _tr('delete_account_desc', 'Permanently delete your account and data',
                          'حذف حسابك وبياناتك نهائياً'),
                      iconColor: const Color(0xFFEF4444),
                      iconBgColor: const Color(0xFFFEF2F2),
                      onTap: () async {
                        final confirm = await CustomConfirmDialog.show(
                          title: _tr('delete_account', 'Delete My Account', 'حذف حسابي'),
                          message: _tr(
                              'delete_account_confirm',
                              'Your account, requests, offers and points will be permanently deleted. This cannot be undone.',
                              'سيتم حذف حسابك وطلباتك وعروضك ونقاطك نهائياً، ولا يمكن التراجع عن ذلك.'),
                          confirmText: _tr('delete', 'Delete', 'حذف'),
                          cancelText: _tr('cancel', 'Cancel', 'إلغاء'),
                          icon: Icons.delete_forever_rounded,
                          iconColor: const Color(0xFFEF4444),
                          iconBgColor: const Color(0xFFFEF2F2),
                          confirmButtonColor: const Color(0xFFEF4444),
                        );
                        if (confirm == true) await controller.deleteAccount();
                      },
                    ),
                ]);
              }),

              const SizedBox(height: 16),

              _buildSettingsGroup(_tr('support', 'Support', 'الدعم والمساعدة'), [
                _buildSettingsTile(
                  icon: Icons.help_outline_rounded,
                  title: _tr('contact_support', 'Contact Support', 'التواصل مع الدعم'),
                  iconColor: const Color(0xFF0F172A),
                  iconBgColor: const Color(0xFF0F172A),
                  onTap: () => Get.to(() => const SupportScreen()),
                ),
                _buildSettingsTile(
                  icon: Icons.description_outlined,
                  title: _tr('terms_conditions', 'Terms & Conditions', 'الشروط والأحكام'),
                  iconColor: const Color(0xFF334155),
                  iconBgColor: const Color(0xFF334155),
                  onTap: () => Get.toNamed(AppRoutes.terms),
                ),
                _buildSettingsTile(
                  icon: Icons.security_rounded,
                  title: _tr('privacy_policy', 'Privacy Policy', 'سياسة الخصوصية'),
                  iconColor: const Color(0xFF475569),
                  iconBgColor: const Color(0xFF475569),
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
            onTap: () => Get.to(() => const SupportScreen()),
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
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Icon(icon, size: 18, color: Colors.white),
              ),
              const SizedBox(height: 6),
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
                        if (role != 'supplier' || currentUser?.verificationStatus == 'approved')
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
                    if (role == 'supplier' && currentUser?.verificationStatus == 'approved') ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.verified_rounded, size: 14, color: Color(0xFF2563EB)),
                            const SizedBox(width: 5),
                            Text(
                              _tr('verified_supplier', 'Verified Supplier', 'مورد موثّق'),
                              style: GoogleFonts.cairo(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF2563EB),
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
                          if (AppConfig.allowInAppCheckout) ...[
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
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconColor,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Icon(icon, size: 18, color: Colors.white),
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
        color: const Color(0xFFEF4444),
        borderRadius: BorderRadius.circular(6),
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
          splashColor: Colors.white.withOpacity(0.15),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.logout_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  logoutLabel,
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
    );
  }
}
