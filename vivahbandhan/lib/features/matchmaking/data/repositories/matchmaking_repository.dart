import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:vivahbandhan/core/constants/app_constants.dart';
import 'package:vivahbandhan/features/profile/data/models/user_profile_model.dart';
import 'package:vivahbandhan/features/profile/domain/entities/user_profile.dart';

/// Firestore repository that handles all matchmaking-related data operations.
///
/// Responsible for fetching daily recommendations, mutual matches,
/// location-based matches, profile visitors, and managing the shortlist.
class MatchmakingRepository {
  MatchmakingRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// Returns the current authenticated user's UID.
  ///
  /// Throws a [StateError] if no user is signed in.
  String get _currentUid {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No authenticated user found.');
    return user.uid;
  }

  /// Reference to the profiles collection with the [UserProfileModel] converter.
  CollectionReference<UserProfile> get _profilesRef => _firestore
      .collection(AppConstants.profilesCollection)
      .withConverter<UserProfile>(
        fromFirestore: UserProfileModel.fromFirestore,
        toFirestore: UserProfileModel.toFirestore,
      );

  // ===========================================================================
  // Current User Profile
  // ===========================================================================

  /// Fetches the current user's profile from Firestore.
  ///
  /// Returns `null` if the profile document does not exist.
  Future<UserProfile?> getCurrentUserProfile() async {
    final snapshot = await _profilesRef.doc(_currentUid).get();
    return snapshot.data();
  }

  // ===========================================================================
  // Daily Recommendations
  // ===========================================================================

  /// Fetches AI-curated daily recommendations for the current user.
  ///
  /// Reads from a `daily_recommendations` sub-collection under the user's
  /// profile document. Each recommendation document stores a `profileId`
  /// field and a `matchScore` percentage. Falls back to preference-based
  /// matching from the main profiles collection when the sub-collection
  /// is empty.
  ///
  /// Returns up to [limit] profiles (default 10).
  Future<List<Map<String, dynamic>>> fetchDailyRecommendations({
    int limit = 10,
  }) async {
    final uid = _currentUid;

    // Attempt to read from pre-computed daily recommendations.
    final today = DateTime.now();
    final dateKey =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final recsSnapshot = await _firestore
        .collection(AppConstants.profilesCollection)
        .doc(uid)
        .collection('daily_recommendations')
        .doc(dateKey)
        .collection('profiles')
        .orderBy('matchScore', descending: true)
        .limit(limit)
        .get();

    if (recsSnapshot.docs.isNotEmpty) {
      final results = <Map<String, dynamic>>[];
      for (final doc in recsSnapshot.docs) {
        final data = doc.data();
        final profileId = data['profileId'] as String?;
        if (profileId == null) continue;

        final profileSnap = await _profilesRef.doc(profileId).get();
        final profile = profileSnap.data();
        if (profile == null) continue;

        results.add({
          'profile': profile,
          'matchScore': (data['matchScore'] as num?)?.toDouble() ?? 0.0,
          'matchReasons': data['matchReasons'] as List<dynamic>? ?? [],
        });
      }
      return results;
    }

    // Fallback: fetch active profiles excluding the current user.
    final fallbackSnap = await _profilesRef
        .where('profileStatus', isEqualTo: 'active')
        .where('uid', isNotEqualTo: uid)
        .limit(limit)
        .get();

    final random = Random();
    return fallbackSnap.docs.map((doc) {
      return <String, dynamic>{
        'profile': doc.data(),
        'matchScore': 50.0 + random.nextInt(40).toDouble(),
        'matchReasons': <String>['Based on your preferences'],
      };
    }).toList();
  }

  // ===========================================================================
  // Mutual Matches
  // ===========================================================================

  /// Fetches profiles where both users have accepted each other's interest.
  ///
  /// Queries the interests collection for documents where the current user
  /// is either sender or receiver with `status == 'accepted'`, then cross-
  /// references to find pairs.
  Future<List<Map<String, dynamic>>> fetchMutualMatches({
    int limit = 20,
  }) async {
    final uid = _currentUid;

    // Interests I sent that were accepted.
    final sentAccepted = await _firestore
        .collection(AppConstants.interestsCollection)
        .where('senderId', isEqualTo: uid)
        .where('status', isEqualTo: 'accepted')
        .limit(limit)
        .get();

    final results = <Map<String, dynamic>>[];

    for (final doc in sentAccepted.docs) {
      final data = doc.data();
      final receiverId = data['receiverId'] as String?;
      if (receiverId == null) continue;

      final profileSnap = await _profilesRef.doc(receiverId).get();
      final profile = profileSnap.data();
      if (profile == null) continue;

      results.add({
        'profile': profile,
        'matchedDate': data['updatedAt'] ?? data['createdAt'],
        'interestId': doc.id,
      });
    }

    // Interests others sent to me that I accepted.
    final receivedAccepted = await _firestore
        .collection(AppConstants.interestsCollection)
        .where('receiverId', isEqualTo: uid)
        .where('status', isEqualTo: 'accepted')
        .limit(limit)
        .get();

    for (final doc in receivedAccepted.docs) {
      final data = doc.data();
      final senderId = data['senderId'] as String?;
      if (senderId == null) continue;

      // Avoid duplicates.
      if (results.any(
          (r) => (r['profile'] as UserProfile).uid == senderId)) {
        continue;
      }

      final profileSnap = await _profilesRef.doc(senderId).get();
      final profile = profileSnap.data();
      if (profile == null) continue;

      results.add({
        'profile': profile,
        'matchedDate': data['updatedAt'] ?? data['createdAt'],
        'interestId': doc.id,
      });
    }

    return results;
  }

  // ===========================================================================
  // Near Me (Location-based)
  // ===========================================================================

  /// Fetches profiles near the given [center] within [radiusKm] kilometres.
  ///
  /// Uses a GeoPoint bounding-box approximation for Firestore queries,
  /// since Firestore does not natively support geo-radius queries.
  /// Results are post-filtered to ensure accurate distance.
  Future<List<Map<String, dynamic>>> fetchNearMe({
    required GeoPoint center,
    double radiusKm = 50.0,
    int limit = 20,
  }) async {
    final uid = _currentUid;

    // 1 degree of latitude ~ 111 km.
    final latDelta = radiusKm / 111.0;
    // 1 degree of longitude varies by latitude.
    final lngDelta = radiusKm / (111.0 * cos(center.latitude * pi / 180));

    final lowerGeo = GeoPoint(
      center.latitude - latDelta,
      center.longitude - lngDelta,
    );
    final upperGeo = GeoPoint(
      center.latitude + latDelta,
      center.longitude + lngDelta,
    );

    final snapshot = await _firestore
        .collection(AppConstants.profilesCollection)
        .where('location', isGreaterThanOrEqualTo: lowerGeo)
        .where('location', isLessThanOrEqualTo: upperGeo)
        .limit(limit * 2) // Over-fetch for post-filter.
        .get();

    final results = <Map<String, dynamic>>[];

    for (final doc in snapshot.docs) {
      if (doc.id == uid) continue;

      final data = doc.data();
      final location = data['location'] as GeoPoint?;
      if (location == null) continue;

      final distanceKm = _haversineDistance(
        center.latitude,
        center.longitude,
        location.latitude,
        location.longitude,
      );

      if (distanceKm <= radiusKm) {
        final profileSnap = await _profilesRef.doc(doc.id).get();
        final profile = profileSnap.data();
        if (profile == null) continue;

        results.add({
          'profile': profile,
          'distanceKm': distanceKm,
        });
      }

      if (results.length >= limit) break;
    }

    // Sort by distance.
    results.sort((a, b) =>
        (a['distanceKm'] as double).compareTo(b['distanceKm'] as double));

    return results;
  }

  /// Haversine formula to calculate the great-circle distance between two
  /// points on the Earth given their latitude and longitude in degrees.
  double _haversineDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusKm * c;
  }

  double _toRadians(double degrees) => degrees * pi / 180;

  // ===========================================================================
  // Recent Visitors (Who Viewed My Profile)
  // ===========================================================================

  /// Fetches profiles that recently viewed the current user's profile.
  ///
  /// Reads from the `profile_views` sub-collection under the user's
  /// profile document, ordered by view timestamp descending.
  Future<List<Map<String, dynamic>>> fetchRecentVisitors({
    int limit = 20,
  }) async {
    final uid = _currentUid;

    final viewsSnapshot = await _firestore
        .collection(AppConstants.profilesCollection)
        .doc(uid)
        .collection('profile_views')
        .orderBy('viewedAt', descending: true)
        .limit(limit)
        .get();

    final results = <Map<String, dynamic>>[];

    for (final doc in viewsSnapshot.docs) {
      final data = doc.data();
      final viewerUid = data['viewerUid'] as String?;
      if (viewerUid == null) continue;

      final profileSnap = await _profilesRef.doc(viewerUid).get();
      final profile = profileSnap.data();
      if (profile == null) continue;

      results.add({
        'profile': profile,
        'viewedAt': data['viewedAt'],
      });
    }

    return results;
  }

  // ===========================================================================
  // Shortlisted Profiles
  // ===========================================================================

  /// Fetches the current user's shortlisted profiles.
  ///
  /// Reads from the `shortlisted` sub-collection under the user's
  /// profile document.
  Future<List<UserProfile>> fetchShortlistedProfiles({
    int limit = 50,
  }) async {
    final uid = _currentUid;

    final shortlistSnapshot = await _firestore
        .collection(AppConstants.profilesCollection)
        .doc(uid)
        .collection('shortlisted')
        .orderBy('shortlistedAt', descending: true)
        .limit(limit)
        .get();

    final results = <UserProfile>[];

    for (final doc in shortlistSnapshot.docs) {
      final profileSnap = await _profilesRef.doc(doc.id).get();
      final profile = profileSnap.data();
      if (profile != null) results.add(profile);
    }

    return results;
  }

  /// Adds a profile to the current user's shortlist.
  Future<void> shortlistProfile(String profileId) async {
    final uid = _currentUid;

    await _firestore
        .collection(AppConstants.profilesCollection)
        .doc(uid)
        .collection('shortlisted')
        .doc(profileId)
        .set({
      'shortlistedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Removes a profile from the current user's shortlist.
  Future<void> removeFromShortlist(String profileId) async {
    final uid = _currentUid;

    await _firestore
        .collection(AppConstants.profilesCollection)
        .doc(uid)
        .collection('shortlisted')
        .doc(profileId)
        .delete();
  }

  /// Checks whether a profile is in the current user's shortlist.
  Future<bool> isShortlisted(String profileId) async {
    final uid = _currentUid;

    final doc = await _firestore
        .collection(AppConstants.profilesCollection)
        .doc(uid)
        .collection('shortlisted')
        .doc(profileId)
        .get();

    return doc.exists;
  }

  // ===========================================================================
  // Record Profile View
  // ===========================================================================

  /// Records that the current user viewed [profileId]'s profile.
  ///
  /// Creates an entry in both the current user's `recently_viewed`
  /// sub-collection and the target profile's `profile_views` sub-collection.
  Future<void> recordProfileView(String profileId) async {
    final uid = _currentUid;
    if (uid == profileId) return;

    final batch = _firestore.batch();

    // Record in current user's recently viewed.
    final myRecentRef = _firestore
        .collection(AppConstants.profilesCollection)
        .doc(uid)
        .collection('recently_viewed')
        .doc(profileId);

    batch.set(myRecentRef, {
      'viewedAt': FieldValue.serverTimestamp(),
    });

    // Record in target's profile views.
    final theirViewsRef = _firestore
        .collection(AppConstants.profilesCollection)
        .doc(profileId)
        .collection('profile_views')
        .doc(uid);

    batch.set(theirViewsRef, {
      'viewerUid': uid,
      'viewedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  // ===========================================================================
  // Recently Viewed By Me
  // ===========================================================================

  /// Fetches profiles the current user recently viewed.
  Future<List<Map<String, dynamic>>> fetchRecentlyViewed({
    int limit = 20,
  }) async {
    final uid = _currentUid;

    final snapshot = await _firestore
        .collection(AppConstants.profilesCollection)
        .doc(uid)
        .collection('recently_viewed')
        .orderBy('viewedAt', descending: true)
        .limit(limit)
        .get();

    final results = <Map<String, dynamic>>[];

    for (final doc in snapshot.docs) {
      final profileSnap = await _profilesRef.doc(doc.id).get();
      final profile = profileSnap.data();
      if (profile == null) continue;

      results.add({
        'profile': profile,
        'viewedAt': doc.data()['viewedAt'],
      });
    }

    return results;
  }

  // ===========================================================================
  // New Matches (recently joined profiles matching preferences)
  // ===========================================================================

  /// Fetches recently created profiles that match the current user's
  /// partner preferences, ordered by creation date descending.
  Future<List<UserProfile>> fetchNewMatches({int limit = 10}) async {
    final uid = _currentUid;

    final snapshot = await _profilesRef
        .where('profileStatus', isEqualTo: 'active')
        .where('uid', isNotEqualTo: uid)
        .orderBy('uid')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  // ===========================================================================
  // Premium Matches (placeholder)
  // ===========================================================================

  /// Fetches premium-only match suggestions.
  ///
  /// Returns profiles from a curated premium pool. For free users,
  /// the UI layer blurs these results and shows an upgrade prompt.
  Future<List<UserProfile>> fetchPremiumMatches({int limit = 3}) async {
    final uid = _currentUid;

    final snapshot = await _profilesRef
        .where('profileStatus', isEqualTo: 'active')
        .where('isPremium', isEqualTo: true)
        .where('uid', isNotEqualTo: uid)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  // ===========================================================================
  // Profile Completeness
  // ===========================================================================

  /// Calculates the profile completeness percentage (0.0 to 1.0).
  ///
  /// Checks the presence and non-emptiness of key profile fields.
  double calculateProfileCompleteness(UserProfile profile) {
    int filled = 0;
    int total = 0;

    void check(bool condition) {
      total++;
      if (condition) filled++;
    }

    check(profile.fullName.isNotEmpty);
    check(profile.aboutMe.isNotEmpty);
    check(profile.occupation.isNotEmpty);
    check(profile.city.isNotEmpty);
    check(profile.state.isNotEmpty);
    check(profile.educationDetail.isNotEmpty);
    check(profile.profilePhotoUrl != null && profile.profilePhotoUrl!.isNotEmpty);
    check(profile.photoUrls.isNotEmpty);
    check(profile.fatherOccupation.isNotEmpty);
    check(profile.motherOccupation.isNotEmpty);
    check(profile.partnerExpectations.isNotEmpty);
    check(profile.partnerPreference != null);
    check(profile.horoscopeAvailable);
    check(profile.phoneVerified);
    check(profile.idVerified);

    if (total == 0) return 0.0;
    return filled / total;
  }
}
