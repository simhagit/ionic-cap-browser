import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vivahbandhan/core/constants/app_constants.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/features/interests/data/repositories/interest_repository.dart';
import 'package:vivahbandhan/features/interests/domain/entities/interest.dart';

// ---------------------------------------------------------------------------
// Repository provider
// ---------------------------------------------------------------------------

final interestRepositoryProvider = Provider<InterestRepository>((ref) {
  return InterestRepository();
});

// ---------------------------------------------------------------------------
// Stream providers (real-time Firestore updates)
// ---------------------------------------------------------------------------

/// Real-time stream of interests received by the current user.
final receivedInterestsProvider = StreamProvider<List<Interest>>((ref) {
  final repo = ref.watch(interestRepositoryProvider);
  return repo.receivedInterests();
});

/// Real-time stream of interests sent by the current user.
final sentInterestsProvider = StreamProvider<List<Interest>>((ref) {
  final repo = ref.watch(interestRepositoryProvider);
  return repo.sentInterests();
});

/// Real-time stream of accepted (mutual) interests for the current user.
final acceptedInterestsProvider = StreamProvider<List<Interest>>((ref) {
  final repo = ref.watch(interestRepositoryProvider);
  return repo.acceptedInterests();
});

/// Real-time stream of declined interests involving the current user.
final declinedInterestsProvider = StreamProvider<List<Interest>>((ref) {
  final repo = ref.watch(interestRepositoryProvider);
  return repo.declinedInterests();
});

// ---------------------------------------------------------------------------
// Derived / computed providers
// ---------------------------------------------------------------------------

/// Counts of unread (not yet viewed) and total pending received interests.
///
/// Returns a record with `unread` and `pending` counts.
final interestCountProvider = Provider<({int unread, int pending})>((ref) {
  final receivedAsync = ref.watch(receivedInterestsProvider);

  return receivedAsync.when(
    data: (interests) {
      final pending = interests
          .where((i) => i.status == InterestStatus.pending)
          .toList();
      final unread = pending.where((i) => !i.isViewed).length;
      return (unread: unread, pending: pending.length);
    },
    loading: () => (unread: 0, pending: 0),
    error: (_, __) => (unread: 0, pending: 0),
  );
});

// ---------------------------------------------------------------------------
// Interest controller state
// ---------------------------------------------------------------------------

enum InterestActionStatus { idle, loading, success, error }

class InterestControllerState {
  const InterestControllerState({
    this.status = InterestActionStatus.idle,
    this.errorMessage,
    this.successMessage,
  });

  final InterestActionStatus status;
  final String? errorMessage;
  final String? successMessage;

  bool get isLoading => status == InterestActionStatus.loading;
  bool get isError => status == InterestActionStatus.error;
  bool get isSuccess => status == InterestActionStatus.success;

  InterestControllerState copyWith({
    InterestActionStatus? status,
    String? errorMessage,
    String? successMessage,
  }) {
    return InterestControllerState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

// ---------------------------------------------------------------------------
// Interest controller provider
// ---------------------------------------------------------------------------

final interestControllerProvider =
    StateNotifierProvider<InterestController, InterestControllerState>((ref) {
  return InterestController(ref.read(interestRepositoryProvider), ref);
});

// ---------------------------------------------------------------------------
// InterestController -- handles all interest actions
// ---------------------------------------------------------------------------

class InterestController extends StateNotifier<InterestControllerState> {
  InterestController(this._repository, this._ref)
      : super(const InterestControllerState());

  final InterestRepository _repository;
  final Ref _ref;

  // ── Send interest ────────────────────────────────────────────────────────

  /// Sends an interest to [toProfileId] with an optional [message].
  ///
  /// Enforces a daily limit for free users based on
  /// [AppConstants.maxFreeInterestsPerDay].
  Future<bool> sendInterest({
    required String toProfileId,
    required String fromProfileName,
    required String toProfileName,
    String? fromProfilePhotoUrl,
    String? toProfilePhotoUrl,
    String? message,
    bool isPremiumUser = false,
  }) async {
    state = const InterestControllerState(
      status: InterestActionStatus.loading,
    );

    try {
      // Check daily limit for free users.
      if (!isPremiumUser) {
        final todayCount = await _repository.todaysSentCount();
        if (todayCount >= AppConstants.maxFreeInterestsPerDay) {
          state = InterestControllerState(
            status: InterestActionStatus.error,
            errorMessage:
                'Daily limit reached ($todayCount/${AppConstants.maxFreeInterestsPerDay}). '
                'Upgrade to Premium for unlimited interests.',
          );
          return false;
        }
      }

      await _repository.sendInterest(
        toProfileId: toProfileId,
        fromProfileName: fromProfileName,
        toProfileName: toProfileName,
        fromProfilePhotoUrl: fromProfilePhotoUrl,
        toProfilePhotoUrl: toProfilePhotoUrl,
        message: message,
      );

      state = const InterestControllerState(
        status: InterestActionStatus.success,
        successMessage: 'Interest sent successfully!',
      );
      return true;
    } catch (e) {
      state = InterestControllerState(
        status: InterestActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  // ── Accept interest ──────────────────────────────────────────────────────

  /// Accepts a received interest identified by [interestId].
  Future<bool> acceptInterest(String interestId) async {
    state = const InterestControllerState(
      status: InterestActionStatus.loading,
    );

    try {
      await _repository.acceptInterest(interestId);
      state = const InterestControllerState(
        status: InterestActionStatus.success,
        successMessage: 'Interest accepted! You can now chat.',
      );
      return true;
    } catch (e) {
      state = InterestControllerState(
        status: InterestActionStatus.error,
        errorMessage: 'Failed to accept interest: ${e.toString()}',
      );
      return false;
    }
  }

  // ── Decline interest ─────────────────────────────────────────────────────

  /// Declines a received interest identified by [interestId].
  Future<bool> declineInterest(String interestId) async {
    state = const InterestControllerState(
      status: InterestActionStatus.loading,
    );

    try {
      await _repository.declineInterest(interestId);
      state = const InterestControllerState(
        status: InterestActionStatus.success,
        successMessage: 'Interest declined.',
      );
      return true;
    } catch (e) {
      state = InterestControllerState(
        status: InterestActionStatus.error,
        errorMessage: 'Failed to decline interest: ${e.toString()}',
      );
      return false;
    }
  }

  // ── Withdraw interest ────────────────────────────────────────────────────

  /// Withdraws a sent interest that is still pending.
  Future<bool> withdrawInterest(String interestId) async {
    state = const InterestControllerState(
      status: InterestActionStatus.loading,
    );

    try {
      await _repository.withdrawInterest(interestId);
      state = const InterestControllerState(
        status: InterestActionStatus.success,
        successMessage: 'Interest withdrawn.',
      );
      return true;
    } catch (e) {
      state = InterestControllerState(
        status: InterestActionStatus.error,
        errorMessage: 'Failed to withdraw interest: ${e.toString()}',
      );
      return false;
    }
  }

  // ── Mark as viewed ───────────────────────────────────────────────────────

  /// Marks a received interest as viewed (removes "New" badge).
  Future<void> markAsViewed(String interestId) async {
    try {
      await _repository.markAsViewed(interestId);
    } catch (_) {
      // Silently ignore -- viewing is a best-effort background operation.
    }
  }

  // ── Send reminder ────────────────────────────────────────────────────────

  /// Sends a reminder for a pending interest (premium feature).
  Future<bool> sendReminder(String interestId) async {
    state = const InterestControllerState(
      status: InterestActionStatus.loading,
    );

    try {
      await _repository.sendReminder(interestId);
      state = const InterestControllerState(
        status: InterestActionStatus.success,
        successMessage: 'Reminder sent!',
      );
      return true;
    } catch (e) {
      state = InterestControllerState(
        status: InterestActionStatus.error,
        errorMessage: 'Failed to send reminder: ${e.toString()}',
      );
      return false;
    }
  }

  // ── Clear declined ───────────────────────────────────────────────────────

  /// Clears all declined interests for the current user.
  Future<bool> clearDeclinedInterests() async {
    state = const InterestControllerState(
      status: InterestActionStatus.loading,
    );

    try {
      await _repository.clearDeclinedInterests();
      state = const InterestControllerState(
        status: InterestActionStatus.success,
        successMessage: 'Declined interests cleared.',
      );
      return true;
    } catch (e) {
      state = InterestControllerState(
        status: InterestActionStatus.error,
        errorMessage: 'Failed to clear declined interests: ${e.toString()}',
      );
      return false;
    }
  }

  // ── Reset state ──────────────────────────────────────────────────────────

  /// Resets the controller back to idle.
  void resetState() {
    state = const InterestControllerState();
  }
}
