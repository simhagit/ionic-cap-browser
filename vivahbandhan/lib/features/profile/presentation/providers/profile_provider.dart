import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vivahbandhan/features/profile/data/repositories/profile_repository.dart';
import 'package:vivahbandhan/features/profile/domain/entities/partner_preference.dart';
import 'package:vivahbandhan/features/profile/domain/entities/user_profile.dart';
import 'package:vivahbandhan/features/profile/domain/repositories/profile_repository_interface.dart';

// =============================================================================
// Repository Provider
// =============================================================================

/// Provides a singleton [ProfileRepository] instance throughout the app.
final profileRepositoryProvider = Provider<ProfileRepositoryInterface>((ref) {
  return ProfileRepository();
});

// =============================================================================
// Current User Profile Provider
// =============================================================================

/// Fetches the current authenticated user's profile from Firestore.
///
/// Returns a [UserProfile] if one exists, or `null` if the user hasn't
/// created a profile yet. Automatically refreshes when invalidated.
final currentUserProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final repo = ref.watch(profileRepositoryProvider);
  final data = await repo.getCurrentUserProfile();
  if (data == null) return null;
  return UserProfile.fromJson(data);
});

// =============================================================================
// Profile By ID Provider
// =============================================================================

/// Fetches a specific profile by its profile ID (e.g. VB1234567).
///
/// Usage:
/// ```dart
/// final profile = ref.watch(profileByIdProvider('VB1234567'));
/// ```
final profileByIdProvider =
    FutureProvider.family<UserProfile?, String>((ref, profileId) async {
  final repo = ref.watch(profileRepositoryProvider);
  final data = await repo.getProfileById(profileId);
  if (data == null) return null;
  return UserProfile.fromJson(data);
});

// =============================================================================
// Profile Creation Step Provider
// =============================================================================

/// Tracks the current step index (0-7) in the multi-step profile creation flow.
final profileCreationStepProvider = StateProvider<int>((ref) => 0);

// =============================================================================
// Profile Controller
// =============================================================================

/// State for the [ProfileController] notifier.
///
/// Tracks loading state, errors, and the most recently created/updated
/// profile ID.
class ProfileControllerState {
  const ProfileControllerState({
    this.isLoading = false,
    this.error,
    this.profileId,
    this.successMessage,
  });

  final bool isLoading;
  final String? error;
  final String? profileId;
  final String? successMessage;

  ProfileControllerState copyWith({
    bool? isLoading,
    String? error,
    String? profileId,
    String? successMessage,
  }) {
    return ProfileControllerState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      profileId: profileId ?? this.profileId,
      successMessage: successMessage,
    );
  }
}

/// Provides a [ProfileController] for creating and updating profiles.
final profileControllerProvider =
    StateNotifierProvider<ProfileController, ProfileControllerState>((ref) {
  return ProfileController(ref);
});

/// Manages profile creation, updates, photo operations, and partner
/// preferences through the [ProfileRepositoryInterface].
class ProfileController extends StateNotifier<ProfileControllerState> {
  ProfileController(this._ref)
      : super(const ProfileControllerState());

  final Ref _ref;

  ProfileRepositoryInterface get _repo =>
      _ref.read(profileRepositoryProvider);

  String? get _currentUid => FirebaseAuth.instance.currentUser?.uid;

  // ---------------------------------------------------------------------------
  // Profile Creation
  // ---------------------------------------------------------------------------

  /// Creates a new profile with the given [profileData] map.
  ///
  /// On success, sets [ProfileControllerState.profileId] and invalidates
  /// the [currentUserProfileProvider] so dependent widgets refresh.
  Future<void> createProfile(Map<String, dynamic> profileData) async {
    state = state.copyWith(isLoading: true);
    try {
      final profileId = await _repo.createProfile(profileData);
      state = state.copyWith(
        isLoading: false,
        profileId: profileId,
        successMessage: 'Profile created successfully!',
      );
      // Delete draft data since profile is now complete
      final uid = _currentUid;
      if (uid != null) {
        await _repo.deleteDraft(uid);
      }
      // Invalidate cached profile so it re-fetches
      _ref.invalidate(currentUserProfileProvider);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to create profile: ${e.toString()}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Profile Updates
  // ---------------------------------------------------------------------------

  /// Updates specific fields of an existing profile.
  Future<void> updateProfile(
      String profileId, Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repo.updateProfile(profileId, data);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Profile updated successfully!',
      );
      _ref.invalidate(currentUserProfileProvider);
      _ref.invalidate(profileByIdProvider(profileId));
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to update profile: ${e.toString()}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Draft Persistence
  // ---------------------------------------------------------------------------

  /// Saves the data from a single creation step to the draft document.
  Future<void> saveDraftStep(int step, Map<String, dynamic> data) async {
    final uid = _currentUid;
    if (uid == null) return;
    try {
      await _repo.saveDraftStep(uid, step, data);
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to save draft: ${e.toString()}',
      );
    }
  }

  /// Loads any previously saved draft data for the current user.
  Future<Map<String, dynamic>?> loadDraft() async {
    final uid = _currentUid;
    if (uid == null) return null;
    try {
      return await _repo.getDraft(uid);
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Photo Operations
  // ---------------------------------------------------------------------------

  /// Uploads a photo file and adds it to the profile's photo list.
  Future<String?> uploadPhoto(String profileId, File imageFile) async {
    state = state.copyWith(isLoading: true);
    try {
      final url = await _repo.uploadPhoto(profileId, imageFile);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Photo uploaded successfully!',
      );
      _ref.invalidate(currentUserProfileProvider);
      _ref.invalidate(profileByIdProvider(profileId));
      return url;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to upload photo: ${e.toString()}',
      );
      return null;
    }
  }

  /// Deletes a photo from the profile and Firebase Storage.
  Future<void> deletePhoto(String profileId, String photoUrl) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repo.deletePhoto(profileId, photoUrl);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Photo deleted.',
      );
      _ref.invalidate(currentUserProfileProvider);
      _ref.invalidate(profileByIdProvider(profileId));
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to delete photo: ${e.toString()}',
      );
    }
  }

  /// Sets the specified photo URL as the primary profile photo.
  Future<void> setProfilePhoto(String profileId, String photoUrl) async {
    try {
      await _repo.setProfilePhoto(profileId, photoUrl);
      _ref.invalidate(currentUserProfileProvider);
      _ref.invalidate(profileByIdProvider(profileId));
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to set profile photo: ${e.toString()}',
      );
    }
  }

  /// Reorders photos in the profile.
  Future<void> reorderPhotos(
      String profileId, List<String> photoUrls) async {
    try {
      await _repo.reorderPhotos(profileId, photoUrls);
      _ref.invalidate(currentUserProfileProvider);
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to reorder photos: ${e.toString()}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Partner Preferences
  // ---------------------------------------------------------------------------

  /// Updates the partner preferences section of the profile.
  Future<void> updatePartnerPreferences(
    String profileId,
    PartnerPreference preferences,
  ) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repo.updatePartnerPreferences(profileId, preferences);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Partner preferences updated!',
      );
      _ref.invalidate(currentUserProfileProvider);
      _ref.invalidate(profileByIdProvider(profileId));
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to update preferences: ${e.toString()}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Profile Actions
  // ---------------------------------------------------------------------------

  /// Shortlists a target profile.
  Future<void> shortlistProfile(
      String currentProfileId, String targetProfileId) async {
    try {
      await _repo.shortlistProfile(currentProfileId, targetProfileId);
      state = state.copyWith(successMessage: 'Profile shortlisted!');
    } catch (e) {
      state = state.copyWith(error: 'Failed to shortlist profile.');
    }
  }

  /// Removes a profile from the shortlist.
  Future<void> removeFromShortlist(
      String currentProfileId, String targetProfileId) async {
    try {
      await _repo.removeFromShortlist(currentProfileId, targetProfileId);
      state = state.copyWith(successMessage: 'Removed from shortlist.');
    } catch (e) {
      state = state.copyWith(error: 'Failed to remove from shortlist.');
    }
  }

  /// Reports a profile.
  Future<void> reportProfile(String profileId, String reason,
      {String? details}) async {
    try {
      await _repo.reportProfile(profileId, reason, details: details);
      state = state.copyWith(successMessage: 'Profile reported.');
    } catch (e) {
      state = state.copyWith(error: 'Failed to report profile.');
    }
  }

  /// Blocks a profile.
  Future<void> blockProfile(
      String currentProfileId, String targetProfileId) async {
    try {
      await _repo.blockProfile(currentProfileId, targetProfileId);
      state = state.copyWith(successMessage: 'Profile blocked.');
    } catch (e) {
      state = state.copyWith(error: 'Failed to block profile.');
    }
  }

  /// Clears any error or success message from state.
  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}

// =============================================================================
// Similar Profiles Provider
// =============================================================================

/// Fetches profiles similar to the given profile ID.
final similarProfilesProvider =
    FutureProvider.family<List<UserProfile>, String>((ref, profileId) async {
  final repo = ref.watch(profileRepositoryProvider);
  final data = await repo.getSimilarProfiles(profileId, limit: 10);
  return data
      .map((json) => UserProfile.fromJson(json))
      .toList();
});

// =============================================================================
// Shortlist Check Provider
// =============================================================================

/// Checks whether a target profile is shortlisted by the current user.
final isShortlistedProvider =
    FutureProvider.family<bool, ({String currentProfileId, String targetProfileId})>(
        (ref, params) async {
  final repo = ref.watch(profileRepositoryProvider);
  return repo.isShortlisted(params.currentProfileId, params.targetProfileId);
});
