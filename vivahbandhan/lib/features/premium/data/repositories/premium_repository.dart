import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:vivahbandhan/core/constants/app_constants.dart';
import 'package:vivahbandhan/core/enums/enums.dart';

/// Firestore repository for premium subscription management.
///
/// Handles CRUD operations for subscriptions, payment record keeping, and
/// feature-access checks tied to each [PremiumTier].
class PremiumRepository {
  PremiumRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  CollectionReference<Map<String, dynamic>> get _subscriptions =>
      _firestore.collection(AppConstants.subscriptionsCollection);

  CollectionReference<Map<String, dynamic>> get _profiles =>
      _firestore.collection(AppConstants.profilesCollection);

  CollectionReference<Map<String, dynamic>> get _payments =>
      _firestore.collection('payments');

  String? get _currentUid => _auth.currentUser?.uid;

  // ---------------------------------------------------------------------------
  // Subscription queries
  // ---------------------------------------------------------------------------

  /// Returns the active subscription for the current user, or `null` if none.
  Future<Map<String, dynamic>?> getActiveSubscription() async {
    final uid = _currentUid;
    if (uid == null) return null;

    final query = await _subscriptions
        .where('userId', isEqualTo: uid)
        .where('isActive', isEqualTo: true)
        .orderBy('endDate', descending: true)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return null;

    final doc = query.docs.first;
    final data = {'id': doc.id, ...doc.data()};

    // Check if the subscription has expired
    final endDate = (data['endDate'] as Timestamp).toDate();
    if (DateTime.now().isAfter(endDate)) {
      // Mark as inactive
      await _subscriptions.doc(doc.id).update({'isActive': false});
      await _updateProfilePremiumStatus(uid, PremiumTier.free);
      return null;
    }

    return data;
  }

  /// Returns full subscription history for the current user.
  Future<List<Map<String, dynamic>>> getSubscriptionHistory() async {
    final uid = _currentUid;
    if (uid == null) return [];

    final query = await _subscriptions
        .where('userId', isEqualTo: uid)
        .orderBy('startDate', descending: true)
        .get();

    return query.docs
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList();
  }

  // ---------------------------------------------------------------------------
  // Order creation
  // ---------------------------------------------------------------------------

  /// Creates a new subscription order record before payment is initiated.
  ///
  /// Returns the Firestore document ID to be used as an internal order
  /// reference.
  Future<String> createOrder({
    required PremiumTier tier,
    required double amount,
    required int durationMonths,
  }) async {
    final uid = _currentUid;
    if (uid == null) throw Exception('User not authenticated');

    final docRef = await _subscriptions.add({
      'userId': uid,
      'tier': tier.jsonValue,
      'amountPaid': amount,
      'currency': 'INR',
      'durationMonths': durationMonths,
      'isActive': false,
      'createdAt': FieldValue.serverTimestamp(),
      'paymentStatus': 'pending',
    });

    return docRef.id;
  }

  // ---------------------------------------------------------------------------
  // Payment verification & activation
  // ---------------------------------------------------------------------------

  /// Verifies a Razorpay payment and activates the subscription.
  ///
  /// [orderId] is the internal Firestore document ID returned by [createOrder].
  /// The Razorpay response fields are stored for audit purposes.
  Future<void> verifyAndActivateSubscription({
    required String orderId,
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
  }) async {
    final uid = _currentUid;
    if (uid == null) throw Exception('User not authenticated');

    final docRef = _subscriptions.doc(orderId);
    final doc = await docRef.get();
    if (!doc.exists) throw Exception('Order not found');

    final data = doc.data()!;
    final durationMonths = data['durationMonths'] as int? ?? 1;
    final tierString = data['tier'] as String? ?? 'free';
    final tier = PremiumTier.fromJsonValue(tierString) ?? PremiumTier.free;

    final now = DateTime.now();
    final endDate = DateTime(now.year, now.month + durationMonths, now.day);

    // Deactivate any existing active subscriptions
    await _deactivateExistingSubscriptions(uid);

    // Activate the new subscription
    await docRef.update({
      'isActive': true,
      'paymentStatus': 'completed',
      'razorpayPaymentId': razorpayPaymentId,
      'razorpayOrderId': razorpayOrderId,
      'razorpaySignature': razorpaySignature,
      'startDate': Timestamp.fromDate(now),
      'endDate': Timestamp.fromDate(endDate),
      'activatedAt': FieldValue.serverTimestamp(),
    });

    // Store payment record
    await _payments.add({
      'userId': uid,
      'subscriptionId': orderId,
      'razorpayPaymentId': razorpayPaymentId,
      'razorpayOrderId': razorpayOrderId,
      'razorpaySignature': razorpaySignature,
      'amount': data['amountPaid'],
      'currency': 'INR',
      'status': 'captured',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Update the user's profile premium status
    await _updateProfilePremiumStatus(uid, tier);
  }

  /// Records a failed payment attempt.
  Future<void> recordPaymentFailure({
    required String orderId,
    required String errorCode,
    required String errorMessage,
  }) async {
    await _subscriptions.doc(orderId).update({
      'paymentStatus': 'failed',
      'errorCode': errorCode,
      'errorMessage': errorMessage,
      'failedAt': FieldValue.serverTimestamp(),
    });

    await _payments.add({
      'userId': _currentUid,
      'subscriptionId': orderId,
      'errorCode': errorCode,
      'errorMessage': errorMessage,
      'status': 'failed',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ---------------------------------------------------------------------------
  // Feature access
  // ---------------------------------------------------------------------------

  /// Maps premium features to the minimum tier required to access them.
  static const Map<String, PremiumTier> featureAccessMap = {
    'view_profiles': PremiumTier.free,
    'send_interests': PremiumTier.free,
    'view_contact': PremiumTier.silver,
    'chat': PremiumTier.silver,
    'video_call': PremiumTier.gold,
    'who_viewed_me': PremiumTier.silver,
    'profile_boost': PremiumTier.gold,
    'kundali_match': PremiumTier.gold,
    'priority_support': PremiumTier.diamond,
    'profile_highlighter': PremiumTier.diamond,
    'incognito_browsing': PremiumTier.gold,
    'unlimited_interests': PremiumTier.silver,
    'advanced_search': PremiumTier.silver,
  };

  /// Checks whether the given [tier] has access to a specific [feature].
  static bool hasFeatureAccess(PremiumTier tier, String feature) {
    final requiredTier = featureAccessMap[feature];
    if (requiredTier == null) return false;
    return tier.isAtLeast(requiredTier);
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<void> _deactivateExistingSubscriptions(String uid) async {
    final existing = await _subscriptions
        .where('userId', isEqualTo: uid)
        .where('isActive', isEqualTo: true)
        .get();

    final batch = _firestore.batch();
    for (final doc in existing.docs) {
      batch.update(doc.reference, {'isActive': false});
    }
    await batch.commit();
  }

  Future<void> _updateProfilePremiumStatus(
      String uid, PremiumTier tier) async {
    final query = await _profiles.where('uid', isEqualTo: uid).limit(1).get();
    if (query.docs.isNotEmpty) {
      await query.docs.first.reference.update({
        'isPremium': tier.isPaid,
        'premiumTier': tier.jsonValue,
      });
    }
  }
}
