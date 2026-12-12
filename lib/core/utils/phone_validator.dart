import 'package:get/get.dart';
import 'country_codes.dart';

class PhoneValidator {
  PhoneValidator._();

  static Map<String, String> parsePhoneNumber(String? fullNumber) {
    if (fullNumber == null || fullNumber.isEmpty) {
      return {'code': '+218', 'number': ''};
    }
    final sortedCountries = List<Country>.from(countriesList);
    sortedCountries.sort((a, b) => b.code.length.compareTo(a.code.length));
    
    for (var country in sortedCountries) {
      final code = country.code;
      if (fullNumber.startsWith(code)) {
        return {
          'code': code,
          'number': fullNumber.substring(code.length),
        };
      }
    }
    
    if (fullNumber.startsWith('00218')) {
      return {
        'code': '+218',
        'number': fullNumber.substring(5),
      };
    }
    
    return {
      'code': '+218',
      'number': fullNumber,
    };
  }

  /// Validates a phone number based on its country dial code.
  /// The [phoneNumber] should be the local part (without the country prefix).
  /// Returns null if valid, or a localized error message string if invalid.
  static String? validate(String phoneCode, String phoneNumber) {
    final cleaned = phoneNumber.replaceAll(RegExp(r'\s+|-|\(|\)'), '');
    final isAr = Get.locale?.languageCode == 'ar';
    
    // First check if it contains only digits
    if (cleaned.isEmpty) {
      return isAr ? 'يرجى إدخال رقم الهاتف.' : 'Phone number cannot be empty';
    }
    if (!RegExp(r'^\d+$').hasMatch(cleaned)) {
      return isAr ? 'يجب أن يحتوي رقم الهاتف على أرقام فقط.' : 'Phone number must contain digits only';
    }

    switch (phoneCode) {
      case '+216': // Tunisia
        if (cleaned.length != 8) {
          return isAr ? 'يجب أن يتكون رقم الهاتف التونسي من 8 أرقام بالضبط.' : 'Tunisian phone number must be exactly 8 digits';
        }
        break;
      case '+218': // Libya (people often type the local leading 0: 0912345678)
        final local = cleaned.startsWith('0') ? cleaned.substring(1) : cleaned;
        if (local.length != 9) {
          return isAr ? 'يجب أن يتكون رقم الهاتف الليبي من 9 أرقام بالضبط.' : 'Libyan phone number must be exactly 9 digits';
        }
        break;
      case '+44': // UK
        final noLeadingZero = cleaned.startsWith('0') ? cleaned.substring(1) : cleaned;
        if (noLeadingZero.length != 10) {
          return isAr ? 'يجب أن يتكون رقم الهاتف البريطاني من 10 أرقام.' : 'UK phone number must be exactly 10 digits (excluding leading 0)';
        }
        break;
      case '+33': // France
        final noLeadingZero = cleaned.startsWith('0') ? cleaned.substring(1) : cleaned;
        if (noLeadingZero.length != 9) {
          return isAr ? 'يجب أن يتكون رقم الهاتف الفرنسي من 9 أرقام.' : 'French phone number must be exactly 9 digits (excluding leading 0)';
        }
        break;
      case '+49': // Germany
        final noLeadingZero = cleaned.startsWith('0') ? cleaned.substring(1) : cleaned;
        if (noLeadingZero.length < 10 || noLeadingZero.length > 11) {
          return isAr ? 'يجب أن يتكون رقم الهاتف الألماني من 10 أو 11 رقم.' : 'German phone number must be 10 or 11 digits (excluding leading 0)';
        }
        break;
      case '+212': // Morocco
        final noLeadingZero = cleaned.startsWith('0') ? cleaned.substring(1) : cleaned;
        if (noLeadingZero.length != 9) {
          return isAr ? 'يجب أن يتكون رقم الهاتف المغربي من 9 أرقام.' : 'Moroccan phone number must be exactly 9 digits (excluding leading 0)';
        }
        break;
      case '+213': // Algeria
        final noLeadingZero = cleaned.startsWith('0') ? cleaned.substring(1) : cleaned;
        if (noLeadingZero.length != 9) {
          return isAr ? 'يجب أن يتكون رقم الهاتف الجزائري من 9 أرقام.' : 'Algerian phone number must be exactly 9 digits (excluding leading 0)';
        }
        break;
      case '+20': // Egypt
        final noLeadingZero = cleaned.startsWith('0') ? cleaned.substring(1) : cleaned;
        if (noLeadingZero.length != 10) {
          return isAr ? 'يجب أن يتكون رقم الهاتف المصري من 10 أرقام.' : 'Egyptian phone number must be exactly 10 digits (excluding leading 0)';
        }
        break;
      case '+1': // USA / Canada
        final noLeadingZero = cleaned.startsWith('1') && cleaned.length == 11 ? cleaned.substring(1) : cleaned;
        if (noLeadingZero.length != 10) {
          return isAr ? 'يجب أن يتكون رقم الهاتف الأمريكي من 10 أرقام.' : 'US phone number must be exactly 10 digits';
        }
        break;
      default:
        if (cleaned.length < 7 || cleaned.length > 15) {
          return isAr ? 'يجب أن يتكون رقم الهاتف من 7 إلى 15 رقم.' : 'Phone number must be between 7 and 15 digits';
        }
    }
    return null;
  }
}
