import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'partner_preference.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

/// The main user profile entity for the VivahBandhan matrimony platform.
///
/// Contains every piece of information a user enters during profile creation
/// plus system-managed metadata such as verification flags and timestamps.
@freezed
class UserProfile with _$UserProfile {
  const UserProfile._();

  const factory UserProfile({
    // ════════════════════════════════════════════════════════════════════
    // Basic Info
    // ════════════════════════════════════════════════════════════════════
    /// Firebase Auth UID.
    required String uid,

    /// Public-facing profile ID (format: VB + 7 digits, e.g. VB1234567).
    required String profileId,

    /// Full legal name.
    required String fullName,

    /// Date of birth.
    required DateTime dateOfBirth,

    /// Calculated age in years.
    required int age,

    /// Gender.
    required Gender gender,

    /// Height in centimetres.
    required double heightInCm,

    /// Weight in kilograms (optional).
    double? weightInKg,

    /// Current marital status.
    required MaritalStatus maritalStatus,

    /// Number of children from a previous marriage (if any).
    int? numberOfChildren,

    /// Body type / build.
    required BodyType bodyType,

    /// Skin complexion.
    required Complexion complexion,

    /// Physical ability status.
    required PhysicalStatus physicalStatus,

    // ════════════════════════════════════════════════════════════════════
    // Religious & Community
    // ════════════════════════════════════════════════════════════════════
    required Religion religion,
    required String caste,
    required String subCaste,
    String? gothram,
    @Default(false) bool casteNoBar,
    required String motherTongue,
    String? dosham,

    // ════════════════════════════════════════════════════════════════════
    // Education & Career
    // ════════════════════════════════════════════════════════════════════
    required Education education,
    required String educationDetail,
    String? college,
    required String occupation,
    String? employerName,
    required AnnualIncome annualIncome,
    String? workingLocation,

    // ════════════════════════════════════════════════════════════════════
    // Location
    // ════════════════════════════════════════════════════════════════════
    required String country,
    required String state,
    required String city,
    String? nativePlace,
    required Citizenship citizenship,
    ResidencyStatus? residencyStatus,

    // ════════════════════════════════════════════════════════════════════
    // Family Details
    // ════════════════════════════════════════════════════════════════════
    required FamilyType familyType,
    required FamilyStatus familyStatus,
    required FamilyValues familyValues,
    required String fatherOccupation,
    required String motherOccupation,
    required int brothers,
    required int brothersMarried,
    required int sisters,
    required int sistersMarried,
    String? familyDescription,

    // ════════════════════════════════════════════════════════════════════
    // Horoscope
    // ════════════════════════════════════════════════════════════════════
    @Default(false) bool horoscopeAvailable,
    String? rashi,
    String? nakshatra,
    String? pada,
    String? manglik,
    String? birthTime,
    String? birthPlace,

    // ════════════════════════════════════════════════════════════════════
    // Lifestyle
    // ════════════════════════════════════════════════════════════════════
    required DietPreference diet,
    required SmokingHabit smoking,
    required DrinkingHabit drinking,

    // ════════════════════════════════════════════════════════════════════
    // About
    // ════════════════════════════════════════════════════════════════════
    required String aboutMe,
    required String partnerExpectations,

    // ════════════════════════════════════════════════════════════════════
    // Photos
    // ════════════════════════════════════════════════════════════════════
    @Default([]) List<String> photoUrls,
    String? profilePhotoUrl,
    @Default(PhotoPrivacy.public_) PhotoPrivacy photoPrivacy,

    // ════════════════════════════════════════════════════════════════════
    // Verification
    // ════════════════════════════════════════════════════════════════════
    @Default(false) bool idVerified,
    @Default(false) bool phoneVerified,
    @Default(false) bool educationVerified,
    @Default(false) bool incomeVerified,
    @Default(false) bool profileManagedByFamily,
    required CreatedBy createdBy,

    // ════════════════════════════════════════════════════════════════════
    // Partner Preferences
    // ════════════════════════════════════════════════════════════════════
    PartnerPreference? partnerPreference,

    // ════════════════════════════════════════════════════════════════════
    // Metadata
    // ════════════════════════════════════════════════════════════════════
    required DateTime createdAt,
    required DateTime lastActive,
    @Default(false) bool isPremium,
    PremiumTier? premiumTier,
    @Default(ProfileStatus.incomplete) ProfileStatus profileStatus,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);

  // ── Convenience getters ──────────────────────────────────────────────

  /// Whether the profile is visible in search results.
  bool get isVisibleInSearch => profileStatus.isVisibleInSearch;

  /// Whether the user has at least one verified attribute.
  bool get hasAnyVerification =>
      idVerified || phoneVerified || educationVerified || incomeVerified;

  /// A display-friendly height string (e.g. "5' 7\"").
  String get heightDisplay {
    final totalInches = heightInCm / 2.54;
    final feet = totalInches ~/ 12;
    final inches = (totalInches % 12).round();
    return "$feet' $inches\"";
  }
}
