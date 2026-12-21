import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/api_endpoints.dart';
import '../network/dio_client.dart';
import '../utils/app_storage.dart';
import '../../features/auth/controllers/auth_controller.dart';

class InAppPopupService extends GetxService {
  static InAppPopupService get to => Get.find<InAppPopupService>();

  final Set<String> _shownPopupIdsInSession = {};

  Future<void> checkAndShowPopup({required String page}) async {
    try {
      if (!Get.isRegistered<DioClient>()) return;
      final dio = Get.find<DioClient>().dio;

      String role = 'all';
      if (Get.isRegistered<AuthController>()) {
        final authCtrl = Get.find<AuthController>();
        final u = authCtrl.currentUser.value;
        if (u != null && u.role.isNotEmpty) {
          role = u.role.toLowerCase();
        }
      }

      final response = await dio.get(
        ApiEndpoints.activePopup,
        queryParameters: {'page': page, 'role': role},
      );

      final data = response.data;
      if (data == null || data is! Map<String, dynamic> || data['id'] == null) {
        return;
      }

      final String popupId = data['id'].toString();
      // Don't show the exact same popup repeatedly in the same session
      if (_shownPopupIdsInSession.contains(popupId)) {
        return;
      }
      _shownPopupIdsInSession.add(popupId);
      if (kIsWeb) {
        // Every browser refresh is a new session: show each popup once a day instead.
        final today = DateTime.now().toIso8601String().substring(0, 10);
        if (await AppStorage.getString('popup_$popupId') == today) return;
        await AppStorage.setString('popup_$popupId', today);
      }

      _displayPopupDialog(data);
    } catch (_) {
      // Fail silently to never block or interrupt screen flow
    }
  }

  void _displayPopupDialog(Map<String, dynamic> data) {
    final isAr = Get.locale?.languageCode != 'en';
    final title = isAr ? (data['titleAr'] ?? data['titleEn'] ?? '') : (data['titleEn'] ?? data['titleAr'] ?? '');
    final message = isAr ? (data['messageAr'] ?? data['messageEn'] ?? '') : (data['messageEn'] ?? data['messageAr'] ?? '');
    final btnText = isAr ? (data['buttonTextAr'] ?? 'متابعة') : (data['buttonTextEn'] ?? 'Continue');
    final type = (data['type'] ?? 'info').toString();
    final action = (data['buttonAction'] ?? 'dismiss').toString();
    final route = (data['buttonRoute'] ?? '').toString();
    final popupId = data['id'].toString();

    IconData iconData;
    Color iconColor;
    Color iconBg;

    switch (type) {
      case 'promo':
      case 'reward':
        iconData = Icons.card_giftcard_rounded;
        iconColor = const Color(0xFFFF7A00);
        iconBg = const Color(0xFFFFF7ED);
        break;
      case 'alert':
        iconData = Icons.warning_amber_rounded;
        iconColor = const Color(0xFFDC2626);
        iconBg = const Color(0xFFFEF2F2);
        break;
      case 'info':
      default:
        iconData = Icons.info_outline_rounded;
        iconColor = const Color(0xFF2563EB);
        iconBg = const Color(0xFFEFF6FF);
        break;
    }

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 380),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1E0F172A),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(iconData, color: iconColor, size: 28),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _trackClick(popupId);
                        Get.back();
                        _handleAction(action, route);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7A00),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        btnText,
                        style: GoogleFonts.cairo(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        isAr ? 'إغلاق' : 'Close',
                        style: GoogleFonts.cairo(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  void _trackClick(String popupId) {
    try {
      if (!Get.isRegistered<DioClient>()) return;
      final dio = Get.find<DioClient>().dio;
      dio.post(ApiEndpoints.popupClick(popupId)).catchError((_) {});
    } catch (_) {}
  }

  void _handleAction(String action, String route) {
    if (action == 'route' && route.isNotEmpty) {
      if (!route.startsWith('/')) {
        route = '/$route';
      }
      Get.toNamed(route);
    } else if (action == 'url' && route.isNotEmpty) {
      final uri = Uri.tryParse(route);
      if (uri != null) {
        launchUrl(uri, mode: LaunchMode.externalApplication).catchError((_) => false);
      }
    }
  }
}

