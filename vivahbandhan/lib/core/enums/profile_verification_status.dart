import 'package:json_annotation/json_annotation.dart';

/// Enum representing the verification status of a user profile.
///
/// Profiles go through a verification pipeline that may include
/// government ID check, photo verification, phone/email verification,
/// and manual review by the VivahBandhan team.
@JsonEnum(valueField: 'jsonValue')
enum ProfileVerificationStatus {
  @JsonValue('unverified')
  unverified('unverified', 'Unverified'),

  @JsonValue('pending')
  pending('pending', 'Verification Pending'),

  @JsonValue('inReview')
  inReview('inReview', 'Under Review'),

  @JsonValue('idVerified')
  idVerified('idVerified', 'ID Verified'),

  @JsonValue('photoVerified')
  photoVerified('photoVerified', 'Photo Verified'),

  @JsonValue('phoneVerified')
  phoneVerified('phoneVerified', 'Phone Verified'),

  @JsonValue('fullyVerified')
  fullyVerified('fullyVerified', 'Fully Verified'),

  @JsonValue('rejected')
  rejected('rejected', 'Verification Rejected'),

  @JsonValue('expired')
  expired('expired', 'Verification Expired');

  const ProfileVerificationStatus(this.jsonValue, this.displayName);

  /// The value used for JSON serialization.
  final String jsonValue;

  /// A user-friendly display name for this verification status.
  final String displayName;

  /// Whether the profile has passed at least one form of verification.
  bool get isAtLeastPartiallyVerified => [
        idVerified,
        photoVerified,
        phoneVerified,
        fullyVerified,
      ].contains(this);

  /// Whether the profile is fully verified by the platform.
  bool get isFullyVerified => this == ProfileVerificationStatus.fullyVerified;

  /// Whether verification is currently in progress (pending or under review).
  bool get isInProgress => [
        pending,
        inReview,
      ].contains(this);

  /// Whether the verification has a negative terminal state.
  bool get isRejectedOrExpired => [
        rejected,
        expired,
      ].contains(this);

  /// Returns the [ProfileVerificationStatus] matching the given [jsonValue],
  /// or `null` if not found.
  static ProfileVerificationStatus? fromJsonValue(String? jsonValue) {
    if (jsonValue == null) return null;
    return ProfileVerificationStatus.values
        .cast<ProfileVerificationStatus?>()
        .firstWhere(
          (e) => e?.jsonValue == jsonValue,
          orElse: () => null,
        );
  }
}
