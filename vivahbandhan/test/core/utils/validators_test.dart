import 'package:flutter_test/flutter_test.dart';
import 'package:vivahbandhan/core/utils/validators.dart';

void main() {
  // ===========================================================================
  // validatePhoneNumber
  // ===========================================================================

  group('Validators.validatePhoneNumber', () {
    test('returns null for a valid 10-digit number starting with 9', () {
      expect(Validators.validatePhoneNumber('9876543210'), isNull);
    });

    test('returns null for a valid number starting with 6', () {
      expect(Validators.validatePhoneNumber('6123456789'), isNull);
    });

    test('returns null for a valid number starting with 7', () {
      expect(Validators.validatePhoneNumber('7000000000'), isNull);
    });

    test('returns null for a valid number starting with 8', () {
      expect(Validators.validatePhoneNumber('8555555555'), isNull);
    });

    test('returns null for a number with +91 prefix', () {
      expect(Validators.validatePhoneNumber('+919876543210'), isNull);
    });

    test('returns null for a number with 91 prefix (12 digits total)', () {
      expect(Validators.validatePhoneNumber('919876543210'), isNull);
    });

    test('returns null for a number with leading 0 (11 digits)', () {
      expect(Validators.validatePhoneNumber('09876543210'), isNull);
    });

    test('returns null for a number with spaces and dashes', () {
      expect(Validators.validatePhoneNumber('98765-43210'), isNull);
      expect(Validators.validatePhoneNumber('98765 43210'), isNull);
      expect(Validators.validatePhoneNumber('+91 98765 43210'), isNull);
    });

    test('returns error for empty string', () {
      expect(Validators.validatePhoneNumber(''), isNotNull);
      expect(Validators.validatePhoneNumber(''), 'Phone number is required');
    });

    test('returns error for null', () {
      expect(Validators.validatePhoneNumber(null), 'Phone number is required');
    });

    test('returns error for whitespace only', () {
      expect(Validators.validatePhoneNumber('   '), 'Phone number is required');
    });

    test('returns error for number starting with 5 (invalid Indian prefix)', () {
      expect(
        Validators.validatePhoneNumber('5123456789'),
        'Please enter a valid Indian mobile number',
      );
    });

    test('returns error for number starting with 0 (digit itself)', () {
      expect(
        Validators.validatePhoneNumber('0123456789'),
        'Please enter a valid Indian mobile number',
      );
    });

    test('returns error for too few digits', () {
      expect(
        Validators.validatePhoneNumber('987654'),
        'Phone number must be 10 digits',
      );
    });

    test('returns error for too many digits', () {
      expect(
        Validators.validatePhoneNumber('98765432101'),
        'Phone number must be 10 digits',
      );
    });

    test('returns error for alphabetic input', () {
      expect(
        Validators.validatePhoneNumber('abcdefghij'),
        isNotNull,
      );
    });
  });

  // ===========================================================================
  // validateEmail
  // ===========================================================================

  group('Validators.validateEmail', () {
    test('returns null for a valid simple email', () {
      expect(Validators.validateEmail('user@example.com'), isNull);
    });

    test('returns null for an email with dots in local part', () {
      expect(Validators.validateEmail('rahul.sharma@gmail.com'), isNull);
    });

    test('returns null for an email with plus addressing', () {
      expect(Validators.validateEmail('user+tag@example.com'), isNull);
    });

    test('returns null for an email with subdomain', () {
      expect(Validators.validateEmail('user@mail.example.co.in'), isNull);
    });

    test('returns error for empty string', () {
      expect(Validators.validateEmail(''), 'Email address is required');
    });

    test('returns error for null', () {
      expect(Validators.validateEmail(null), 'Email address is required');
    });

    test('returns error for whitespace only', () {
      expect(Validators.validateEmail('   '), 'Email address is required');
    });

    test('returns error for missing @ sign', () {
      expect(
        Validators.validateEmail('userexample.com'),
        'Please enter a valid email address',
      );
    });

    test('returns error for missing domain', () {
      expect(
        Validators.validateEmail('user@'),
        'Please enter a valid email address',
      );
    });

    test('returns error for missing local part', () {
      expect(
        Validators.validateEmail('@example.com'),
        'Please enter a valid email address',
      );
    });

    test('returns error for double @ sign', () {
      expect(
        Validators.validateEmail('user@@example.com'),
        'Please enter a valid email address',
      );
    });

    test('returns error for missing TLD', () {
      expect(
        Validators.validateEmail('user@example'),
        'Please enter a valid email address',
      );
    });

    test('returns error when email exceeds 254 characters', () {
      final longLocal = 'a' * 245;
      final email = '$longLocal@test.com';
      expect(
        Validators.validateEmail(email),
        'Email address is too long',
      );
    });
  });

  // ===========================================================================
  // validateName
  // ===========================================================================

  group('Validators.validateName', () {
    test('returns null for a valid name', () {
      expect(Validators.validateName('Rahul Sharma'), isNull);
    });

    test('returns null for a name with hyphens', () {
      expect(Validators.validateName('Mary-Jane'), isNull);
    });

    test('returns null for a name with apostrophe', () {
      expect(Validators.validateName("O'Brien"), isNull);
    });

    test('returns null for a name with periods', () {
      expect(Validators.validateName('Dr. Singh'), isNull);
    });

    test('returns null for a two-character name (minimum)', () {
      expect(Validators.validateName('Li'), isNull);
    });

    test('returns error for empty string', () {
      expect(Validators.validateName(''), 'Name is required');
    });

    test('returns error for null', () {
      expect(Validators.validateName(null), 'Name is required');
    });

    test('returns error for whitespace only', () {
      expect(Validators.validateName('   '), 'Name is required');
    });

    test('returns error for a single character name', () {
      expect(
        Validators.validateName('A'),
        'Name must be at least 2 characters',
      );
    });

    test('returns error for a name longer than 50 characters', () {
      final longName = 'A' * 51;
      expect(
        Validators.validateName(longName),
        'Name must be at most 50 characters',
      );
    });

    test('returns error for name with digits', () {
      expect(
        Validators.validateName('Rahul123'),
        'Name contains invalid characters',
      );
    });

    test('returns error for name with special symbols', () {
      expect(
        Validators.validateName('Rahul@Sharma'),
        'Name contains invalid characters',
      );
    });

    test('returns null for a name exactly 50 characters', () {
      final name50 = 'A' * 50;
      expect(Validators.validateName(name50), isNull);
    });
  });

  // ===========================================================================
  // validateAge
  // ===========================================================================

  group('Validators.validateAge', () {
    test('returns null for age 18 (minimum)', () {
      expect(Validators.validateAge(18), isNull);
    });

    test('returns null for age 70 (maximum)', () {
      expect(Validators.validateAge(70), isNull);
    });

    test('returns null for age 25 (typical)', () {
      expect(Validators.validateAge(25), isNull);
    });

    test('returns null for age 45', () {
      expect(Validators.validateAge(45), isNull);
    });

    test('returns error for null', () {
      expect(Validators.validateAge(null), 'Age is required');
    });

    test('returns error for age 17 (below minimum)', () {
      expect(Validators.validateAge(17), 'Minimum age is 18 years');
    });

    test('returns error for age 0', () {
      expect(Validators.validateAge(0), 'Minimum age is 18 years');
    });

    test('returns error for negative age', () {
      expect(Validators.validateAge(-1), 'Minimum age is 18 years');
    });

    test('returns error for age 71 (above maximum)', () {
      expect(Validators.validateAge(71), 'Maximum age is 70 years');
    });

    test('returns error for age 100', () {
      expect(Validators.validateAge(100), 'Maximum age is 70 years');
    });
  });

  group('Validators.validateAgeString', () {
    test('returns null for valid numeric string "25"', () {
      expect(Validators.validateAgeString('25'), isNull);
    });

    test('returns error for non-numeric string', () {
      expect(Validators.validateAgeString('abc'), 'Please enter a valid number');
    });

    test('returns error for empty string', () {
      expect(Validators.validateAgeString(''), 'Age is required');
    });

    test('returns error for null', () {
      expect(Validators.validateAgeString(null), 'Age is required');
    });

    test('delegates to validateAge for range checks', () {
      expect(Validators.validateAgeString('17'), 'Minimum age is 18 years');
      expect(Validators.validateAgeString('71'), 'Maximum age is 70 years');
    });
  });

  // ===========================================================================
  // validateHeight
  // ===========================================================================

  group('Validators.validateHeight', () {
    test('returns null for 120 cm (minimum)', () {
      expect(Validators.validateHeight(120), isNull);
    });

    test('returns null for 220 cm (maximum)', () {
      expect(Validators.validateHeight(220), isNull);
    });

    test('returns null for 170 cm (typical)', () {
      expect(Validators.validateHeight(170), isNull);
    });

    test('returns null for 155.5 cm (fractional)', () {
      expect(Validators.validateHeight(155.5), isNull);
    });

    test('returns error for null', () {
      expect(Validators.validateHeight(null), 'Height is required');
    });

    test('returns error for height below 120 cm', () {
      expect(
        Validators.validateHeight(119.9),
        'Height must be at least 120 cm',
      );
    });

    test('returns error for height above 220 cm', () {
      expect(
        Validators.validateHeight(220.1),
        'Height must be at most 220 cm',
      );
    });
  });

  group('Validators.validateHeightString', () {
    test('returns null for valid numeric string', () {
      expect(Validators.validateHeightString('170'), isNull);
    });

    test('returns error for non-numeric string', () {
      expect(
        Validators.validateHeightString('tall'),
        'Please enter a valid number',
      );
    });

    test('returns error for empty string', () {
      expect(Validators.validateHeightString(''), 'Height is required');
    });

    test('returns error for null', () {
      expect(Validators.validateHeightString(null), 'Height is required');
    });
  });

  // ===========================================================================
  // validateProfileId
  // ===========================================================================

  group('Validators.validateProfileId', () {
    test('returns null for a valid profile ID "VB1234567"', () {
      expect(Validators.validateProfileId('VB1234567'), isNull);
    });

    test('returns null for lowercase "vb1234567" (case insensitive)', () {
      expect(Validators.validateProfileId('vb1234567'), isNull);
    });

    test('returns null for mixed case "Vb1234567"', () {
      expect(Validators.validateProfileId('Vb1234567'), isNull);
    });

    test('returns null for "VB0000000"', () {
      expect(Validators.validateProfileId('VB0000000'), isNull);
    });

    test('returns null for "VB9999999"', () {
      expect(Validators.validateProfileId('VB9999999'), isNull);
    });

    test('returns error for empty string', () {
      expect(Validators.validateProfileId(''), 'Profile ID is required');
    });

    test('returns error for null', () {
      expect(Validators.validateProfileId(null), 'Profile ID is required');
    });

    test('returns error when prefix is wrong', () {
      expect(
        Validators.validateProfileId('AB1234567'),
        contains('VB followed by 7 digits'),
      );
    });

    test('returns error when digits are less than 7', () {
      expect(
        Validators.validateProfileId('VB123456'),
        contains('VB followed by 7 digits'),
      );
    });

    test('returns error when digits are more than 7', () {
      expect(
        Validators.validateProfileId('VB12345678'),
        contains('VB followed by 7 digits'),
      );
    });

    test('returns error for digits only (no VB prefix)', () {
      expect(
        Validators.validateProfileId('1234567'),
        contains('VB followed by 7 digits'),
      );
    });

    test('returns error for VB with letters instead of digits', () {
      expect(
        Validators.validateProfileId('VBabcdefg'),
        contains('VB followed by 7 digits'),
      );
    });
  });

  // ===========================================================================
  // validatePassword
  // ===========================================================================

  group('Validators.validatePassword', () {
    test('returns null for a valid strong password', () {
      expect(Validators.validatePassword('Passw0rd!'), isNull);
    });

    test('returns error for empty string', () {
      expect(Validators.validatePassword(''), 'Password is required');
    });

    test('returns error for null', () {
      expect(Validators.validatePassword(null), 'Password is required');
    });

    test('returns error for password shorter than 8 characters', () {
      expect(
        Validators.validatePassword('Pa1!'),
        'Password must be at least 8 characters',
      );
    });

    test('returns error for password longer than 64 characters', () {
      expect(
        Validators.validatePassword('A' * 60 + 'a1!aa'),
        'Password must be at most 64 characters',
      );
    });

    test('returns error for missing uppercase letter', () {
      expect(
        Validators.validatePassword('password1!'),
        'Password must contain at least one uppercase letter',
      );
    });

    test('returns error for missing lowercase letter', () {
      expect(
        Validators.validatePassword('PASSWORD1!'),
        'Password must contain at least one lowercase letter',
      );
    });

    test('returns error for missing digit', () {
      expect(
        Validators.validatePassword('Password!'),
        'Password must contain at least one digit',
      );
    });

    test('returns error for missing special character', () {
      expect(
        Validators.validatePassword('Password1'),
        'Password must contain at least one special character',
      );
    });
  });
}
