/// Validation utilities for the VivahBandhan matrimony app.
///
/// All validators return `null` when the input is valid, or an error message
/// string describing the validation failure.
class Validators {
  Validators._();

  // ---------------------------------------------------------------------------
  // Phone number
  // ---------------------------------------------------------------------------

  /// Validates an Indian mobile number.
  ///
  /// Accepts formats: `+919876543210`, `919876543210`, `09876543210`,
  /// or plain `9876543210`. The 10-digit number must start with 6-9.
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    // Strip common prefixes and whitespace / dashes
    String cleaned = value.trim().replaceAll(RegExp(r'[\s\-()]'), '');

    if (cleaned.startsWith('+91')) {
      cleaned = cleaned.substring(3);
    } else if (cleaned.startsWith('91') && cleaned.length == 12) {
      cleaned = cleaned.substring(2);
    } else if (cleaned.startsWith('0') && cleaned.length == 11) {
      cleaned = cleaned.substring(1);
    }

    if (cleaned.length != 10) {
      return 'Phone number must be 10 digits';
    }

    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(cleaned)) {
      return 'Please enter a valid Indian mobile number';
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // Email
  // ---------------------------------------------------------------------------

  /// Validates an email address using a reasonable RFC-5322 subset pattern.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }

    final email = value.trim();

    // Standard email regex — intentionally readable rather than exhaustive.
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    if (email.length > 254) {
      return 'Email address is too long';
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // Name
  // ---------------------------------------------------------------------------

  /// Validates a person's name.
  ///
  /// Allows Unicode letters (for Indian scripts), spaces, hyphens, periods,
  /// and apostrophes. Minimum 2, maximum 50 characters.
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }

    final name = value.trim();

    if (name.length < 2) {
      return 'Name must be at least 2 characters';
    }

    if (name.length > 50) {
      return 'Name must be at most 50 characters';
    }

    // Allow Unicode letters, spaces, hyphens, periods, and apostrophes.
    if (!RegExp(r"^[\p{L}\s\-.']+$", unicode: true).hasMatch(name)) {
      return 'Name contains invalid characters';
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // Age
  // ---------------------------------------------------------------------------

  /// Validates that the given age falls within the legally and socially
  /// accepted range for an Indian matrimony platform (18-70).
  static String? validateAge(int? value) {
    if (value == null) {
      return 'Age is required';
    }

    if (value < 18) {
      return 'Minimum age is 18 years';
    }

    if (value > 70) {
      return 'Maximum age is 70 years';
    }

    return null;
  }

  /// Convenience overload that parses a [String] first.
  static String? validateAgeString(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Age is required';
    }

    final age = int.tryParse(value.trim());
    if (age == null) {
      return 'Please enter a valid number';
    }

    return validateAge(age);
  }

  // ---------------------------------------------------------------------------
  // Height
  // ---------------------------------------------------------------------------

  /// Validates height in centimetres (120 cm - 220 cm).
  static String? validateHeight(double? value) {
    if (value == null) {
      return 'Height is required';
    }

    if (value < 120) {
      return 'Height must be at least 120 cm';
    }

    if (value > 220) {
      return 'Height must be at most 220 cm';
    }

    return null;
  }

  /// Convenience overload that parses a [String] first.
  static String? validateHeightString(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Height is required';
    }

    final height = double.tryParse(value.trim());
    if (height == null) {
      return 'Please enter a valid number';
    }

    return validateHeight(height);
  }

  // ---------------------------------------------------------------------------
  // Profile ID
  // ---------------------------------------------------------------------------

  /// Validates a VivahBandhan profile ID.
  ///
  /// Expected format: `VB` followed by exactly 7 digits (e.g. `VB1234567`).
  static String? validateProfileId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Profile ID is required';
    }

    final id = value.trim().toUpperCase();

    if (!RegExp(r'^VB\d{7}$').hasMatch(id)) {
      return 'Profile ID must be in the format VB followed by 7 digits (e.g. VB1234567)';
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // Password
  // ---------------------------------------------------------------------------

  /// Validates a password with the following rules:
  /// - At least 8 characters
  /// - At most 64 characters
  /// - At least one uppercase letter
  /// - At least one lowercase letter
  /// - At least one digit
  /// - At least one special character
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (value.length > 64) {
      return 'Password must be at most 64 characters';
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }

    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }

    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one digit';
    }

    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\\/~`]'))) {
      return 'Password must contain at least one special character';
    }

    return null;
  }

  /// Validates that the confirmation password matches the original.
  static String? validateConfirmPassword(String? value, String password) {
    final base = validatePassword(value);
    if (base != null) return base;

    if (value != password) {
      return 'Passwords do not match';
    }

    return null;
  }
}
