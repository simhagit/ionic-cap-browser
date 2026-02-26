import 'package:intl/intl.dart';

/// Date and age-related utility functions for VivahBandhan.
class AppDateUtils {
  AppDateUtils._();

  // ---------------------------------------------------------------------------
  // Age calculation
  // ---------------------------------------------------------------------------

  /// Calculates the completed age in years from a [birthDate] to an optional
  /// [referenceDate] (defaults to today).
  ///
  /// Returns `null` if [birthDate] is in the future relative to [referenceDate].
  static int? calculateAge(DateTime birthDate, {DateTime? referenceDate}) {
    final today = referenceDate ?? DateTime.now();

    if (birthDate.isAfter(today)) return null;

    int age = today.year - birthDate.year;

    // If the birthday hasn't occurred yet this year, subtract one.
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }

    return age;
  }

  // ---------------------------------------------------------------------------
  // Date formatting
  // ---------------------------------------------------------------------------

  /// Formats a [DateTime] into the given [pattern].
  ///
  /// Common patterns:
  /// - `'dd MMM yyyy'`  =>  `23 Feb 2026`
  /// - `'dd/MM/yyyy'`   =>  `23/02/2026`
  /// - `'yyyy-MM-dd'`   =>  `2026-02-23`
  /// - `'MMMM dd, yyyy'` => `February 23, 2026`
  /// - `'EEE, dd MMM'`  =>  `Mon, 23 Feb`
  static String formatDate(DateTime date, {String pattern = 'dd MMM yyyy'}) {
    return DateFormat(pattern).format(date);
  }

  /// Formats a date as a short human-readable string (e.g. `23 Feb 2026`).
  static String formatShort(DateTime date) =>
      DateFormat('dd MMM yyyy').format(date);

  /// Formats a date as `dd/MM/yyyy` (Indian conventional style).
  static String formatIndian(DateTime date) =>
      DateFormat('dd/MM/yyyy').format(date);

  /// Formats a date as ISO-8601 (`yyyy-MM-dd`).
  static String formatIso(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(date);

  /// Formats a date as a long human-readable string (e.g. `23 February 2026`).
  static String formatLong(DateTime date) =>
      DateFormat('dd MMMM yyyy').format(date);

  /// Formats a date with the day of the week (e.g. `Monday, 23 Feb 2026`).
  static String formatWithDay(DateTime date) =>
      DateFormat('EEEE, dd MMM yyyy').format(date);

  /// Formats a date-time with time component (e.g. `23 Feb 2026, 10:30 AM`).
  static String formatWithTime(DateTime dateTime) =>
      DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);

  /// Formats only the time part (e.g. `10:30 AM`).
  static String formatTime(DateTime dateTime) =>
      DateFormat('hh:mm a').format(dateTime);

  /// Returns a relative description such as "Today", "Yesterday", or a
  /// formatted date for older dates.
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    final difference = today.difference(dateOnly).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    if (difference < 7) return '${difference} days ago';
    return formatShort(date);
  }

  // ---------------------------------------------------------------------------
  // Birth date validation
  // ---------------------------------------------------------------------------

  /// Checks whether [birthDate] is valid for a matrimony profile.
  ///
  /// Rules:
  /// - Must not be in the future.
  /// - Person must be between 18 and 70 years of age.
  ///
  /// Returns `null` when valid, or an error message.
  static String? isValidBirthDate(DateTime birthDate) {
    final now = DateTime.now();

    if (birthDate.isAfter(now)) {
      return 'Birth date cannot be in the future';
    }

    final age = calculateAge(birthDate);
    if (age == null) {
      return 'Invalid birth date';
    }

    if (age < 18) {
      return 'You must be at least 18 years old to register';
    }

    if (age > 70) {
      return 'Maximum allowed age is 70 years';
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // Age range helpers
  // ---------------------------------------------------------------------------

  /// Returns the birth-date range (earliest, latest) that corresponds to a
  /// given [minAge] and [maxAge] as of [referenceDate] (defaults to today).
  ///
  /// Useful for Firestore range queries on the `dateOfBirth` field.
  static ({DateTime earliest, DateTime latest}) getAgeRange({
    required int minAge,
    required int maxAge,
    DateTime? referenceDate,
  }) {
    final today = referenceDate ?? DateTime.now();

    // A person of [maxAge] years was born *at latest* on this date:
    final earliest = DateTime(today.year - maxAge - 1, today.month, today.day + 1);

    // A person of [minAge] years was born *at earliest* on this date:
    final latest = DateTime(today.year - minAge, today.month, today.day);

    return (earliest: earliest, latest: latest);
  }

  /// Returns a display-friendly age range string (e.g. `"25 - 30 yrs"`).
  static String formatAgeRange(int minAge, int maxAge) {
    return '$minAge - $maxAge yrs';
  }

  // ---------------------------------------------------------------------------
  // Parsing helpers
  // ---------------------------------------------------------------------------

  /// Attempts to parse a date string from multiple common formats.
  ///
  /// Returns `null` if none of the formats match.
  static DateTime? tryParse(String value) {
    final formats = [
      'yyyy-MM-dd',
      'dd/MM/yyyy',
      'dd-MM-yyyy',
      'dd MMM yyyy',
      'dd MMMM yyyy',
      'MM/dd/yyyy',
    ];

    for (final fmt in formats) {
      try {
        return DateFormat(fmt).parseStrict(value);
      } catch (_) {
        // Try next format.
      }
    }

    return DateTime.tryParse(value);
  }
}
