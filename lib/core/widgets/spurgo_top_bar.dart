import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../routes/app_routes.dart';
import '../../core/services/libya_location_repository.dart';
import '../../core/widgets/common_widgets.dart';
import '../../features/auth/controllers/auth_controller.dart';

/// Unified signature top header bar across Spurgo screens.
/// Features: Logo/Back, Location Picker, Upgrade/Crown, Notifications, and Profile Avatar.
class SpurgoTopBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showBackButton;
  final VoidCallback? onBack;
  final Color backgroundColor;
  final bool showBottomBorder;
  final EdgeInsetsGeometry padding;

  const SpurgoTopBar({
    super.key,
    this.showBackButton = false,
    this.onBack,
    this.backgroundColor = Colors.transparent,
    this.showBottomBorder = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  });

  @override
  Size get preferredSize => const Size.fromHeight(54);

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
    final authController = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());

    final canPop = showBackButton || Navigator.canPop(context);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: showBottomBorder
            ? const Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
              )
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: padding,
          child: SizedBox(
            height: 38,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 1. Logo or Back Button (38x38, 6px rounded, White BG, Slate Border)
                if (showBackButton && canPop)
                  GestureDetector(
                    onTap: onBack ?? () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                      ),
                      child: Center(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Icon(
                            (Get.locale?.languageCode == 'en')
                                ? Icons.chevron_left_rounded
                                : Icons.chevron_right_rounded,
                            color: const Color(0xFF0F172A),
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    width: 38,
                    height: 38,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                    ),
                    child: Image.asset(
                      'lib/assets/spurgoLogo.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.local_shipping_rounded,
                        color: Color(0xFFFF7A00),
                        size: 20,
                      ),
                    ),
                  ),

                const SizedBox(width: 8),

                // 2. Location Picker Pill (Expanded, 38px height, 6px rounded, White BG, Slate Border)
                Obx(() {
                  final user = authController.currentUser.value;
                  final locRepo = Get.isRegistered<LibyaLocationRepository>()
                      ? Get.find<LibyaLocationRepository>()
                      : Get.put(LibyaLocationRepository());
                  final locationName = (user?.city != null && user!.city!.isNotEmpty)
                      ? locRepo.getCityName(user.region, user.city)
                      : _tr('default_location_name', 'Sabratha', 'صبراتة');

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => Get.toNamed(AppRoutes.editProfile),
                      child: Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on_rounded, size: 15, color: Color(0xFFFF7A00)),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                locationName,
                                style: GoogleFonts.cairo(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF64748B)),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                const SizedBox(width: 8),

                // 3. Upgrade / Subscription Plans Button (38x38, 6px rounded, Warm Amber Gradient, Amber Border)
                GestureDetector(
                  onTap: () {
                    if (Get.currentRoute != AppRoutes.choosePlan) {
                      Get.toNamed(AppRoutes.choosePlan);
                    }
                  },
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.55), width: 1.2),
                    ),
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      color: Color(0xFFD97706),
                      size: 20,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Marketplace Quick Access Button
                GestureDetector(
                  onTap: () {
                    if (Get.currentRoute != AppRoutes.marketplace) {
                      Get.toNamed(AppRoutes.marketplace);
                    }
                  },
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFFF7A00).withOpacity(0.5), width: 1.2),
                    ),
                    child: const Icon(
                      Icons.storefront_rounded,
                      color: Color(0xFFFF7A00),
                      size: 19,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // 4. Notifications Button (38x38, 6px rounded, White BG, Slate Border)
                GestureDetector(
                  onTap: () {
                    if (Get.currentRoute != AppRoutes.notifications) {
                      Get.toNamed(AppRoutes.notifications);
                    }
                  },
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(Icons.notifications_none_rounded, color: Color(0xFF0F172A), size: 19),
                        Positioned(
                          right: 7,
                          top: 7,
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF7A00),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // 5. User Profile Avatar (38x38, 6px rounded, Orange BG, White Icon)
                Obx(() {
                  final user = authController.currentUser.value;
                  final avatarUrl = user?.avatar;

                  return GestureDetector(
                    onTap: () {
                      if (Get.currentRoute != AppRoutes.profile) {
                        Get.toNamed(AppRoutes.profile);
                      }
                    },
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF7A00),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFF7A00).withOpacity(0.35), width: 1.2),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: SafeNetworkAvatar(
                          url: avatarUrl,
                          radius: 19,
                          fallbackIcon: Icons.person_rounded,
                          iconColor: Colors.white,
                          iconSize: 22,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
