import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vivahbandhan/core/enums/enums.dart';

part 'interest.freezed.dart';
part 'interest.g.dart';

/// Represents an interest / connection request sent from one profile to another.
///
/// The lifecycle is:
///   pending -> accepted | declined | withdrawn
///
/// Once accepted, the two profiles can communicate via chat.
@freezed
class Interest with _$Interest {
  const Interest._();

  const factory Interest({
    /// Unique identifier (Firestore document ID).
    required String id,

    /// Profile ID of the sender.
    required String fromProfileId,

    /// Profile ID of the receiver.
    required String toProfileId,

    /// Display name of the sender (denormalised for list views).
    required String fromProfileName,

    /// Display name of the receiver (denormalised for list views).
    required String toProfileName,

    /// Profile photo URL of the sender.
    String? fromProfilePhotoUrl,

    /// Profile photo URL of the receiver.
    String? toProfilePhotoUrl,

    /// Current status of the interest request.
    required InterestStatus status,

    /// Optional message attached by the sender.
    String? message,

    /// Timestamp when the interest was sent.
    required DateTime sentAt,

    /// Timestamp when the receiver responded (accepted/declined).
    DateTime? respondedAt,

    /// Whether the receiver has viewed this interest.
    @Default(false) bool isViewed,
  }) = _Interest;

  factory Interest.fromJson(Map<String, dynamic> json) =>
      _$InterestFromJson(json);

  // ── Convenience getters ──────────────────────────────────────────────

  /// Whether the interest is still awaiting a response.
  bool get isPending => status == InterestStatus.pending;

  /// Whether the interest has been mutually accepted.
  bool get isAccepted => status == InterestStatus.accepted;
}
