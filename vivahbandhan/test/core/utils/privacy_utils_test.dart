import 'package:flutter_test/flutter_test.dart';
import 'package:vivahbandhan/core/utils/privacy_utils.dart';

void main() {
  // ===========================================================================
  // maskPhoneNumber
  // ===========================================================================

  group('PrivacyUtils.maskPhoneNumber', () {
    test('masks a 10-digit number revealing last 4 digits', () {
      expect(PrivacyUtils.maskPhoneNumber('9876543210'), '******3210');
    });

    test('masks a +91 prefixed number keeping prefix visible', () {
      expect(PrivacyUtils.maskPhoneNumber('+919876543210'), '+91******3210');
    });

    test('handles number with spaces', () {
      final result = PrivacyUtils.maskPhoneNumber('98765 43210');
      // After stripping spaces -> 9876543210 (10 digits)
      expect(result, '******3210');
    });

    test('handles number with dashes', () {
      final result = PrivacyUtils.maskPhoneNumber('98765-43210');
      expect(result, '******3210');
    });

    test('handles +91 with spaces', () {
      final result = PrivacyUtils.maskPhoneNumber('+91 98765 43210');
      expect(result, '+91******3210');
    });

    test('returns short numbers unchanged when 4 or fewer digits', () {
      expect(PrivacyUtils.maskPhoneNumber('1234'), '1234');
      expect(PrivacyUtils.maskPhoneNumber('12'), '12');
    });

    test('masks a 5-digit number', () {
      expect(PrivacyUtils.maskPhoneNumber('12345'), '*2345');
    });

    test('handles empty string', () {
      expect(PrivacyUtils.maskPhoneNumber(''), '');
    });
  });

  // ===========================================================================
  // maskEmail
  // ===========================================================================

  group('PrivacyUtils.maskEmail', () {
    test('masks email showing first 2 chars and full domain', () {
      expect(
        PrivacyUtils.maskEmail('rahul.sharma@gmail.com'),
        'ra**********@gmail.com',
      );
    });

    test('handles short local part (<= 2 chars)', () {
      expect(PrivacyUtils.maskEmail('a@example.com'), 'a***@example.com');
    });

    test('handles 2-char local part', () {
      expect(PrivacyUtils.maskEmail('ab@example.com'), 'ab***@example.com');
    });

    test('handles 3-char local part', () {
      expect(PrivacyUtils.maskEmail('abc@example.com'), 'ab*@example.com');
    });

    test('preserves full domain including subdomains', () {
      expect(
        PrivacyUtils.maskEmail('user@mail.example.co.in'),
        'us**@mail.example.co.in',
      );
    });

    test('returns input unchanged if no @ sign', () {
      expect(PrivacyUtils.maskEmail('notanemail'), 'notanemail');
    });

    test('handles email with special characters in local part', () {
      expect(
        PrivacyUtils.maskEmail('user+tag@example.com'),
        'us******@example.com',
      );
    });
  });

  // ===========================================================================
  // shouldShowContactDetails
  // ===========================================================================

  group('PrivacyUtils.shouldShowContactDetails', () {
    test('premium viewer with mutual interest -> true', () {
      expect(
        PrivacyUtils.shouldShowContactDetails(
          isViewerPremium: true,
          hasMutualInterest: true,
        ),
        isTrue,
      );
    });

    test('premium viewer without mutual interest -> false', () {
      expect(
        PrivacyUtils.shouldShowContactDetails(
          isViewerPremium: true,
          hasMutualInterest: false,
        ),
        isFalse,
      );
    });

    test('free viewer with mutual interest and no free contact -> false', () {
      expect(
        PrivacyUtils.shouldShowContactDetails(
          isViewerPremium: false,
          hasMutualInterest: true,
        ),
        isFalse,
      );
    });

    test('free viewer with mutual interest and free contact allowed -> true', () {
      expect(
        PrivacyUtils.shouldShowContactDetails(
          isViewerPremium: false,
          hasMutualInterest: true,
          profileAllowsFreeContact: true,
        ),
        isTrue,
      );
    });

    test('free viewer without mutual interest even with free contact -> false', () {
      expect(
        PrivacyUtils.shouldShowContactDetails(
          isViewerPremium: false,
          hasMutualInterest: false,
          profileAllowsFreeContact: true,
        ),
        isFalse,
      );
    });

    test('no mutual interest blocks everyone regardless of premium', () {
      // Even premium + free contact allowed, no mutual interest = false
      expect(
        PrivacyUtils.shouldShowContactDetails(
          isViewerPremium: true,
          hasMutualInterest: false,
          profileAllowsFreeContact: true,
        ),
        isFalse,
      );
    });
  });

  // ===========================================================================
  // shouldShowPhotos
  // ===========================================================================

  group('PrivacyUtils.shouldShowPhotos', () {
    // PhotoVisibility.everyone
    test('everyone visibility -> always true for any viewer', () {
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.everyone,
          isViewerPremium: false,
        ),
        isTrue,
      );
    });

    test('everyone visibility -> true even without interest', () {
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.everyone,
          isViewerPremium: false,
          hasViewerSentInterest: false,
          hasMutualInterest: false,
        ),
        isTrue,
      );
    });

    // PhotoVisibility.premiumOnly
    test('premiumOnly visibility -> true for premium viewer', () {
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.premiumOnly,
          isViewerPremium: true,
        ),
        isTrue,
      );
    });

    test('premiumOnly visibility -> false for free viewer', () {
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.premiumOnly,
          isViewerPremium: false,
        ),
        isFalse,
      );
    });

    // PhotoVisibility.mutualInterestOnly
    test('mutualInterestOnly -> true when mutual interest exists', () {
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.mutualInterestOnly,
          isViewerPremium: false,
          hasMutualInterest: true,
        ),
        isTrue,
      );
    });

    test('mutualInterestOnly -> false with only sent interest', () {
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.mutualInterestOnly,
          isViewerPremium: true,
          hasViewerSentInterest: true,
          hasMutualInterest: false,
        ),
        isFalse,
      );
    });

    // PhotoVisibility.interestSentOnly
    test('interestSentOnly -> true when viewer sent interest', () {
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.interestSentOnly,
          isViewerPremium: false,
          hasViewerSentInterest: true,
        ),
        isTrue,
      );
    });

    test('interestSentOnly -> true with mutual interest too', () {
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.interestSentOnly,
          isViewerPremium: false,
          hasMutualInterest: true,
        ),
        isTrue,
      );
    });

    test('interestSentOnly -> false with no interest at all', () {
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.interestSentOnly,
          isViewerPremium: true,
          hasViewerSentInterest: false,
          hasMutualInterest: false,
        ),
        isFalse,
      );
    });

    // PhotoVisibility.nobody
    test('nobody -> false even for premium viewer', () {
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.nobody,
          isViewerPremium: true,
          hasMutualInterest: true,
        ),
        isFalse,
      );
    });

    test('nobody -> true only when explicit access is granted', () {
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.nobody,
          isViewerPremium: false,
          hasPhotoAccessGranted: true,
        ),
        isTrue,
      );
    });

    // Password-protected photos
    test('password-protected -> false without access grant', () {
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.everyone,
          isViewerPremium: true,
          isPhotoPasswordProtected: true,
          hasPhotoAccessGranted: false,
        ),
        isFalse,
      );
    });

    test('password-protected -> true with access grant', () {
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.nobody,
          isViewerPremium: false,
          isPhotoPasswordProtected: true,
          hasPhotoAccessGranted: true,
        ),
        isTrue,
      );
    });

    test('password-protected overrides visibility setting', () {
      // Even though visibility is "everyone", password protection blocks
      expect(
        PrivacyUtils.shouldShowPhotos(
          photoVisibility: PhotoVisibility.everyone,
          isViewerPremium: true,
          isPhotoPasswordProtected: true,
          hasPhotoAccessGranted: false,
        ),
        isFalse,
      );
    });
  });

  // ===========================================================================
  // maskString
  // ===========================================================================

  group('PrivacyUtils.maskString', () {
    test('masks string revealing first 2 characters by default', () {
      expect(PrivacyUtils.maskString('HelloWorld'), 'He********');
    });

    test('custom revealCount', () {
      expect(PrivacyUtils.maskString('HelloWorld', revealCount: 4), 'Hell******');
    });

    test('returns input unchanged when shorter than revealCount', () {
      expect(PrivacyUtils.maskString('Hi'), 'Hi');
      expect(PrivacyUtils.maskString('H', revealCount: 3), 'H');
    });

    test('handles empty string', () {
      expect(PrivacyUtils.maskString(''), '');
    });
  });
}
