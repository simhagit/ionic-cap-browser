import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/features/premium/data/repositories/premium_repository.dart';

// ---------------------------------------------------------------------------
// Repository provider
// ---------------------------------------------------------------------------

final premiumRepositoryProvider = Provider<PremiumRepository>((ref) {
  return PremiumRepository();
});

// ---------------------------------------------------------------------------
// Current subscription -- FutureProvider fetching the user's active sub
// ---------------------------------------------------------------------------

final currentSubscriptionProvider =
    FutureProvider<Map<String, dynamic>?>((ref) async {
  final repository = ref.watch(premiumRepositoryProvider);
  return repository.getActiveSubscription();
});

// ---------------------------------------------------------------------------
// isPremium -- derived boolean from the active subscription
// ---------------------------------------------------------------------------

final isPremiumProvider = Provider<bool>((ref) {
  final subscriptionAsync = ref.watch(currentSubscriptionProvider);
  return subscriptionAsync.when(
    data: (sub) => sub != null && sub['isActive'] == true,
    loading: () => false,
    error: (_, __) => false,
  );
});

// ---------------------------------------------------------------------------
// premiumTier -- derived PremiumTier from the active subscription
// ---------------------------------------------------------------------------

final premiumTierProvider = Provider<PremiumTier?>((ref) {
  final subscriptionAsync = ref.watch(currentSubscriptionProvider);
  return subscriptionAsync.when(
    data: (sub) {
      if (sub == null) return null;
      final tierString = sub['tier'] as String?;
      return PremiumTier.fromJsonValue(tierString);
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

// ---------------------------------------------------------------------------
// Subscription history
// ---------------------------------------------------------------------------

final subscriptionHistoryProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(premiumRepositoryProvider);
  return repository.getSubscriptionHistory();
});

// ---------------------------------------------------------------------------
// Premium controller provider
// ---------------------------------------------------------------------------

final premiumControllerProvider =
    StateNotifierProvider<PremiumController, PremiumState>((ref) {
  return PremiumController(ref.watch(premiumRepositoryProvider), ref);
});

// ---------------------------------------------------------------------------
// PremiumState
// ---------------------------------------------------------------------------

enum PremiumStatus { idle, loading, success, error }

class PremiumState {
  const PremiumState({
    this.status = PremiumStatus.idle,
    this.orderId,
    this.errorMessage,
  });

  final PremiumStatus status;
  final String? orderId;
  final String? errorMessage;

  bool get isLoading => status == PremiumStatus.loading;
  bool get isSuccess => status == PremiumStatus.success;
  bool get isError => status == PremiumStatus.error;

  PremiumState copyWith({
    PremiumStatus? status,
    String? orderId,
    String? errorMessage,
  }) {
    return PremiumState(
      status: status ?? this.status,
      orderId: orderId ?? this.orderId,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// ---------------------------------------------------------------------------
// PremiumController
// ---------------------------------------------------------------------------

class PremiumController extends StateNotifier<PremiumState> {
  PremiumController(this._repository, this._ref)
      : super(const PremiumState());

  final PremiumRepository _repository;
  final Ref _ref;

  /// Initiates a purchase by creating an order in Firestore.
  ///
  /// Returns the internal order ID needed for payment verification.
  Future<String?> initiatePurchase({
    required PremiumTier tier,
    required double amount,
    required int durationMonths,
  }) async {
    state = state.copyWith(status: PremiumStatus.loading);

    try {
      final orderId = await _repository.createOrder(
        tier: tier,
        amount: amount,
        durationMonths: durationMonths,
      );

      state = state.copyWith(
        status: PremiumStatus.idle,
        orderId: orderId,
      );

      return orderId;
    } catch (e) {
      state = state.copyWith(
        status: PremiumStatus.error,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  /// Verifies the Razorpay payment response and activates the subscription.
  Future<bool> verifyPayment({
    required String orderId,
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
  }) async {
    state = state.copyWith(status: PremiumStatus.loading);

    try {
      await _repository.verifyAndActivateSubscription(
        orderId: orderId,
        razorpayPaymentId: razorpayPaymentId,
        razorpayOrderId: razorpayOrderId,
        razorpaySignature: razorpaySignature,
      );

      // Invalidate the subscription cache so UI updates
      _ref.invalidate(currentSubscriptionProvider);

      state = state.copyWith(status: PremiumStatus.success);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: PremiumStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Records a payment failure from Razorpay.
  Future<void> handlePaymentFailure({
    required String orderId,
    required String errorCode,
    required String errorMessage,
  }) async {
    await _repository.recordPaymentFailure(
      orderId: orderId,
      errorCode: errorCode,
      errorMessage: errorMessage,
    );

    state = state.copyWith(
      status: PremiumStatus.error,
      errorMessage: errorMessage,
    );
  }

  /// Checks whether the current user has access to a specific feature.
  bool checkFeatureAccess(String feature) {
    final tier = _ref.read(premiumTierProvider) ?? PremiumTier.free;
    return PremiumRepository.hasFeatureAccess(tier, feature);
  }

  /// Resets the controller state.
  void reset() {
    state = const PremiumState();
  }
}
