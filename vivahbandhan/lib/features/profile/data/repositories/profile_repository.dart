import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'package:vivahbandhan/core/constants/app_constants.dart';
import 'package:vivahbandhan/features/profile/domain/entities/partner_preference.dart';
import 'package:vivahbandhan/features/profile/domain/repositories/profile_repository_interface.dart';

/// Concrete Firestore + Firebase Storage implementation of
/// [ProfileRepositoryInterface].
class ProfileRepository implements ProfileRepositoryInterface {
  ProfileRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  CollectionReference<Map<String, dynamic>> get _profiles =>
      _firestore.collection(AppConstants.profilesCollection);

  CollectionReference<Map<String, dynamic>> get _drafts =>
      _firestore.collection('profile_drafts');

  CollectionReference<Map<String, dynamic>> get _reports =>
      _firestore.collection(AppConstants.reportsCollection);

  String? get _currentUid => _auth.currentUser?.uid;

  // ---------------------------------------------------------------------------
  // Profile CRUD
  // ---------------------------------------------------------------------------

  @override
  Future<String> createProfile(Map<String, dynamic> profileData) async {
    final profileId = await generateProfileId();
    final uid = _currentUid;
    if (uid == null) throw Exception('User not authenticated');

    final data = {
      ...profileData,
      'uid': uid,
      'profileId': profileId,
      'createdAt': FieldValue.serverTimestamp(),
      'lastActive': FieldValue.serverTimestamp(),
      'profileStatus': 'active',
    };

    await _profiles.doc(profileId).set(data);

    // Also store a UID -> profileId lookup document
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .set({'profileId': profileId}, SetOptions(merge: true));

    return profileId;
  }

  @override
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final uid = _currentUid;
    if (uid == null) return null;
    return getProfileByUid(uid);
  }

  @override
  Future<Map<String, dynamic>?> getProfileById(String profileId) async {
    final doc = await _profiles.doc(profileId).get();
    if (!doc.exists) return null;
    return {'id': doc.id, ...doc.data()!};
  }

  @override
  Future<Map<String, dynamic>?> getProfileByUid(String uid) async {
    final query =
        await _profiles.where('uid', isEqualTo: uid).limit(1).get();
    if (query.docs.isEmpty) return null;
    final doc = query.docs.first;
    return {'id': doc.id, ...doc.data()};
  }

  @override
  Future<void> updateProfile(
      String profileId, Map<String, dynamic> data) async {
    await _profiles.doc(profileId).update({
      ...data,
      'lastActive': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteProfile(String profileId) async {
    await _profiles.doc(profileId).update({
      'profileStatus': 'deleted',
      'deletedAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------------------------------------------------------------------------
  // Draft persistence (multi-step creation)
  // ---------------------------------------------------------------------------

  @override
  Future<void> saveDraftStep(
      String uid, int step, Map<String, dynamic> data) async {
    await _drafts.doc(uid).set(
      {
        'currentStep': step,
        'stepData_$step': data,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Future<Map<String, dynamic>?> getDraft(String uid) async {
    final doc = await _drafts.doc(uid).get();
    if (!doc.exists) return null;
    return doc.data();
  }

  @override
  Future<void> deleteDraft(String uid) async {
    await _drafts.doc(uid).delete();
  }

  // ---------------------------------------------------------------------------
  // Photos
  // ---------------------------------------------------------------------------

  @override
  Future<String> uploadPhoto(String profileId, File imageFile,
      {String? fileName}) async {
    final name = fileName ??
        '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}.jpg';
    final ref = _storage
        .ref()
        .child(AppConstants.profilePhotosPath)
        .child(profileId)
        .child(name);

    final uploadTask = await ref.putFile(
      imageFile,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    final downloadUrl = await uploadTask.ref.getDownloadURL();

    // Append URL to profile's photoUrls array
    await _profiles.doc(profileId).update({
      'photoUrls': FieldValue.arrayUnion([downloadUrl]),
    });

    return downloadUrl;
  }

  @override
  Future<void> deletePhoto(String profileId, String photoUrl) async {
    // Remove from Firestore array
    await _profiles.doc(profileId).update({
      'photoUrls': FieldValue.arrayRemove([photoUrl]),
    });

    // Delete from Storage
    try {
      final ref = _storage.refFromURL(photoUrl);
      await ref.delete();
    } catch (_) {
      // File may already have been deleted; ignore.
    }

    // If the deleted photo was the profile photo, clear it
    final profile = await getProfileById(profileId);
    if (profile != null && profile['profilePhotoUrl'] == photoUrl) {
      final remaining =
          List<String>.from(profile['photoUrls'] as List? ?? []);
      await _profiles.doc(profileId).update({
        'profilePhotoUrl': remaining.isNotEmpty ? remaining.first : null,
      });
    }
  }

  @override
  Future<void> setProfilePhoto(String profileId, String photoUrl) async {
    await _profiles.doc(profileId).update({
      'profilePhotoUrl': photoUrl,
    });
  }

  @override
  Future<void> reorderPhotos(
      String profileId, List<String> photoUrls) async {
    await _profiles.doc(profileId).update({
      'photoUrls': photoUrls,
    });
  }

  // ---------------------------------------------------------------------------
  // Partner Preferences
  // ---------------------------------------------------------------------------

  @override
  Future<void> updatePartnerPreferences(
    String profileId,
    PartnerPreference preferences,
  ) async {
    await _profiles.doc(profileId).update({
      'partnerPreference': preferences.toJson(),
    });
  }

  @override
  Future<PartnerPreference?> getPartnerPreferences(String profileId) async {
    final profile = await getProfileById(profileId);
    if (profile == null || profile['partnerPreference'] == null) return null;
    return PartnerPreference.fromJson(
        profile['partnerPreference'] as Map<String, dynamic>);
  }

  // ---------------------------------------------------------------------------
  // Profile Queries
  // ---------------------------------------------------------------------------

  @override
  Future<List<Map<String, dynamic>>> searchProfiles({
    Map<String, dynamic>? filters,
    String? lastDocumentId,
    int limit = 20,
  }) async {
    Query<Map<String, dynamic>> query =
        _profiles.where('profileStatus', isEqualTo: 'active');

    if (filters != null) {
      if (filters['gender'] != null) {
        query = query.where('gender', isEqualTo: filters['gender']);
      }
      if (filters['religion'] != null) {
        query = query.where('religion', isEqualTo: filters['religion']);
      }
      if (filters['minAge'] != null) {
        query = query.where('age',
            isGreaterThanOrEqualTo: filters['minAge']);
      }
      if (filters['maxAge'] != null) {
        query =
            query.where('age', isLessThanOrEqualTo: filters['maxAge']);
      }
    }

    query = query.orderBy('lastActive', descending: true).limit(limit);

    if (lastDocumentId != null) {
      final lastDoc = await _profiles.doc(lastDocumentId).get();
      if (lastDoc.exists) {
        query = query.startAfterDocument(lastDoc);
      }
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getSimilarProfiles(
    String profileId, {
    int limit = 10,
  }) async {
    final profile = await getProfileById(profileId);
    if (profile == null) return [];

    final query = await _profiles
        .where('profileStatus', isEqualTo: 'active')
        .where('religion', isEqualTo: profile['religion'])
        .where('gender', isNotEqualTo: profile['gender'])
        .limit(limit)
        .get();

    return query.docs
        .where((doc) => doc.id != profileId)
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList();
  }

  // ---------------------------------------------------------------------------
  // Profile Actions
  // ---------------------------------------------------------------------------

  @override
  Future<void> reportProfile(String profileId, String reason,
      {String? details}) async {
    await _reports.add({
      'reportedProfileId': profileId,
      'reporterUid': _currentUid,
      'reason': reason,
      'details': details,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'pending',
    });
  }

  @override
  Future<void> blockProfile(
      String blockerProfileId, String blockedProfileId) async {
    await _firestore
        .collection('blocked_profiles')
        .doc('${blockerProfileId}_$blockedProfileId')
        .set({
      'blockerProfileId': blockerProfileId,
      'blockedProfileId': blockedProfileId,
      'blockedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> unblockProfile(
      String blockerProfileId, String blockedProfileId) async {
    await _firestore
        .collection('blocked_profiles')
        .doc('${blockerProfileId}_$blockedProfileId')
        .delete();
  }

  @override
  Future<void> shortlistProfile(
      String currentProfileId, String targetProfileId) async {
    await _firestore
        .collection('shortlisted_profiles')
        .doc('${currentProfileId}_$targetProfileId')
        .set({
      'currentProfileId': currentProfileId,
      'targetProfileId': targetProfileId,
      'shortlistedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> removeFromShortlist(
      String currentProfileId, String targetProfileId) async {
    await _firestore
        .collection('shortlisted_profiles')
        .doc('${currentProfileId}_$targetProfileId')
        .delete();
  }

  @override
  Future<bool> isShortlisted(
      String currentProfileId, String targetProfileId) async {
    final doc = await _firestore
        .collection('shortlisted_profiles')
        .doc('${currentProfileId}_$targetProfileId')
        .get();
    return doc.exists;
  }

  // ---------------------------------------------------------------------------
  // Profile ID Generation
  // ---------------------------------------------------------------------------

  @override
  Future<String> generateProfileId() async {
    final random = Random();
    String profileId;

    // Keep generating until we find a unique one
    do {
      final digits = List.generate(7, (_) => random.nextInt(10)).join();
      profileId = '${AppConstants.profileIdPrefix}$digits';
    } while (await _profileIdExists(profileId));

    return profileId;
  }

  Future<bool> _profileIdExists(String profileId) async {
    final doc = await _profiles.doc(profileId).get();
    return doc.exists;
  }
}
