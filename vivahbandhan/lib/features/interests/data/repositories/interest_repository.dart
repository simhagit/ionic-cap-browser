import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:vivahbandhan/core/constants/app_constants.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/features/interests/domain/entities/interest.dart';

/// Firestore repository for all interest (connection request) operations.
///
/// Uses the `interests` top-level collection. Each document stores
/// [fromProfileId] and [toProfileId] so that both sender and receiver can
/// query their respective interests efficiently with composite indexes.
class InterestRepository {
  InterestRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _interestsRef =>
      _firestore.collection(AppConstants.interestsCollection);

  /// The currently signed-in user's UID. Throws if not authenticated.
  String get _currentUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('User is not authenticated.');
    return uid;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Streams (real-time)
  // ─────────────────────────────────────────────────────────────────────────

  /// Stream of interests **received** by the current user.
  Stream<List<Interest>> receivedInterests() {
    return _interestsRef
        .where('toProfileId', isEqualTo: _currentUid)
        .where('status', whereIn: [
          InterestStatus.pending.jsonValue,
          InterestStatus.accepted.jsonValue,
          InterestStatus.declined.jsonValue,
        ])
        .orderBy('sentAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => _interestFromDoc(doc))
            .toList());
  }

  /// Stream of interests **sent** by the current user.
  Stream<List<Interest>> sentInterests() {
    return _interestsRef
        .where('fromProfileId', isEqualTo: _currentUid)
        .orderBy('sentAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => _interestFromDoc(doc))
            .toList());
  }

  /// Stream of **accepted** interests (mutual matches) for the current user.
  ///
  /// Returns interests where the current user is either sender or receiver
  /// AND the status is [InterestStatus.accepted].
  Stream<List<Interest>> acceptedInterests() {
    // Firestore does not support OR across different fields in a single query,
    // so we merge two streams.
    final sentAccepted = _interestsRef
        .where('fromProfileId', isEqualTo: _currentUid)
        .where('status', isEqualTo: InterestStatus.accepted.jsonValue)
        .orderBy('respondedAt', descending: true)
        .snapshots();

    final receivedAccepted = _interestsRef
        .where('toProfileId', isEqualTo: _currentUid)
        .where('status', isEqualTo: InterestStatus.accepted.jsonValue)
        .orderBy('respondedAt', descending: true)
        .snapshots();

    return _mergeSnapshots(sentAccepted, receivedAccepted);
  }

  /// Stream of **declined** interests involving the current user.
  Stream<List<Interest>> declinedInterests() {
    final sentDeclined = _interestsRef
        .where('fromProfileId', isEqualTo: _currentUid)
        .where('status', isEqualTo: InterestStatus.declined.jsonValue)
        .orderBy('sentAt', descending: true)
        .snapshots();

    final receivedDeclined = _interestsRef
        .where('toProfileId', isEqualTo: _currentUid)
        .where('status', isEqualTo: InterestStatus.declined.jsonValue)
        .orderBy('sentAt', descending: true)
        .snapshots();

    return _mergeSnapshots(sentDeclined, receivedDeclined);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Write operations
  // ─────────────────────────────────────────────────────────────────────────

  /// Sends an interest from the current user to [toProfileId].
  ///
  /// An optional personalised [message] can be attached.
  /// Returns the newly created interest's document ID.
  Future<String> sendInterest({
    required String toProfileId,
    required String fromProfileName,
    required String toProfileName,
    String? fromProfilePhotoUrl,
    String? toProfilePhotoUrl,
    String? message,
  }) async {
    // Prevent duplicate pending interests.
    final existing = await _interestsRef
        .where('fromProfileId', isEqualTo: _currentUid)
        .where('toProfileId', isEqualTo: toProfileId)
        .where('status', isEqualTo: InterestStatus.pending.jsonValue)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      throw Exception('You already have a pending interest to this profile.');
    }

    final docRef = _interestsRef.doc();
    final now = DateTime.now();

    final data = <String, dynamic>{
      'id': docRef.id,
      'fromProfileId': _currentUid,
      'toProfileId': toProfileId,
      'fromProfileName': fromProfileName,
      'toProfileName': toProfileName,
      'fromProfilePhotoUrl': fromProfilePhotoUrl,
      'toProfilePhotoUrl': toProfilePhotoUrl,
      'status': InterestStatus.pending.jsonValue,
      'message': message,
      'sentAt': Timestamp.fromDate(now),
      'respondedAt': null,
      'isViewed': false,
    };

    await docRef.set(data);
    return docRef.id;
  }

  /// Accepts a received interest.
  Future<void> acceptInterest(String interestId) async {
    await _interestsRef.doc(interestId).update({
      'status': InterestStatus.accepted.jsonValue,
      'respondedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  /// Declines a received interest.
  Future<void> declineInterest(String interestId) async {
    await _interestsRef.doc(interestId).update({
      'status': InterestStatus.declined.jsonValue,
      'respondedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  /// Withdraws a sent interest that is still pending.
  Future<void> withdrawInterest(String interestId) async {
    await _interestsRef.doc(interestId).update({
      'status': InterestStatus.withdrawn.jsonValue,
      'respondedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  /// Marks a received interest as viewed.
  Future<void> markAsViewed(String interestId) async {
    await _interestsRef.doc(interestId).update({'isViewed': true});
  }

  /// Deletes all declined interests older than [days] for the current user.
  Future<void> clearDeclinedInterests({int days = 0}) async {
    final cutoff = DateTime.now().subtract(Duration(days: days));

    final sentDeclined = await _interestsRef
        .where('fromProfileId', isEqualTo: _currentUid)
        .where('status', isEqualTo: InterestStatus.declined.jsonValue)
        .get();

    final receivedDeclined = await _interestsRef
        .where('toProfileId', isEqualTo: _currentUid)
        .where('status', isEqualTo: InterestStatus.declined.jsonValue)
        .get();

    final batch = _firestore.batch();
    for (final doc in [...sentDeclined.docs, ...receivedDeclined.docs]) {
      final sentAt = (doc.data()['sentAt'] as Timestamp?)?.toDate();
      if (sentAt == null || sentAt.isBefore(cutoff)) {
        batch.delete(doc.reference);
      }
    }
    await batch.commit();
  }

  /// Returns the number of interests sent today by the current user.
  Future<int> todaysSentCount() async {
    final startOfDay = DateTime.now().copyWith(
      hour: 0,
      minute: 0,
      second: 0,
      millisecond: 0,
    );

    final snapshot = await _interestsRef
        .where('fromProfileId', isEqualTo: _currentUid)
        .where('sentAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .get();

    return snapshot.docs.length;
  }

  /// Sends a reminder for a pending interest (premium feature).
  Future<void> sendReminder(String interestId) async {
    await _interestsRef.doc(interestId).update({
      'lastReminderAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────────────────

  /// Converts a Firestore document snapshot to an [Interest] entity.
  Interest _interestFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Interest(
      id: doc.id,
      fromProfileId: data['fromProfileId'] as String,
      toProfileId: data['toProfileId'] as String,
      fromProfileName: data['fromProfileName'] as String? ?? '',
      toProfileName: data['toProfileName'] as String? ?? '',
      fromProfilePhotoUrl: data['fromProfilePhotoUrl'] as String?,
      toProfilePhotoUrl: data['toProfilePhotoUrl'] as String?,
      status: InterestStatus.fromJsonValue(data['status'] as String?) ??
          InterestStatus.pending,
      message: data['message'] as String?,
      sentAt: (data['sentAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      respondedAt: (data['respondedAt'] as Timestamp?)?.toDate(),
      isViewed: data['isViewed'] as bool? ?? false,
    );
  }

  /// Merges two Firestore snapshot streams, deduplicates by document ID, and
  /// sorts the combined results by [sentAt] descending.
  Stream<List<Interest>> _mergeSnapshots(
    Stream<QuerySnapshot<Map<String, dynamic>>> streamA,
    Stream<QuerySnapshot<Map<String, dynamic>>> streamB,
  ) {
    return streamA.asyncExpand((snapshotA) {
      return streamB.map((snapshotB) {
        final allDocs = <String, DocumentSnapshot<Map<String, dynamic>>>{};
        for (final doc in snapshotA.docs) {
          allDocs[doc.id] = doc;
        }
        for (final doc in snapshotB.docs) {
          allDocs[doc.id] = doc;
        }
        final interests = allDocs.values
            .map((doc) => _interestFromDoc(doc))
            .toList()
          ..sort((a, b) => b.sentAt.compareTo(a.sentAt));
        return interests;
      });
    });
  }
}
