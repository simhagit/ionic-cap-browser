/// Privacy and data-masking utilities for VivahBandhan.
///
/// These helpers ensure that personally identifiable information (PII) is
/// revealed only when the viewer has appropriate access rights.
class PrivacyUtils {
  PrivacyUtils._();

  // ---------------------------------------------------------------------------
  // Phone number masking
  // ---------------------------------------------------------------------------

  /// Masks an Indian phone number, revealing only the last 4 digits.
  ///
  /// Examples:
  /// - `9876543210`   =>  `******3210`
  /// - `+919876543210` =>  `+91******3210`
  static String maskPhoneNumber(String phoneNumber) {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[\s\-()]'), '');

    if (cleaned.startsWith('+91') && cleaned.length >= 13) {
      return '+91${'*' * (cleaned.length - 7)}${cleaned.substring(cleaned.length - 4)}';
    }

    if (cleaned.length <= 4) return cleaned;

    final visible = cleaned.substring(cleaned.length - 4);
    final masked = '*' * (cleaned.length - 4);
    return '$masked$visible';
  }

  // ---------------------------------------------------------------------------
  // Email masking
  // ---------------------------------------------------------------------------

  /// Masks an email address, showing the first 2 characters of the local part
  /// and the full domain.
  ///
  /// Examples:
  /// - `rahul.sharma@gmail.com` => `ra***@gmail.com`
  /// - `a@example.com`          => `a***@example.com`
  static String maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;

    final local = parts[0];
    final domain = parts[1];

    if (local.length <= 2) {
      return '${local}***@$domain';
    }

    final visible = local.substring(0, 2);
    return '$visible${'*' * (local.length - 2)}@$domain';
  }

  // ---------------------------------------------------------------------------
  // Contact visibility rules
  // ---------------------------------------------------------------------------

  /// Determines whether the viewer should see the full contact details
  /// (phone number & email) of a profile.
  ///
  /// Contact details are shown when **all** of the following are true:
  /// 1. The viewer has an active premium membership, **or** the profile owner
  ///    has explicitly allowed free users to see contacts.
  /// 2. There is a mutual interest (both sides have expressed interest).
  ///
  /// Parameters:
  /// - [isViewerPremium]: `true` if the viewing user holds a paid plan.
  /// - [hasMutualInterest]: `true` if both users have liked / accepted each
  ///   other.
  /// - [profileAllowsFreeContact]: `true` if the profile owner has opted to
  ///   share contact details with all members (default `false`).
  static bool shouldShowContactDetails({
    required bool isViewerPremium,
    required bool hasMutualInterest,
    bool profileAllowsFreeContact = false,
  }) {
    if (!hasMutualInterest) return false;

    return isViewerPremium || profileAllowsFreeContact;
  }

  // ---------------------------------------------------------------------------
  // Photo visibility rules
  // ---------------------------------------------------------------------------

  /// Determines whether photos should be displayed to the viewer.
  ///
  /// Parameters:
  /// - [photoVisibility]: the profile owner's photo privacy setting.
  /// - [isViewerPremium]: `true` if the viewing user holds a paid plan.
  /// - [hasViewerSentInterest]: `true` if the viewer has sent an interest
  ///   request to the profile owner.
  /// - [hasMutualInterest]: `true` if both users have accepted each other.
  /// - [isPhotoPasswordProtected]: `true` if the profile owner has locked
  ///   photos behind a separate password.
  /// - [hasPhotoAccessGranted]: `true` if the profile owner has explicitly
  ///   granted photo access to this viewer.
  static bool shouldShowPhotos({
    required PhotoVisibility photoVisibility,
    required bool isViewerPremium,
    bool hasViewerSentInterest = false,
    bool hasMutualInterest = false,
    bool isPhotoPasswordProtected = false,
    bool hasPhotoAccessGranted = false,
  }) {
    // If photos are password-protected, only show if access was granted.
    if (isPhotoPasswordProtected) {
      return hasPhotoAccessGranted;
    }

    switch (photoVisibility) {
      case PhotoVisibility.everyone:
        return true;

      case PhotoVisibility.premiumOnly:
        return isViewerPremium;

      case PhotoVisibility.mutualInterestOnly:
        return hasMutualInterest;

      case PhotoVisibility.interestSentOnly:
        return hasMutualInterest || hasViewerSentInterest;

      case PhotoVisibility.nobody:
        return hasPhotoAccessGranted;
    }
  }

  // ---------------------------------------------------------------------------
  // Generic text masking
  // ---------------------------------------------------------------------------

  /// Masks a generic string by revealing only the first [revealCount]
  /// characters and replacing the rest with asterisks.
  static String maskString(String value, {int revealCount = 2}) {
    if (value.length <= revealCount) return value;

    return '${value.substring(0, revealCount)}${'*' * (value.length - revealCount)}';
  }
}

/// Photo visibility preferences set by the profile owner.
enum PhotoVisibility {
  /// Visible to all registered members.
  everyone,

  /// Visible only to premium (paid) members.
  premiumOnly,

  /// Visible only after mutual interest is established.
  mutualInterestOnly,

  /// Visible to anyone who has sent an interest request.
  interestSentOnly,

  /// Hidden from everyone unless explicit access is granted.
  nobody,
}
