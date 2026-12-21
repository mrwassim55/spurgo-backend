import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../web/web_shell.dart';

/// App-wide snackbars and dialogs with full Arabic/English translation support.
class AppSnackbar {
  AppSnackbar._();

  /// Translates raw backend or system messages to human-friendly specific Arabic when locale is 'ar'
  static String _translate(String text) {
    if (text.trim().isEmpty) return text;
    
    if (Get.locale?.languageCode == 'ar') {
      final String trimmed = text.trim();
      final String lower = trimmed.toLowerCase();

      // Common Auth & Account Error Messages
      if (lower.contains('user with this account does not exist') ||
          lower.contains('user with this email does not exist') ||
          lower.contains('user does not exist') ||
          lower.contains('user not found') ||
          lower.contains('no user found')) {
        return 'لم يتم العثور على حساب مرتبط بهذا البريد الإلكتروني. يرجى التحقق من البريد وإعادة المحاولة.';
      }
      if (lower.contains('account not found')) {
        return 'الحساب غير موجود في النظام. يرجى التأكد من البيانات.';
      }
      if (lower.contains('invalid credentials') || lower.contains('invalid email or password')) {
        return 'بيانات الدخول غير صحيحة. يرجى التحقق من البريد وكلمة المرور.';
      }
      if (lower.contains('incorrect password')) {
        return 'كلمة المرور الحالية غير صحيحة.';
      }
      if (lower == 'email_not_verified' || lower.contains('please verify your email')) {
        return 'يرجى إكمال عملية التحقق من الحساب وإدخال الرمز المرسل.';
      }
      if (lower.contains('user with this email already exists')) {
        return 'عذراً، يوجد حساب آخر مسجل بهذا البريد الإلكتروني بالفعل.';
      }
      if (lower.contains('user with this phone number already exists')) {
        return 'عذراً، يوجد حساب آخر مسجل برقم الهاتف هذا بالفعل.';
      }
      if (lower.contains('verification code sent successfully') || lower.contains('verification code sent to your email')) {
        return 'تم إرسال رمز التحقق بنجاح عبر الرسائل النصية القصيرة (SMS).';
      }
      if (lower.contains('verification code has expired')) {
        return 'انتهت صلاحية رمز التحقق. يرجى طلب رمز جديد.';
      }
      if (lower.contains('invalid verification code')) {
        return 'رمز التحقق غير صحيح. يرجى التأكد وإعادة المحاولة.';
      }
      if (lower.contains('too many failed attempts')) {
        return 'تم تجاوز عدد المحاولات المسموح بها. تم إلغاء الرمز، يرجى طلب رمز جديد.';
      }
      if (lower.contains('connection timed out') || lower.contains('unable to reach the server') || lower.contains('failed to connect')) {
        return 'فشل الاتصال بالخادم. يرجى التحقق من الاتصال بالإنترنت والمحاولة مجدداً.';
      }
      if (lower.contains('an unexpected error occurred')) {
        return 'حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.';
      }
      if (lower == 'supplier_pending_approval' || lower.contains('pending approval')) {
        return 'حسابك كـمورد قيد المراجعة والتدقيق من قبل إدارة المنصة.';
      }
      if (lower == 'supplier_rejected' || lower.contains('registration rejected')) {
        return 'تم رفض طلب الانضمام كمورد. يرجى التواصل مع فريق الدعم.';
      }
      if (lower.contains('you cannot send a match request to yourself')) {
        return 'لا يمكنك إرسال طلب تطابق لنفسك.';
      }
      if (lower.contains('match request sent successfully')) {
        return 'تم إرسال طلب التطابق بنجاح!';
      }
      if (lower.contains('match request accepted')) {
        return 'تم قبول طلب التطابق بنجاح وتم فتح معلومات التواصل!';
      }
      if (lower.contains('match request declined')) {
        return 'تم رفض طلب التطابق.';
      }
      if (lower.contains('required fields')) {
        return 'يرجى ملء جميع الحقول المطلوبة (المشار إليها بـ *).';
      }
      if (lower.contains('invalid email address')) {
        return 'يرجى إدخال عنوان بريد إلكتروني صالح.';
      }
      if (lower.contains('passwords do not match')) {
        return 'كلمة المرور وتأكيد كلمة المرور غير متطابقين.';
      }
      if (lower.contains('password reset code sent')) {
        return 'تم إرسال رمز إعادة تعيين كلمة المرور بنجاح.';
      }

      // Phone Number Validation Errors
      if (lower.contains('phone number cannot be empty')) {
        return 'يرجى إدخال رقم الهاتف.';
      }
      if (lower.contains('must contain digits only')) {
        return 'يجب أن يحتوي رقم الهاتف على أرقام فقط.';
      }
      if (lower.contains('libyan phone number')) {
        return 'يجب أن يتكون رقم الهاتف الليبي من 9 أرقام بالضبط.';
      }
      if (lower.contains('tunisian phone number')) {
        return 'يجب أن يتكون رقم الهاتف التونسي من 8 أرقام بالضبط.';
      }
      if (lower.contains('uk phone number')) {
        return 'يجب أن يتكون رقم الهاتف البريطاني من 10 أرقام.';
      }
      if (lower.contains('french phone number')) {
        return 'يجب أن يتكون رقم الهاتف الفرنسي من 9 أرقام.';
      }
      if (lower.contains('german phone number')) {
        return 'يجب أن يتكون رقم الهاتف الألماني من 10 أو 11 رقم.';
      }
      if (lower.contains('moroccan phone number')) {
        return 'يجب أن يتكون رقم الهاتف المغربي من 9 أرقام.';
      }
      if (lower.contains('algerian phone number')) {
        return 'يجب أن يتكون رقم الهاتف الجزائري من 9 أرقام.';
      }
      if (lower.contains('egyptian phone number')) {
        return 'يجب أن يتكون رقم الهاتف المصري من 10 أرقام.';
      }
      if (lower.contains('us phone number')) {
        return 'يجب أن يتكون رقم الهاتف الأمريكي من 10 أرقام.';
      }
      if (lower.contains('between 7 and 15 digits')) {
        return 'يجب أن يتكون رقم الهاتف من 7 إلى 15 رقم.';
      }

      final translatedKey = text.tr;
      if (translatedKey != text) {
        return translatedKey;
      }
    }

    final trValue = text.tr;
    return trValue != text ? trValue : text;
  }

  /// Unified premium dark-slate toast popup matching Spurgo's card design system.
  static void show({
    required String title,
    required String message,
    required IconData icon,
    required Color accentColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }
    final translatedMsg = _translate(message);

    Get.rawSnackbar(
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.transparent,
      padding: EdgeInsets.zero,
      margin: EdgeInsets.fromLTRB(16, 10 + AuthLook.bannerSpace, 16, 0),
      maxWidth: kIsWeb ? 480 : null,
      duration: duration,
      animationDuration: const Duration(milliseconds: 260),
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      boxShadows: const [],
      messageText: Material(
        color: const Color(0xFF0F172A),
        clipBehavior: Clip.antiAlias,
        elevation: 10,
        shadowColor: const Color(0xFF0F172A).withOpacity(0.35),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: Color(0xFF334155), width: 1.1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 3, color: accentColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Icon(icon, color: Colors.white, size: 19),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.5,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                        if (translatedMsg.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            translatedMsg,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFCBD5E1),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () {
                      if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
                    },
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Color(0xFF94A3B8),
                        size: 15,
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
  }

  static void success(String message, {String? title, IconData? icon}) {
    final titleText = title ?? (Get.locale?.languageCode == 'ar' ? 'تم بنجاح' : 'Success');
    show(
      title: titleText,
      message: message,
      icon: icon ?? Icons.check_rounded,
      accentColor: const Color(0xFF10B981),
    );
  }

  static void error(String message, {String? title}) {
    final titleText = title ?? (Get.locale?.languageCode == 'ar' ? 'تنبيه خطأ' : 'Error');
    show(
      title: titleText,
      message: message,
      icon: Icons.error_outline_rounded,
      accentColor: const Color(0xFFEF4444),
      duration: const Duration(seconds: 4),
    );
  }

  static void info(String message, {String? title, IconData? icon}) {
    final titleText = title ?? (Get.locale?.languageCode == 'ar' ? 'تنبيه' : 'Info');
    show(
      title: titleText,
      message: message,
      icon: icon ?? Icons.info_outline_rounded,
      accentColor: const Color(0xFFFF7A00),
    );
  }

  static void showSuccess(String message) => success(message);
  static void showError(String message) => error(message);
  static void showInfo(String message) => info(message);
}
