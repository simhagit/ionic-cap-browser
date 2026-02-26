import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vivahbandhan/features/matchmaking/data/repositories/matchmaking_repository.dart';
import 'package:vivahbandhan/features/profile/domain/entities/user_profile.dart';
import 'package:vivahbandhan/features/profile/presentation/providers/profile_provider.dart';

// =============================================================================
// Repository Provider
// =============================================================================

/// Provides a singleton [MatchmakingRepository] instance throughout the app.
final matchmakingRepositoryProvider = Provider<MatchmakingRepository>((ref) {
  return MatchmakingRepository();
});

// =============================================================================
// Daily Recommendations Provider
// =============================================================================

/// Fetches AI-curated daily match recommendations for the current user.
///
/// Each result is a map containing:
///   - `profile`: [UserProfile] instance
///   - `matchScore`: double (0-100)
///   - `matchReasons`: List<String> explaining why this is a match
///
/// Falls back to preference-based matching when no pre-computed
/// recommendations are available.
final dailyRecommendationsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repo = ref.watch(matchmakingRepositoryProvider);
  return repo.fetchDailyRecommendations(limit: 10);
});

// =============================================================================
// Mutual Matches Provider
// =============================================================================

/// Fetches profiles where both the current user and the other party have
/// mutually accepted each other's interest.
///
/// Each result is a map containing:
///   - `profile`: [UserProfile] instance
///   - `matchedDate`: Firestore Timestamp of when the match was accepted
///   - `interestId`: String document ID of the interest record
final mutualMatchesProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repo = ref.watch(matchmakingRepositoryProvider);
  return repo.fetchMutualMatches(limit: 20);
});

// =============================================================================
// Near Me Provider
// =============================================================================

/// Fetches location-based matches within a specified radius.
///
/// Accepts a [NearMeParams] record with the centre GeoPoint and radius in km.
/// Each result is a map containing:
///   - `profile`: [UserProfile] instance
///   - `distanceKm`: double distance in kilometres
final nearMeProvider = FutureProvider.family<List<Map<String, dynamic>>,
    ({GeoPoint center, double radiusKm})>((ref, params) async {
  final repo = ref.watch(matchmakingRepositoryProvider);
  return repo.fetchNearMe(
    center: params.center,
    radiusKm: params.radiusKm,
    limit: 20,
  );
});

// =============================================================================
// Recent Visitors Provider (Who Viewed My Profile)
// =============================================================================

/// Fetches profiles that recently viewed the current user's profile.
///
/// Each result is a map containing:
///   - `profile`: [UserProfile] instance
///   - `viewedAt`: Firestore Timestamp of when the view occurred
final recentVisitorsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repo = ref.watch(matchmakingRepositoryProvider);
  return repo.fetchRecentVisitors(limit: 20);
});

// =============================================================================
// Recently Viewed Provider (Profiles I Viewed)
// =============================================================================

/// Fetches profiles the current user has recently viewed.
///
/// Each result is a map containing:
///   - `profile`: [UserProfile] instance
///   - `viewedAt`: Firestore Timestamp of when the view occurred
final recentlyViewedProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repo = ref.watch(matchmakingRepositoryProvider);
  return repo.fetchRecentlyViewed(limit: 20);
});

// =============================================================================
// Shortlisted Profiles Provider
// =============================================================================

/// Fetches the current user's shortlisted profiles.
final shortlistedProvider = FutureProvider<List<UserProfile>>((ref) async {
  final repo = ref.watch(matchmakingRepositoryProvider);
  return repo.fetchShortlistedProfiles(limit: 50);
});

// =============================================================================
// New Matches Provider
// =============================================================================

/// Fetches recently joined profiles matching the current user's preferences.
final newMatchesProvider = FutureProvider<List<UserProfile>>((ref) async {
  final repo = ref.watch(matchmakingRepositoryProvider);
  return repo.fetchNewMatches(limit: 10);
});

// =============================================================================
// Premium Matches Provider
// =============================================================================

/// Fetches premium match suggestions (blurred for free users).
final premiumMatchesProvider = FutureProvider<List<UserProfile>>((ref) async {
  final repo = ref.watch(matchmakingRepositoryProvider);
  return repo.fetchPremiumMatches(limit: 3);
});

// =============================================================================
// Profile Completeness Provider
// =============================================================================

/// Calculates the profile completeness ratio (0.0 to 1.0) for the
/// current user's profile.
final profileCompletenessProvider = FutureProvider<double>((ref) async {
  final profileAsync = await ref.watch(currentUserProfileProvider.future);
  if (profileAsync == null) return 0.0;
  final repo = ref.read(matchmakingRepositoryProvider);
  return repo.calculateProfileCompleteness(profileAsync);
});

// =============================================================================
// Matchmaking Controller State
// =============================================================================

/// UI state managed by [MatchmakingController].
class MatchmakingControllerState {
  const MatchmakingControllerState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  final bool isLoading;
  final String? error;
  final String? successMessage;

  MatchmakingControllerState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return MatchmakingControllerState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

// =============================================================================
// Matchmaking Controller Provider
// =============================================================================

/// Provides a [MatchmakingController] for shortlist/remove/refresh actions.
final matchmakingControllerProvider = StateNotifierProvider<
    MatchmakingController, MatchmakingControllerState>((ref) {
  return MatchmakingController(ref);
});

/// Manages matchmaking actions: shortlisting, removing, recording views,
/// and refreshing data providers.
class MatchmakingController
    extends StateNotifier<MatchmakingControllerState> {
  MatchmakingController(this._ref)
      : super(const MatchmakingControllerState());

  final Ref _ref;

  MatchmakingRepository get _repo =>
      _ref.read(matchmakingRepositoryProvider);

  // ---------------------------------------------------------------------------
  // Shortlist Actions
  // ---------------------------------------------------------------------------

  /// Adds [profileId] to the current user's shortlist.
  Future<void> shortlistProfile(String profileId) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repo.shortlistProfile(profileId);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Profile shortlisted!',
      );
      _ref.invalidate(shortlistedProvider);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to shortlist profile: ${e.toString()}',
      );
    }
  }

  /// Removes [profileId] from the current user's shortlist.
  Future<void> removeFromShortlist(String profileId) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repo.removeFromShortlist(profileId);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Removed from shortlist.',
      );
      _ref.invalidate(shortlistedProvider);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to remove from shortlist: ${e.toString()}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Profile View Recording
  // ---------------------------------------------------------------------------

  /// Records that the current user viewed the given [profileId].
  Future<void> recordProfileView(String profileId) async {
    try {
      await _repo.recordProfileView(profileId);
      // Silently invalidate so recently viewed updates on next read.
      _ref.invalidate(recentlyViewedProvider);
    } catch (_) {
      // Non-critical -- silently ignore view recording failures.
    }
  }

  // ---------------------------------------------------------------------------
  // Refresh
  // ---------------------------------------------------------------------------

  /// Refreshes all matchmaking data providers by invalidating them.
  void refreshAll() {
    _ref.invalidate(dailyRecommendationsProvider);
    _ref.invalidate(mutualMatchesProvider);
    _ref.invalidate(recentVisitorsProvider);
    _ref.invalidate(recentlyViewedProvider);
    _ref.invalidate(shortlistedProvider);
    _ref.invalidate(newMatchesProvider);
    _ref.invalidate(premiumMatchesProvider);
    _ref.invalidate(profileCompletenessProvider);
  }

  /// Clears any error or success message from state.
  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}
