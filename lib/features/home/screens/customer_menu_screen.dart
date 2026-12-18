import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../points/screens/points_history_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../routes/app_routes.dart';
import '../../profile/bindings/profile_binding.dart';
import '../../profile/screens/edit_profile_screen.dart';
import '../../profile/screens/support_screen.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/custom_confirm_dialog.dart';
import '../../auth/controllers/auth_controller.dart';

import '../../../core/config/app_config.dart';
import '../../../core/widgets/spurgo_top_bar.dart';

class CustomerMenuScreen extends StatelessWidget {
  const CustomerMenuScreen({super.key});

  void _openEditProfile() {
    Get.to(
      () => const EditProfileScreen(),
      binding: ProfileBinding(),
    );
  }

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
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const SpurgoTopBar(
        backgroundColor: Colors.white,
        showBottomBorder: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. User Profile Hero Card (No Shadow, 6px Border Radius, White User Icon)
            _buildProfileHeroCard(context, authController),

            const SizedBox(height: 18),

            // 2. Section Header: Discover & Support
            _buildSectionHeader(_tr('discover_support', 'Explore & Support', 'اكتشاف ودعم')),
            const SizedBox(height: 10),

            // Spurgo Marketplace Spotlight Card
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFF334155), width: 1.2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Get.toNamed(AppRoutes.marketplace),
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF7A00), Color(0xFFEA580C)],
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      _tr('spurgo_marketplace', 'Spurgo Marketplace', 'سوق سبورجو (قطع للبيع)'),
                                      style: GoogleFonts.cairo(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDC2626),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        _tr('new_tag', 'NEW', 'جديد'),
                                        style: GoogleFonts.cairo(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  _tr('spurgo_marketplace_desc', 'Browse and buy ready in-stock pieces directly', 'تصفح واشترِ قطع الغيار الجاهزة والمتوفرة فوراً'),
                                  style: GoogleFonts.cairo(
                                    fontSize: 10.5,
                                    color: const Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF475569), width: 1.2),
                            ),
                            child: const Center(
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Icon(
                                  Icons.chevron_left_rounded,
                                  size: 15,
                                  color: Color(0xFFFF7A00),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Grid of 4 Feature Cards (6px Border Radius, No Shadow, Guaranteed Left Chevrons <)
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.45,
              children: [
                _buildMenuGridCard(
                  context: context,
                  title: _tr('requests_history', 'Requests history', 'سجل الطلبات'),
                  subtitle: _tr('view_past_calls', 'View past service calls', 'عرض مكالمات الخدمة السابقة'),
                  icon: Icons.history_rounded,
                  color: const Color(0xFF3B82F6),
                  bgColor: const Color(0xFFEFF6FF),
                  onTap: () => Get.toNamed(AppRoutes.requestHistory),
                ),
                _buildMenuGridCard(
                  context: context,
                  title: 'wallet_points'.tr,
                  subtitle: 'wallet_points_desc'.tr,
                  icon: Icons.account_balance_wallet_rounded,
                  color: const Color(0xFF10B981),
                  bgColor: const Color(0xFFECFDF5),
                  onTap: () => Get.to(() => const PointsHistoryScreen()),
                ),
                _buildMenuGridCard(
                  context: context,
                  title: _tr('notifications', 'Notifications', 'الإشعارات'),
                  subtitle: _tr('alerts_status', 'Alerts and status updates', 'التنبيهات وتحديثات الحالة'),
                  icon: Icons.notifications_active_rounded,
                  color: const Color(0xFFFF7A00),
                  bgColor: const Color(0xFFFFF7ED),
                  onTap: () => Get.toNamed(AppRoutes.notifications),
                ),
                _buildMenuGridCard(
                  context: context,
                  title: _tr('support', 'Support', 'الدعم والمساعدة'),
                  subtitle: _tr('help_faqs', 'Help & FAQs', 'المساعدة والأسئلة الشائعة'),
                  icon: Icons.support_agent_rounded,
                  color: const Color(0xFF10B981),
                  bgColor: const Color(0xFFECFDF5),
                  onTap: () => Get.to(() => const SupportScreen()),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 3. Section Header: Account & Preferences
            _buildSectionHeader(_tr('account_settings', 'Account Settings', 'إعدادات الحساب')),
            const SizedBox(height: 10),

            // Account List Group (6px Border Radius, No Shadow, Guaranteed Left Chevrons <)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
              ),
              child: Column(
                children: [
                  _buildListTileItem(
                    context: context,
                    icon: Icons.person_outline_rounded,
                    iconColor: const Color(0xFFFF7A00),
                    title: _tr('edit_profile', 'Edit Profile', 'تعديل الملف الشخصي'),
                    onTap: _openEditProfile,
                  ),
                  if (AppConfig.allowInAppCheckout) ...[
                    const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                    _buildListTileItem(
                      context: context,
                      icon: Icons.workspace_premium_rounded,
                      iconColor: const Color(0xFFD97706),
                      title: _tr('points_plans', 'Points & Plans (Upgrade)', 'النقاط والخطط (الترقية)'),
                      onTap: () => Get.toNamed(AppRoutes.choosePlan),
                    ),
                  ],
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                  _buildListTileItem(
                    context: context,
                    icon: Icons.shield_outlined,
                    iconColor: const Color(0xFF6366F1),
                    title: _tr('privacy_policy', 'Privacy Policy', 'سياسة الخصوصية'),
                    onTap: () => Get.toNamed(AppRoutes.privacy),
                  ),
                  const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                  _buildListTileItem(
                    context: context,
                    icon: Icons.article_outlined,
                    iconColor: const Color(0xFF0EA5E9),
                    title: _tr('terms_and_conditions', 'Terms & Conditions', 'الشروط والأحكام'),
                    onTap: () => Get.toNamed(AppRoutes.terms),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // 4. Logout Button (Guaranteed Arabic "تسجيل الخروج")
            _buildLogoutButton(context, authController),

            const SizedBox(height: 24),

            // 5. Branding Footer
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.directions_car_filled_rounded,
                      size: 22,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Spurgo Elite v1.0',
                    style: GoogleFonts.cairo(
                      color: const Color(0xFF94A3B8),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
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
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileHeroCard(BuildContext context, AuthController authController) {
    return Obx(() {
      final user = authController.currentUser.value;
      final name = user?.fullName ?? 'Valued Customer';
      final email = user?.email ?? user?.phoneNumber ?? '';
      final points = user?.points ?? 0;
      final avatarUrl = user?.avatar;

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
              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  children: [
                    // Orange circular avatar background with WHITE user icon
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF7A00),
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: SafeNetworkAvatar(
                          url: avatarUrl,
                          radius: 24,
                          fallbackIcon: Icons.person_rounded,
                          iconColor: Colors.white, // WHITE user icon
                          iconSize: 26,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                              height: 1.2,
                            ),
                          ),
                          if (email.isNotEmpty)
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                fontSize: 11.5,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: const Color(0xFFFFEDD5)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.stars_rounded, size: 13, color: Color(0xFFFF7A00)),
                                const SizedBox(width: 4),
                                Text(
                                  '$points ${_tr('points_balance_label', 'Points Balance', 'رصيد النقاط')}',
                                  style: GoogleFonts.cairo(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFFFF7A00),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: const Color(0xFFFFF7ED),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                        side: const BorderSide(color: Color(0xFFFFEDD5)),
                      ),
                      child: InkWell(
                        onTap: _openEditProfile,
                        borderRadius: BorderRadius.circular(4),
                        child: const SizedBox(
                          width: 36,
                          height: 36,
                          child: Center(
                            child: Icon(Icons.edit_rounded, size: 18, color: Color(0xFFFF7A00)),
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
      );
    });
  }

  Widget _buildMenuGridCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.2), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 3,
              child: Container(color: color),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                splashColor: color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: color.withOpacity(0.15)),
                            ),
                            child: Icon(icon, color: color, size: 18),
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
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A),
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.cairo(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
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

  Widget _buildListTileItem({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: iconColor.withOpacity(0.08),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: iconColor.withOpacity(0.15)),
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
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

  Widget _buildLogoutButton(BuildContext context, AuthController authController) {
    final logoutLabel = _tr('logout', 'Log Out', 'تسجيل الخروج');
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
              await authController.logout();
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
