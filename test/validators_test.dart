import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validateName', () {
    test('rejects null', () {
      expect(validateName(null), 'Please enter your name');
    });

    test('rejects an empty or blank name', () {
      expect(validateName(''), 'Please enter your name');
      expect(validateName('   '), 'Please enter your name');
    });

    test('rejects a name with fewer than 3 characters', () {
      expect(validateName('Al'), 'Name must have at least 3 characters');
    });

    test('accepts a name with 3 or more characters', () {
      expect(validateName('Ali'), isNull);
      expect(validateName('  Siti Aminah  '), isNull);
    });
  });

  group('validateEmail', () {
    test('rejects null, empty or blank email', () {
      expect(validateEmail(null), 'Please enter your email');
      expect(validateEmail(''), 'Please enter your email');
      expect(validateEmail('   '), 'Please enter your email');
    });

    test('rejects an invalid email address', () {
      expect(validateEmail('ali'), 'Enter a valid email address');
      expect(validateEmail('ali@'), 'Enter a valid email address');
      expect(validateEmail('ali@gmail'), 'Enter a valid email address');
      expect(validateEmail('ali@gmail.'), 'Enter a valid email address');
      expect(validateEmail('@gmail.com'), 'Enter a valid email address');
    });

    test('accepts a valid email address', () {
      expect(validateEmail('ali@gmail.com'), isNull);
    });
  });

  group('validatePhone', () {
    test('rejects null', () {
      expect(validatePhone(null), 'Please enter your phone number');
    });

    test('rejects an empty or blank phone number', () {
      expect(validatePhone(''), 'Please enter your phone number');
      expect(validatePhone('   '), 'Please enter your phone number');
    });

    test('rejects a phone number with invalid length or characters', () {
      expect(validatePhone('12345'), 'Use 10 or 11 digits, numbers only');
      expect(
        validatePhone('012345678901'),
        'Use 10 or 11 digits, numbers only',
      );
      expect(validatePhone('01234abcde'), 'Use 10 or 11 digits, numbers only');
    });

    test('accepts a phone number with 10 or 11 digits', () {
      expect(validatePhone('0123456789'), isNull);
      expect(validatePhone('01234567890'), isNull);
    });
  });

  group('validateCheckIn', () {
    test('rejects null', () {
      expect(validateCheckIn(null), 'Choose a check-in date');
    });

    test('accepts a non-null date', () {
      expect(validateCheckIn(DateTime.now()), isNull);
    });
  });

  group('validateAgreement', () {
    test('rejects false', () {
      expect(validateAgreement(false), 'Please accept the hotel policy');
    });

    test('accepts true', () {
      expect(validateAgreement(true), isNull);
    });
  });
}
