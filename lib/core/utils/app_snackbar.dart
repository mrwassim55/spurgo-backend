import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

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

  static void success(String message) {
    final titleText = Get.locale?.languageCode == 'ar' ? 'نجاح' : 'Success';
    final translatedMsg = _translate(message);

    Get.snackbar(
      '',
      '',
      titleText: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFF16A34A).withOpacity(0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF16A34A), size: 18),
          ),
          const SizedBox(width: 8),
          Text(
            titleText,
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: const Color(0xFF15803D),
            ),
          ),
        ],
      ),
      messageText: Text(
        translatedMsg,
        style: GoogleFonts.cairo(
          fontSize: 12,
          color: const Color(0xFF166534),
          height: 1.3,
        ),
      ),
      backgroundColor: const Color(0xFFF0FDF4),
      borderColor: const Color(0xFFBBF7D0),
      borderWidth: 1,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      borderRadius: 6,
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static void error(String message) {
    final titleText = Get.locale?.languageCode == 'ar' ? 'تنبيه خطأ' : 'Error';
    final translatedMsg = _translate(message);

    Get.snackbar(
      '',
      '',
      titleText: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444).withOpacity(0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 18),
          ),
          const SizedBox(width: 8),
          Text(
            titleText,
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: const Color(0xFF991B1B),
            ),
          ),
        ],
      ),
      messageText: Text(
        translatedMsg,
        style: GoogleFonts.cairo(
          fontSize: 12,
          color: const Color(0xFF991B1B),
          height: 1.3,
        ),
      ),
      backgroundColor: const Color(0xFFFEF2F2),
      borderColor: const Color(0xFFFEE2E2),
      borderWidth: 1,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 4),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      borderRadius: 6,
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static void info(String message) {
    final titleText = Get.locale?.languageCode == 'ar' ? 'تنبيه' : 'Info';
    final translatedMsg = _translate(message);

    Get.snackbar(
      '',
      '',
      titleText: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFFF7A00).withOpacity(0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.info_outline_rounded, color: Color(0xFFFF7A00), size: 18),
          ),
          const SizedBox(width: 8),
          Text(
            titleText,
            style: GoogleFonts.cairo(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: const Color(0xFFC2410C),
            ),
          ),
        ],
      ),
      messageText: Text(
        translatedMsg,
        style: GoogleFonts.cairo(
          fontSize: 12,
          color: const Color(0xFF9A3412),
          height: 1.3,
        ),
      ),
      backgroundColor: const Color(0xFFFFF7ED),
      borderColor: const Color(0xFFFFEDD5),
      borderWidth: 1,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      borderRadius: 6,
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static void showSuccess(String message) => success(message);
  static void showError(String message) => error(message);
  static void showInfo(String message) => info(message);
}
