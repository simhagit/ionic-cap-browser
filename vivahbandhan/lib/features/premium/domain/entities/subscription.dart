import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vivahbandhan/core/enums/enums.dart';

part 'subscription.freezed.dart';
part 'subscription.g.dart';

/// Represents a premium subscription purchased by a user.
///
/// Integrates with Razorpay for payment processing. The [isActive] flag is
/// computed from [startDate] and [endDate] but is also stored as a
/// denormalised field for efficient Firestore queries.
@freezed
class Subscription with _$Subscription {
  const Subscription._();

  const factory Subscription({
    /// Unique identifier (Firestore document ID).
    required String id,

    /// Firebase Auth UID of the subscriber.
    required String userId,

    /// The premium tier the user subscribed to.
    required PremiumTier tier,

    /// Start date of the subscription period.
    required DateTime startDate,

    /// End date of the subscription period.
    required DateTime endDate,

    /// Whether the subscription is currently active.
    @Default(true) bool isActive,

    /// Amount paid (in smallest currency unit, e.g. paise for INR).
    required double amountPaid,

    /// ISO 4217 currency code (e.g. "INR").
    @Default('INR') String currency,

    /// Razorpay order ID returned after order creation.
    String? razorpayOrderId,

    /// Razorpay payment ID returned after successful payment.
    String? razorpayPaymentId,
  }) = _Subscription;

  factory Subscription.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionFromJson(json);

  // ── Convenience getters ──────────────────────────────────────────────

  /// Whether the subscription has expired based on the current time.
  bool get isExpired => DateTime.now().isAfter(endDate);

  /// Remaining days in the subscription. Returns 0 if expired.
  int get remainingDays {
    final diff = endDate.difference(DateTime.now()).inDays;
    return diff > 0 ? diff : 0;
  }
}
