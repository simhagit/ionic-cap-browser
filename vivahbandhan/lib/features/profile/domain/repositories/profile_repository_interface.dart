import 'dart:io';

import 'package:vivahbandhan/features/profile/domain/entities/partner_preference.dart';

/// Abstract interface for profile data operations.
///
/// Implementations of this interface handle the persistence layer
/// (Firestore, local cache, etc.) for user matrimony profiles.
abstract class ProfileRepositoryInterface {
  // ---------------------------------------------------------------------------
  // Profile CRUD
  // ---------------------------------------------------------------------------

  /// Creates a new profile document in Firestore.
  ///
  /// Returns the generated profile ID (e.g. VB1234567).
  Future<String> createProfile(Map<String, dynamic> profileData);

  /// Fetches the current authenticated user's profile.
  ///
  /// Returns `null` if no profile exists for the current user.
  Future<Map<String, dynamic>?> getCurrentUserProfile();

  /// Fetches a profile by its unique profile ID (e.g. VB1234567).
  ///
  /// Returns `null` if the profile does not exist.
  Future<Map<String, dynamic>?> getProfileById(String profileId);

  /// Fetches a profile by the Firebase Auth UID.
  ///
  /// Returns `null` if no profile exists for the given UID.
  Future<Map<String, dynamic>?> getProfileByUid(String uid);

  /// Updates specific fields of an existing profile.
  Future<void> updateProfile(String profileId, Map<String, dynamic> data);

  /// Deletes (soft-deletes) a profile by setting its status to 'deleted'.
  Future<void> deleteProfile(String profileId);

  // ---------------------------------------------------------------------------
  // Profile Creation Steps (draft persistence)
  // ---------------------------------------------------------------------------

  /// Saves partial profile data during the multi-step creation flow.
  ///
  /// The [step] indicates which creation step was completed (0-indexed).
  /// [data] contains the fields from that step only.
  Future<void> saveDraftStep(String uid, int step, Map<String, dynamic> data);

  /// Retrieves the saved draft data for a user's in-progress profile.
  ///
  /// Returns `null` if no draft exists.
  Future<Map<String, dynamic>?> getDraft(String uid);

  /// Deletes the draft after profile creation is completed.
  Future<void> deleteDraft(String uid);

  // ---------------------------------------------------------------------------
  // Photos
  // ---------------------------------------------------------------------------

  /// Uploads a profile photo to Firebase Storage.
  ///
  /// Returns the download URL of the uploaded photo.
  Future<String> uploadPhoto(String profileId, File imageFile, {String? fileName});

  /// Deletes a profile photo from Firebase Storage and removes its URL
  /// from the profile document.
  Future<void> deletePhoto(String profileId, String photoUrl);

  /// Sets a specific photo as the primary profile photo.
  Future<void> setProfilePhoto(String profileId, String photoUrl);

  /// Reorders photos in the profile document.
  Future<void> reorderPhotos(String profileId, List<String> photoUrls);

  // ---------------------------------------------------------------------------
  // Partner Preferences
  // ---------------------------------------------------------------------------

  /// Updates the partner preference section of a profile.
  Future<void> updatePartnerPreferences(
    String profileId,
    PartnerPreference preferences,
  );

  /// Fetches the partner preferences for a given profile.
  Future<PartnerPreference?> getPartnerPreferences(String profileId);

  // ---------------------------------------------------------------------------
  // Profile Queries
  // ---------------------------------------------------------------------------

  /// Fetches profiles matching the given filter criteria.
  ///
  /// Supports pagination via [lastDocumentId].
  Future<List<Map<String, dynamic>>> searchProfiles({
    Map<String, dynamic>? filters,
    String? lastDocumentId,
    int limit = 20,
  });

  /// Fetches similar profiles based on the given profile's attributes.
  Future<List<Map<String, dynamic>>> getSimilarProfiles(
    String profileId, {
    int limit = 10,
  });

  // ---------------------------------------------------------------------------
  // Profile Actions
  // ---------------------------------------------------------------------------

  /// Reports a profile for policy violations.
  Future<void> reportProfile(String profileId, String reason, {String? details});

  /// Blocks a profile so it no longer appears in searches or recommendations.
  Future<void> blockProfile(String blockerProfileId, String blockedProfileId);

  /// Unblocks a previously blocked profile.
  Future<void> unblockProfile(String blockerProfileId, String blockedProfileId);

  /// Shortlists a profile for the current user.
  Future<void> shortlistProfile(String currentProfileId, String targetProfileId);

  /// Removes a profile from the current user's shortlist.
  Future<void> removeFromShortlist(String currentProfileId, String targetProfileId);

  /// Checks whether a profile is shortlisted by the current user.
  Future<bool> isShortlisted(String currentProfileId, String targetProfileId);

  // ---------------------------------------------------------------------------
  // Profile ID Generation
  // ---------------------------------------------------------------------------

  /// Generates a unique profile ID in the format VB + 7 random digits.
  Future<String> generateProfileId();
}
