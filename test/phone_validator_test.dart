import 'package:flutter_test/flutter_test.dart';
import 'package:spurgo/core/utils/phone_validator.dart';

void main() {
  group('PhoneValidator Tests', () {
    test('Tunisia (+216) validation', () {
      expect(PhoneValidator.validate('+216', '28555111'), null); // Valid 8 digits
      expect(PhoneValidator.validate('+216', '28 555 111'), null); // Valid with spaces
      expect(PhoneValidator.validate('+216', '2855511'), isNotNull); // Invalid 7 digits
      expect(PhoneValidator.validate('+216', '285551112'), isNotNull); // Invalid 9 digits
    });

    test('Libya (+218) validation', () {
      expect(PhoneValidator.validate('+218', '912345678'), null); // Valid 9 digits
      expect(PhoneValidator.validate('+218', '91234567'), isNotNull); // Invalid 8 digits
      expect(PhoneValidator.validate('+218', '0912345678'), null); // local leading 0 accepted
      expect(PhoneValidator.validate('+218', '4322134566'), isNotNull); // 10 digits without the 0
    });

    test('UK (+44) validation', () {
      expect(PhoneValidator.validate('+44', '7911123456'), null); // Valid 10 digits
      expect(PhoneValidator.validate('+44', '07911123456'), null); // Valid leading 0 stripped
      expect(PhoneValidator.validate('+44', '791112345'), isNotNull); // Invalid 9 digits
    });

    test('France (+33) validation', () {
      expect(PhoneValidator.validate('+33', '612345678'), null); // Valid 9 digits
      expect(PhoneValidator.validate('+33', '0612345678'), null); // Valid leading 0 stripped
      expect(PhoneValidator.validate('+33', '61234567'), isNotNull); // Invalid 8 digits
    });

    test('Germany (+49) validation', () {
      expect(PhoneValidator.validate('+49', '1701234567'), null); // Valid 10 digits
      expect(PhoneValidator.validate('+49', '017012345678'), null); // Valid 11 digits (with leading 0 stripped)
      expect(PhoneValidator.validate('+49', '17012345'), isNotNull); // Invalid 8 digits
    });

    test('Morocco (+212) validation', () {
      expect(PhoneValidator.validate('+212', '612345678'), null); // Valid 9 digits
      expect(PhoneValidator.validate('+212', '0612345678'), null); // Valid leading 0 stripped
      expect(PhoneValidator.validate('+212', '6123456'), isNotNull); // Invalid 7 digits
    });

    test('Algeria (+213) validation', () {
      expect(PhoneValidator.validate('+213', '512345678'), null); // Valid 9 digits
      expect(PhoneValidator.validate('+213', '0512345678'), null); // Valid leading 0 stripped
      expect(PhoneValidator.validate('+213', '5123456'), isNotNull); // Invalid 7 digits
    });

    test('Egypt (+20) validation', () {
      expect(PhoneValidator.validate('+20', '1012345678'), null); // Valid 10 digits
      expect(PhoneValidator.validate('+20', '01012345678'), null); // Valid leading 0 stripped
      expect(PhoneValidator.validate('+20', '101234567'), isNotNull); // Invalid 9 digits
    });

    test('USA (+1) validation', () {
      expect(PhoneValidator.validate('+1', '2025550143'), null); // Valid 10 digits
      expect(PhoneValidator.validate('+1', '12025550143'), null); // Valid 11 digits (with leading 1 stripped)
      expect(PhoneValidator.validate('+1', '202555014'), isNotNull); // Invalid 9 digits
    });

    test('Fallback other countries', () {
      expect(PhoneValidator.validate('+93', '91234567'), null); // Valid 8 digits (within 7-15)
      expect(PhoneValidator.validate('+93', '91'), isNotNull); // Invalid < 7
    });
  });
}
