import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

import 'package:vivahbandhan/features/success_stories/domain/entities/success_story.dart';

// ============================================================================
// SuccessStoriesRepository -- Firestore-backed success-story data access
// ============================================================================

/// Repository responsible for all success-story related Firestore and Firebase
/// Storage operations.
///
/// Uses the following Firestore structure:
/// ```
/// success_stories/{storyId}  -> SuccessStory document
/// ```
///
/// Photos are stored under:
/// ```
/// success_story_photos/{storyId}/{filename}
/// ```
class SuccessStoriesRepository {
  SuccessStoriesRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;
  static const _uuid = Uuid();

  // ── Collection references ────────────────────────────────────────────────

  static const String _collection = 'success_stories';
  static const String _storagePath = 'success_story_photos';

  CollectionReference<Map<String, dynamic>> get _storiesRef =>
      _firestore.collection(_collection);

  /// The currently signed-in user's UID. Throws if not authenticated.
  String get _currentUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('User is not authenticated.');
    return uid;
  }

  // ========================================================================
  // Read Operations
  // ========================================================================

  /// Returns a paginated list of approved success stories.
  ///
  /// Stories are sorted by [createdAt] descending (newest first). Pass the
  /// [lastDocument] from the previous page to fetch the next batch of [limit]
  /// items.
  ///
  /// Returns a record containing the list of stories and the last document
  /// snapshot for cursor-based pagination.
  Future<({List<SuccessStory> stories, DocumentSnapshot? lastDocument})>
      getApprovedStories({
    int limit = 10,
    DocumentSnapshot? lastDocument,
  }) async {
    Query<Map<String, dynamic>> query = _storiesRef
        .where('isApproved', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    final snapshot = await query.get();
    final stories = snapshot.docs.map((doc) => _storyFromDoc(doc)).toList();

    return (
      stories: stories,
      lastDocument: snapshot.docs.isNotEmpty ? snapshot.docs.last : null,
    );
  }

  /// Returns all featured stories for the home screen.
  ///
  /// Featured stories are approved stories where `isFeatured == true`,
  /// sorted by [createdAt] descending.
  Future<List<SuccessStory>> getFeaturedStories() async {
    final snapshot = await _storiesRef
        .where('isApproved', isEqualTo: true)
        .where('isFeatured', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(5)
        .get();

    return snapshot.docs.map((doc) => _storyFromDoc(doc)).toList();
  }

  /// Returns the total count of approved success stories.
  ///
  /// This is used to display "X,XXX+ couples matched" banners.
  Future<int> getCoupleCount() async {
    final snapshot = await _storiesRef
        .where('isApproved', isEqualTo: true)
        .count()
        .get();

    return snapshot.count ?? 0;
  }

  /// Checks whether a profile with the given [profileId] exists.
  ///
  /// Searches the `profiles` collection by document ID. Returns `true`
  /// if the document exists.
  Future<bool> profileExists(String profileId) async {
    final doc = await _firestore.collection('profiles').doc(profileId).get();
    return doc.exists;
  }

  // ========================================================================
  // Write Operations
  // ========================================================================

  /// Submits a new success story.
  ///
  /// The story is created with `isApproved: false` and `isVerified: false`
  /// so it requires admin review before becoming publicly visible.
  ///
  /// Returns the document ID of the newly created story.
  Future<String> submitStory(SuccessStory story) async {
    final docRef = _storiesRef.doc();
    final now = Timestamp.fromDate(DateTime.now());

    final data = <String, dynamic>{
      'id': docRef.id,
      'partnerOneId': story.partnerOneId,
      'partnerTwoId': story.partnerTwoId,
      'partnerOneName': story.partnerOneName,
      'partnerTwoName': story.partnerTwoName,
      'storyText': story.storyText,
      'photoUrls': story.photoUrls,
      'weddingDate': story.weddingDate != null
          ? Timestamp.fromDate(story.weddingDate!)
          : null,
      'isVerified': false,
      'isApproved': false,
      'isFeatured': false,
      'createdAt': now,
      'submittedBy': _currentUid,
    };

    await docRef.set(data);
    return docRef.id;
  }

  // ========================================================================
  // Photo Upload
  // ========================================================================

  /// Uploads a list of image files to Firebase Storage under the
  /// `success_story_photos/` path.
  ///
  /// Returns a list of download URLs for all uploaded images.
  Future<List<String>> uploadPhotos(List<File> images) async {
    final urls = <String>[];

    for (final image in images) {
      final fileName = '${_uuid.v4()}.jpg';
      final ref = _storage.ref().child(_storagePath).child(fileName);

      final uploadTask = await ref.putFile(
        image,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      final url = await uploadTask.ref.getDownloadURL();
      urls.add(url);
    }

    return urls;
  }

  // ========================================================================
  // Helpers
  // ========================================================================

  /// Converts a Firestore document snapshot to a [SuccessStory] entity.
  SuccessStory _storyFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return SuccessStory(
      id: doc.id,
      partnerOneId: data['partnerOneId'] as String? ?? '',
      partnerTwoId: data['partnerTwoId'] as String? ?? '',
      partnerOneName: data['partnerOneName'] as String? ?? '',
      partnerTwoName: data['partnerTwoName'] as String? ?? '',
      storyText: data['storyText'] as String? ?? '',
      photoUrls: List<String>.from(data['photoUrls'] ?? []),
      weddingDate: _timestampToDateTime(data['weddingDate']),
      isVerified: data['isVerified'] as bool? ?? false,
      isApproved: data['isApproved'] as bool? ?? false,
      createdAt:
          _timestampToDateTime(data['createdAt']) ?? DateTime.now(),
    );
  }

  /// Safely converts a Firestore [Timestamp] (or null) to a [DateTime].
  DateTime? _timestampToDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
