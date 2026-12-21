import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../routes/app_routes.dart';
import '../config/app_config.dart';
import '../web/web_shell.dart';
import '../../core/widgets/common_widgets.dart';
import '../../features/auth/controllers/auth_controller.dart';
import '../../features/home/controllers/dashboard_controller.dart';
import '../../features/notifications/controllers/notifications_controller.dart';
import '../../features/requests/screens/supplier_requests_search_screen.dart';

/// Shared top bar: logo (or back) · "request a part" · plans · notifications · profile.
/// The middle button is the main action: customers request a part, suppliers add a part to their store.
class SpurgoTopBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showBackButton;
  final VoidCallback? onBack;
  final Color backgroundColor;
  final bool showBottomBorder;
  final EdgeInsetsGeometry padding;

  /// The web sidebar holds the logo and the main action, so this header shows a greeting instead.
  final bool _desktopHeader;

  const SpurgoTopBar.desktopHeader({super.key})
      : _desktopHeader = true,
        showBackButton = false,
        onBack = null,
        backgroundColor = Colors.white,
        showBottomBorder = true,
        padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 12);

  const SpurgoTopBar({
    super.key,
    this.showBackButton = false,
    this.onBack,
    this.backgroundColor = Colors.transparent,
    this.showBottomBorder = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  }) : _desktopHeader = false;

  static const double _h = 40;
  static const _orange = Color(0xFFFF7A00);
  static const _ink = Color(0xFF0F172A);
  static final _radius = BorderRadius.circular(6);

  @override
  Size get preferredSize => const Size.fromHeight(_h + 16);

  String _tr(String key, String fallbackEn, String fallbackAr) {
    try {
      final val = key.tr;
      if (val != key && val.isNotEmpty) return val;
    } catch (_) {}
    final lang = Get.locale?.languageCode ?? 'ar';
    return lang.startsWith('ar') ? fallbackAr : fallbackEn;
  }

  void _go(String route, {dynamic arguments}) {
    if (Get.currentRoute != route) Get.toNamed(route, arguments: arguments);
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());
    final notificationsController = Get.isRegistered<NotificationsController>()
        ? Get.find<NotificationsController>()
        : Get.put(NotificationsController());

    final isArabic = (Get.locale?.languageCode ?? 'ar').startsWith('ar');
    final canPop = showBackButton || Navigator.canPop(context);

    if (!_desktopHeader && isDesktopWeb(context)) {
      return showBackButton ? _desktopBackRow(context, isArabic) : const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: showBottomBorder
            ? const Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1.2))
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: padding,
          // Fixed height + clamped text scale: the bar never grows or wraps with large system fonts.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.1,
            child: SizedBox(
              height: _h,
              child: Row(
                children: [
                  // 1. Logo, or back on pushed screens
                  if (_desktopHeader)
                    const SizedBox.shrink()
                  else if (showBackButton && canPop)
                    _square(
                      onTap: onBack ?? () => Navigator.pop(context),
                      color: Colors.white,
                      border: const Color(0xFFE2E8F0),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Icon(
                            isArabic
                                ? Icons.chevron_right_rounded
                                : Icons.chevron_left_rounded,
                            color: _ink,
                            size: 22),
                      ),
                    )
                  else
                    // Square version of the logo mark, rounded here like the other buttons.
                    ClipRRect(
                      borderRadius: _radius,
                      child: Image.asset('lib/assets/spurgo_mark_tile.png',
                          width: _h, height: _h, fit: BoxFit.cover),
                    ),
                  const SizedBox(width: 7),

                  // 2. Call to action: customers request a part, suppliers answer customer demands
                  Obx(() {
                    final user = authController.currentUser.value;
                    if (_desktopHeader) {
                      return Expanded(
                        child: Text(
                          '${isArabic ? 'أهلاً' : 'Hello'} ${user?.fullName ?? ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w800, color: _ink),
                        ),
                      );
                    }
                    return Expanded(
                      child: user?.role == 'supplier'
                          ? _ctaButton(
                              _tr('respond_demands_btn', 'Answer requests',
                                  'الرد على الطلبات'),
                              () {
                                if (Get.isRegistered<DashboardController>()) {
                                  Get.find<DashboardController>().changeIndex(1);
                                  if (Navigator.canPop(context)) {
                                    Get.until((route) => route.isFirst);
                                  }
                                } else {
                                  Get.to(() =>
                                      const SupplierRequestsSearchScreen());
                                }
                              },
                              icon: Icons.send_rounded,
                              iconSize: 16,
                            )
                          : _ctaButton(
                              _tr('request_part_btn', 'Request a part',
                                  'طلب قطعة غيار'),
                              () => _go(AppRoutes.createRequestStep1),
                            ),
                    );
                  }),
                  const SizedBox(width: 7),

                  // 3. Plans (hidden on iOS per App Store Guideline 3.1.1)
                  if (AppConfig.allowInAppCheckout) ...[
                    _plansButton(),
                    const SizedBox(width: 7),
                  ],

                  // 4. Notifications, with the unread count
                  _square(
                    onTap: () => _go(AppRoutes.notifications),
                    color: const Color(0xFFEEF3FA),
                    border: const Color(0xFFDCE5F2),
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        const Icon(Icons.notifications_none_rounded,
                            color: _ink, size: 22),
                        PositionedDirectional(
                          top: -9,
                          end: -9,
                          child: Obx(() {
                            final n = notificationsController.unreadCount;
                            if (n == 0) return const SizedBox.shrink();
                            return Container(
                              constraints: const BoxConstraints(minWidth: 18),
                              height: 18,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444),
                                borderRadius: BorderRadius.circular(9),
                                border:
                                    Border.all(color: Colors.white, width: 1.5),
                              ),
                              child: Text(
                                n > 9 ? '9+' : '$n',
                                style: GoogleFonts.cairo(
                                    fontSize: 9.5,
                                    height: 1.1,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 7),

                  // 5. Profile
                  Obx(() {
                    final user = authController.currentUser.value;
                    final avatarUrl = user?.avatar;
                    return _square(
                      onTap: () {
                        if (user?.role == 'supplier') {
                          _go(AppRoutes.editProfile);
                        } else {
                          _go(AppRoutes.profile);
                        }
                      },
                      color: _orange,
                      child: (avatarUrl ?? '').trim().isEmpty
                          ? const Icon(Icons.person_rounded,
                              color: Colors.white, size: 24)
                          : ClipRRect(
                              borderRadius: _radius,
                              child: SafeNetworkAvatar(
                                url: avatarUrl,
                                radius: _h / 2,
                                fallbackIcon: Icons.person_rounded,
                                iconColor: Colors.white,
                                iconSize: 24,
                              ),
                            ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _desktopBackRow(BuildContext context, bool isArabic) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: TextButton.icon(
          onPressed: onBack ?? () => Navigator.pop(context),
          style: TextButton.styleFrom(
            foregroundColor: _ink,
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: _radius,
              side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
            ),
          ),
          icon: Directionality(
            textDirection: TextDirection.ltr,
            child: Icon(isArabic ? Icons.chevron_right_rounded : Icons.chevron_left_rounded, size: 20),
          ),
          label: Text(_tr('back', 'Back', 'رجوع'),
              style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  Widget _square(
      {required VoidCallback onTap,
      required Color color,
      Color? border,
      required Widget child}) {
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: _radius,
        side: border == null
            ? BorderSide.none
            : BorderSide(color: border, width: 1.2),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: RoundedRectangleBorder(borderRadius: _radius),
        child: SizedBox(width: _h, height: _h, child: Center(child: child)),
      ),
    );
  }

  Widget _ctaButton(
    String label,
    VoidCallback onTap, {
    IconData icon = Icons.add_rounded,
    double iconSize = 20,
  }) {
    return SizedBox(
      height: _h,
      child: Material(
        color: _orange,
        borderRadius: _radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: _radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.cairo(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  Icon(icon, color: Colors.white, size: iconSize),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _plansButton() {
    return Material(
      color: const Color(0xFFFFF7ED),
      shape: RoundedRectangleBorder(
        borderRadius: _radius,
        side: const BorderSide(color: Color(0xFFFDE3C8), width: 1.2),
      ),
      child: InkWell(
        onTap: () => _go(AppRoutes.choosePlan),
        customBorder: RoundedRectangleBorder(borderRadius: _radius),
        child: SizedBox(
          height: _h,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  Get.find<AuthController>().currentUser.value?.role == 'customer'
                      ? _tr('prices_btn', 'Prices', 'الأسعار')
                      : _tr('packages_btn', 'Plans', 'الباقات'),
                  style: GoogleFonts.cairo(
                      fontSize: 12.5, fontWeight: FontWeight.w700, color: _ink),
                ),
                Container(
                    width: 1,
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    color: const Color(0xFFFBD5AE)),
                const Icon(Icons.layers_rounded, color: _orange, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
