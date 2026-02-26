/// Barrel file for all VivahBandhan enums.
///
/// Import this single file to access every enum used across the application:
/// ```dart
/// import 'package:vivahbandhan/core/enums/enums.dart';
/// ```
library;

export 'body_type_enum.dart';
export 'education_enum.dart';
export 'gender_enum.dart';
export 'marital_status_enum.dart';
export 'profile_verification_status.dart';
export 'religion_enum.dart';

// ---------------------------------------------------------------------------
// Additional enums defined in this file
// ---------------------------------------------------------------------------

import 'package:json_annotation/json_annotation.dart';

// ============================================================================
// Complexion
// ============================================================================

/// Skin complexion descriptor commonly used in Indian matrimony profiles.
@JsonEnum(valueField: 'jsonValue')
enum Complexion {
  @JsonValue('veryFair')
  veryFair('veryFair', 'Very Fair'),

  @JsonValue('fair')
  fair('fair', 'Fair'),

  @JsonValue('wheatish')
  wheatish('wheatish', 'Wheatish'),

  @JsonValue('wheatishBrown')
  wheatishBrown('wheatishBrown', 'Wheatish Brown'),

  @JsonValue('dark')
  dark('dark', 'Dark');

  const Complexion(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  static Complexion? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return Complexion.values.cast<Complexion?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// PhysicalStatus
// ============================================================================

/// Physical ability / disability status.
@JsonEnum(valueField: 'jsonValue')
enum PhysicalStatus {
  @JsonValue('normal')
  normal('normal', 'Normal'),

  @JsonValue('physicallyDisabled')
  physicallyDisabled('physicallyDisabled', 'Physically Disabled');

  const PhysicalStatus(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  static PhysicalStatus? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return PhysicalStatus.values.cast<PhysicalStatus?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// AnnualIncome
// ============================================================================

/// Annual income brackets in Indian Rupees (INR).
@JsonEnum(valueField: 'jsonValue')
enum AnnualIncome {
  @JsonValue('notSpecified')
  notSpecified('notSpecified', 'Not Specified'),

  @JsonValue('below1Lakh')
  below1Lakh('below1Lakh', 'Below 1 Lakh'),

  @JsonValue('from1To3Lakh')
  from1To3Lakh('from1To3Lakh', '1 - 3 Lakhs'),

  @JsonValue('from3To5Lakh')
  from3To5Lakh('from3To5Lakh', '3 - 5 Lakhs'),

  @JsonValue('from5To7Lakh')
  from5To7Lakh('from5To7Lakh', '5 - 7 Lakhs'),

  @JsonValue('from7To10Lakh')
  from7To10Lakh('from7To10Lakh', '7 - 10 Lakhs'),

  @JsonValue('from10To15Lakh')
  from10To15Lakh('from10To15Lakh', '10 - 15 Lakhs'),

  @JsonValue('from15To20Lakh')
  from15To20Lakh('from15To20Lakh', '15 - 20 Lakhs'),

  @JsonValue('from20To30Lakh')
  from20To30Lakh('from20To30Lakh', '20 - 30 Lakhs'),

  @JsonValue('from30To50Lakh')
  from30To50Lakh('from30To50Lakh', '30 - 50 Lakhs'),

  @JsonValue('from50To75Lakh')
  from50To75Lakh('from50To75Lakh', '50 - 75 Lakhs'),

  @JsonValue('from75LakhTo1Crore')
  from75LakhTo1Crore('from75LakhTo1Crore', '75 Lakhs - 1 Crore'),

  @JsonValue('above1Crore')
  above1Crore('above1Crore', 'Above 1 Crore');

  const AnnualIncome(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  static AnnualIncome? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return AnnualIncome.values.cast<AnnualIncome?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// FamilyType
// ============================================================================

/// Type of family structure.
@JsonEnum(valueField: 'jsonValue')
enum FamilyType {
  @JsonValue('joint')
  joint('joint', 'Joint Family'),

  @JsonValue('nuclear')
  nuclear('nuclear', 'Nuclear Family'),

  @JsonValue('other')
  other('other', 'Other');

  const FamilyType(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  static FamilyType? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return FamilyType.values.cast<FamilyType?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// FamilyStatus
// ============================================================================

/// Economic / social status of the family.
@JsonEnum(valueField: 'jsonValue')
enum FamilyStatus {
  @JsonValue('middleClass')
  middleClass('middleClass', 'Middle Class'),

  @JsonValue('upperMiddleClass')
  upperMiddleClass('upperMiddleClass', 'Upper Middle Class'),

  @JsonValue('rich')
  rich('rich', 'Rich / Affluent'),

  @JsonValue('affluent')
  affluent('affluent', 'Affluent'),

  @JsonValue('lowerMiddleClass')
  lowerMiddleClass('lowerMiddleClass', 'Lower Middle Class');

  const FamilyStatus(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  static FamilyStatus? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return FamilyStatus.values.cast<FamilyStatus?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// FamilyValues
// ============================================================================

/// Describes how traditional or modern a family is.
@JsonEnum(valueField: 'jsonValue')
enum FamilyValues {
  @JsonValue('orthodox')
  orthodox('orthodox', 'Orthodox'),

  @JsonValue('traditional')
  traditional('traditional', 'Traditional'),

  @JsonValue('moderate')
  moderate('moderate', 'Moderate'),

  @JsonValue('liberal')
  liberal('liberal', 'Liberal');

  const FamilyValues(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  static FamilyValues? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return FamilyValues.values.cast<FamilyValues?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// DietPreference
// ============================================================================

/// Dietary preference / restriction.
@JsonEnum(valueField: 'jsonValue')
enum DietPreference {
  @JsonValue('vegetarian')
  vegetarian('vegetarian', 'Vegetarian'),

  @JsonValue('nonVegetarian')
  nonVegetarian('nonVegetarian', 'Non-Vegetarian'),

  @JsonValue('eggetarian')
  eggetarian('eggetarian', 'Eggetarian'),

  @JsonValue('vegan')
  vegan('vegan', 'Vegan'),

  @JsonValue('jain')
  jain('jain', 'Jain (Strict Vegetarian)'),

  @JsonValue('doesNotMatter')
  doesNotMatter('doesNotMatter', 'Does Not Matter');

  const DietPreference(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  /// Whether this preference is strictly plant-based.
  bool get isPlantBased => [vegetarian, vegan, jain].contains(this);

  static DietPreference? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return DietPreference.values.cast<DietPreference?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// SmokingHabit
// ============================================================================

/// Smoking habit declaration.
@JsonEnum(valueField: 'jsonValue')
enum SmokingHabit {
  @JsonValue('no')
  no('no', 'No'),

  @JsonValue('occasionally')
  occasionally('occasionally', 'Occasionally'),

  @JsonValue('yes')
  yes('yes', 'Yes'),

  @JsonValue('preferNotToSay')
  preferNotToSay('preferNotToSay', 'Prefer Not to Say');

  const SmokingHabit(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  static SmokingHabit? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return SmokingHabit.values.cast<SmokingHabit?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// DrinkingHabit
// ============================================================================

/// Drinking habit declaration.
@JsonEnum(valueField: 'jsonValue')
enum DrinkingHabit {
  @JsonValue('no')
  no('no', 'No'),

  @JsonValue('occasionally')
  occasionally('occasionally', 'Occasionally'),

  @JsonValue('yes')
  yes('yes', 'Yes'),

  @JsonValue('socially')
  socially('socially', 'Socially'),

  @JsonValue('preferNotToSay')
  preferNotToSay('preferNotToSay', 'Prefer Not to Say');

  const DrinkingHabit(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  static DrinkingHabit? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return DrinkingHabit.values.cast<DrinkingHabit?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// PhotoPrivacy
// ============================================================================

/// Controls who can see the user's photos.
@JsonEnum(valueField: 'jsonValue')
enum PhotoPrivacy {
  @JsonValue('public')
  public_('public', 'Visible to All'),

  @JsonValue('protectedAccepted')
  protectedAccepted('protectedAccepted', 'Visible to Accepted Members'),

  @JsonValue('protectedPremium')
  protectedPremium('protectedPremium', 'Visible to Premium Members'),

  @JsonValue('private')
  private_('private', 'Visible Only on Request');

  const PhotoPrivacy(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  /// Whether photos are hidden from the general browsing audience.
  bool get isRestricted => this != public_;

  static PhotoPrivacy? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return PhotoPrivacy.values.cast<PhotoPrivacy?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// ProfileStatus
// ============================================================================

/// Lifecycle status of a matrimony profile on the platform.
@JsonEnum(valueField: 'jsonValue')
enum ProfileStatus {
  @JsonValue('incomplete')
  incomplete('incomplete', 'Incomplete'),

  @JsonValue('active')
  active('active', 'Active'),

  @JsonValue('hidden')
  hidden('hidden', 'Hidden'),

  @JsonValue('suspended')
  suspended('suspended', 'Suspended'),

  @JsonValue('deactivated')
  deactivated('deactivated', 'Deactivated'),

  @JsonValue('deleted')
  deleted('deleted', 'Deleted'),

  @JsonValue('married')
  married('married', 'Married & Closed');

  const ProfileStatus(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  /// Whether the profile is currently visible in search results.
  bool get isVisibleInSearch => this == active;

  /// Whether the profile is in a terminal (non-reversible) state.
  bool get isTerminal => [deleted, married].contains(this);

  static ProfileStatus? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return ProfileStatus.values.cast<ProfileStatus?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// PremiumTier
// ============================================================================

/// Premium subscription tier for monetization.
@JsonEnum(valueField: 'jsonValue')
enum PremiumTier {
  @JsonValue('free')
  free('free', 'Free'),

  @JsonValue('silver')
  silver('silver', 'Silver'),

  @JsonValue('gold')
  gold('gold', 'Gold'),

  @JsonValue('platinum')
  platinum('platinum', 'Platinum'),

  @JsonValue('diamond')
  diamond('diamond', 'Diamond');

  const PremiumTier(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  /// Whether the user is on any paid plan.
  bool get isPaid => this != free;

  /// Numeric rank for tier comparison (higher is better).
  int get rank => index;

  /// Returns `true` if this tier is equal to or higher than [other].
  bool isAtLeast(PremiumTier other) => rank >= other.rank;

  static PremiumTier? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return PremiumTier.values.cast<PremiumTier?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// Citizenship
// ============================================================================

/// Citizenship / nationality relevant for NRI or foreign profiles.
@JsonEnum(valueField: 'jsonValue')
enum Citizenship {
  @JsonValue('indian')
  indian('indian', 'Indian'),

  @JsonValue('nri')
  nri('nri', 'NRI (Non-Resident Indian)'),

  @JsonValue('pio')
  pio('pio', 'PIO (Person of Indian Origin)'),

  @JsonValue('oci')
  oci('oci', 'OCI (Overseas Citizen of India)'),

  @JsonValue('dualCitizen')
  dualCitizen('dualCitizen', 'Dual Citizen'),

  @JsonValue('foreign')
  foreign('foreign', 'Foreign National');

  const Citizenship(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  /// Whether this citizenship type indicates the person lives outside India.
  bool get isOverseas => [nri, pio, oci, dualCitizen, foreign].contains(this);

  static Citizenship? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return Citizenship.values.cast<Citizenship?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// ResidencyStatus
// ============================================================================

/// Visa / residency status for profiles living abroad.
@JsonEnum(valueField: 'jsonValue')
enum ResidencyStatus {
  @JsonValue('citizen')
  citizen('citizen', 'Citizen'),

  @JsonValue('permanentResident')
  permanentResident('permanentResident', 'Permanent Resident'),

  @JsonValue('workPermit')
  workPermit('workPermit', 'Work Permit'),

  @JsonValue('studentVisa')
  studentVisa('studentVisa', 'Student Visa'),

  @JsonValue('temporaryVisa')
  temporaryVisa('temporaryVisa', 'Temporary Visa'),

  @JsonValue('notApplicable')
  notApplicable('notApplicable', 'Not Applicable');

  const ResidencyStatus(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  /// Whether the person has a long-term legal right to stay.
  bool get isLongTerm => [citizen, permanentResident].contains(this);

  static ResidencyStatus? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return ResidencyStatus.values.cast<ResidencyStatus?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// InterestStatus
// ============================================================================

/// Status of an interest / connection request between two profiles.
@JsonEnum(valueField: 'jsonValue')
enum InterestStatus {
  @JsonValue('pending')
  pending('pending', 'Pending'),

  @JsonValue('accepted')
  accepted('accepted', 'Accepted'),

  @JsonValue('declined')
  declined('declined', 'Declined'),

  @JsonValue('withdrawn')
  withdrawn('withdrawn', 'Withdrawn'),

  @JsonValue('expired')
  expired('expired', 'Expired'),

  @JsonValue('blocked')
  blocked('blocked', 'Blocked');

  const InterestStatus(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  /// Whether the interest is still actionable by the receiver.
  bool get isActionable => this == pending;

  /// Whether the interest resulted in a successful connection.
  bool get isConnected => this == accepted;

  /// Whether the interest has reached a terminal negative state.
  bool get isTerminal => [declined, withdrawn, expired, blocked].contains(this);

  static InterestStatus? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return InterestStatus.values.cast<InterestStatus?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}

// ============================================================================
// CreatedBy
// ============================================================================

/// Indicates who created the profile on behalf of the candidate.
@JsonEnum(valueField: 'jsonValue')
enum CreatedBy {
  @JsonValue('self')
  self_('self', 'Self'),

  @JsonValue('parent')
  parent('parent', 'Parent'),

  @JsonValue('sibling')
  sibling('sibling', 'Sibling'),

  @JsonValue('relative')
  relative('relative', 'Relative'),

  @JsonValue('friend')
  friend('friend', 'Friend'),

  @JsonValue('guardian')
  guardian('guardian', 'Guardian'),

  @JsonValue('marriageBureau')
  marriageBureau('marriageBureau', 'Marriage Bureau');

  const CreatedBy(this.jsonValue, this.displayName);

  final String jsonValue;
  final String displayName;

  /// Whether the profile was created by the candidate themselves.
  bool get isSelfCreated => this == self_;

  static CreatedBy? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return CreatedBy.values.cast<CreatedBy?>().firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}
