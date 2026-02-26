import 'package:freezed_annotation/freezed_annotation.dart';

part 'success_story.freezed.dart';
part 'success_story.g.dart';

/// A success story shared by a couple who met through VivahBandhan.
///
/// Stories are submitted by users and must be approved by the admin
/// ([isApproved]) before they are visible on the platform. An optional
/// [isVerified] flag indicates the team has confirmed the story's authenticity.
@freezed
class SuccessStory with _$SuccessStory {
  const SuccessStory._();

  const factory SuccessStory({
    /// Unique identifier (Firestore document ID).
    required String id,

    /// Profile ID of the first partner.
    required String partnerOneId,

    /// Profile ID of the second partner.
    required String partnerTwoId,

    /// Display name of the first partner.
    required String partnerOneName,

    /// Display name of the second partner.
    required String partnerTwoName,

    /// The couple's story in their own words.
    required String storyText,

    /// URLs of photos shared with the story (wedding, engagement, etc.).
    @Default([]) List<String> photoUrls,

    /// Wedding date (if the couple has already married).
    DateTime? weddingDate,

    /// Whether the VivahBandhan team has verified the story.
    @Default(false) bool isVerified,

    /// Whether the admin has approved the story for public display.
    @Default(false) bool isApproved,

    /// Timestamp when the story was submitted.
    required DateTime createdAt,
  }) = _SuccessStory;

  factory SuccessStory.fromJson(Map<String, dynamic> json) =>
      _$SuccessStoryFromJson(json);

  /// Whether the story is ready to be shown publicly.
  bool get isPublished => isApproved && isVerified;
}
