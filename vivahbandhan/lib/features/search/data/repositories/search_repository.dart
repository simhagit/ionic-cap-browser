import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:vivahbandhan/core/constants/app_constants.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/features/profile/data/models/user_profile_model.dart';
import 'package:vivahbandhan/features/profile/domain/entities/user_profile.dart';
import 'package:vivahbandhan/features/search/domain/entities/search_filters.dart';

/// A saved search document stored in Firestore.
class SavedSearch {
  SavedSearch({
    required this.id,
    required this.userId,
    required this.name,
    required this.filters,
    required this.createdAt,
    this.lastUsedAt,
    this.resultCount,
  });

  final String id;
  final String userId;
  final String name;
  final SearchFilters filters;
  final DateTime createdAt;
  final DateTime? lastUsedAt;
  final int? resultCount;

  factory SavedSearch.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return SavedSearch(
      id: doc.id,
      userId: data['userId'] as String,
      name: data['name'] as String? ?? 'Untitled Search',
      filters: SearchFilters.fromJson(
        Map<String, dynamic>.from(data['filters'] as Map),
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastUsedAt: data['lastUsedAt'] != null
          ? (data['lastUsedAt'] as Timestamp).toDate()
          : null,
      resultCount: data['resultCount'] as int?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'name': name,
      'filters': filters.toJson(),
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUsedAt':
          lastUsedAt != null ? Timestamp.fromDate(lastUsedAt!) : null,
      'resultCount': resultCount,
    };
  }
}

/// Repository for executing profile searches and managing saved searches
/// against Cloud Firestore.
///
/// The repository translates [SearchFilters] into Firestore compound queries,
/// supports cursor-based pagination via [startAfterDocument], and provides
/// CRUD operations for saved searches stored under
/// `users/{uid}/savedSearches`.
class SearchRepository {
  SearchRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// Number of profiles fetched per page.
  static const int pageSize = 20;

  /// The Firestore collection name for saved searches (subcollection of users).
  static const String _savedSearchesSubcollection = 'savedSearches';

  // ══════════════════════════════════════════════════════════════════════════
  // Search Profiles
  // ══════════════════════════════════════════════════════════════════════════

  /// Searches for profiles matching the given [filters].
  ///
  /// Returns a tuple of the matched [UserProfile] list and the last
  /// [DocumentSnapshot] for pagination. Pass the returned snapshot as
  /// [startAfterDocument] in subsequent calls to fetch the next page.
  ///
  /// If [filters.profileId] is set, performs a direct lookup by profile ID
  /// instead of a filtered query.
  Future<({List<UserProfile> profiles, DocumentSnapshot? lastDocument})>
      searchProfiles({
    required SearchFilters filters,
    DocumentSnapshot? startAfterDocument,
    int limit = pageSize,
  }) async {
    // ── Direct profile ID lookup ──────────────────────────────────────────
    if (filters.profileId != null && filters.profileId!.isNotEmpty) {
      return _searchByProfileId(filters.profileId!);
    }

    // ── Build compound query ──────────────────────────────────────────────
    Query<Map<String, dynamic>> query = _firestore
        .collection(AppConstants.profilesCollection)
        .where('profileStatus', isEqualTo: ProfileStatus.active.jsonValue);

    query = _applyFilters(query, filters);
    query = _applySorting(query, filters.sortBy);
    query = query.limit(limit);

    if (startAfterDocument != null) {
      query = query.startAfterDocument(startAfterDocument);
    }

    final snapshot = await query.get();

    final profiles = snapshot.docs.map((doc) {
      return UserProfileModel.fromFirestore(doc, null);
    }).toList();

    final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

    return (profiles: profiles, lastDocument: lastDoc);
  }

  /// Fetches a single profile by its public profile ID (e.g. VB1234567).
  Future<({List<UserProfile> profiles, DocumentSnapshot? lastDocument})>
      _searchByProfileId(String profileId) async {
    final normalised = profileId.toUpperCase().trim();

    final snapshot = await _firestore
        .collection(AppConstants.profilesCollection)
        .where('profileId', isEqualTo: normalised)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return (profiles: <UserProfile>[], lastDocument: null);
    }

    final profile = UserProfileModel.fromFirestore(snapshot.docs.first, null);
    return (profiles: [profile], lastDocument: null);
  }

  /// Applies the non-trivial filter fields to [query].
  ///
  /// Firestore limits compound queries to a single inequality field,
  /// so age-range filtering uses the `age` field as the inequality and
  /// remaining list-based filters use `whereIn` / `arrayContainsAny`.
  /// Filters that cannot be expressed in Firestore are applied
  /// client-side in [_postFilter].
  Query<Map<String, dynamic>> _applyFilters(
    Query<Map<String, dynamic>> query,
    SearchFilters filters,
  ) {
    // ── Age range (inequality) ────────────────────────────────────────────
    if (filters.ageMin != 18) {
      query = query.where('age', isGreaterThanOrEqualTo: filters.ageMin);
    }
    if (filters.ageMax != 70) {
      query = query.where('age', isLessThanOrEqualTo: filters.ageMax);
    }

    // ── Religion ──────────────────────────────────────────────────────────
    // Firestore `whereIn` supports up to 30 values.
    if (filters.religions.isNotEmpty && filters.religions.length <= 30) {
      query = query.where('religion', whereIn: filters.religions);
    }

    // ── Marital status ────────────────────────────────────────────────────
    if (filters.maritalStatuses.isNotEmpty &&
        filters.maritalStatuses.length <= 30) {
      query =
          query.where('maritalStatus', whereIn: filters.maritalStatuses);
    }

    // ── Country ───────────────────────────────────────────────────────────
    if (filters.countries.isNotEmpty && filters.countries.length <= 30) {
      query = query.where('country', whereIn: filters.countries);
    }

    // ── State ─────────────────────────────────────────────────────────────
    if (filters.states.isNotEmpty && filters.states.length <= 30) {
      query = query.where('state', whereIn: filters.states);
    }

    // ── City ──────────────────────────────────────────────────────────────
    if (filters.cities.isNotEmpty && filters.cities.length <= 30) {
      query = query.where('city', whereIn: filters.cities);
    }

    // ── Mother tongue ─────────────────────────────────────────────────────
    if (filters.motherTongues.isNotEmpty &&
        filters.motherTongues.length <= 30) {
      query = query.where('motherTongue', whereIn: filters.motherTongues);
    }

    // ── Education ─────────────────────────────────────────────────────────
    if (filters.educationLevels.isNotEmpty &&
        filters.educationLevels.length <= 30) {
      query =
          query.where('education', whereIn: filters.educationLevels);
    }

    // ── Photo only ────────────────────────────────────────────────────────
    if (filters.photoOnly) {
      query = query.where('profilePhotoUrl', isNull: false);
    }

    // ── Verified only ─────────────────────────────────────────────────────
    if (filters.verifiedOnly) {
      query = query.where('idVerified', isEqualTo: true);
    }

    // ── Manglik status ────────────────────────────────────────────────────
    if (filters.manglikStatus != null) {
      query = query.where('manglik', isEqualTo: filters.manglikStatus);
    }

    // ── Dosham status ─────────────────────────────────────────────────────
    if (filters.doshamStatus != null) {
      query = query.where('dosham', isEqualTo: filters.doshamStatus);
    }

    // ── Created by ────────────────────────────────────────────────────────
    if (filters.createdBy.isNotEmpty && filters.createdBy.length <= 30) {
      query = query.where('createdBy', whereIn: filters.createdBy);
    }

    // ── Active within days ────────────────────────────────────────────────
    if (filters.activeWithinDays != null) {
      final cutoff = DateTime.now().subtract(
        Duration(days: filters.activeWithinDays!),
      );
      query = query.where(
        'lastActive',
        isGreaterThanOrEqualTo: Timestamp.fromDate(cutoff),
      );
    }

    return query;
  }

  /// Applies sorting to the query based on [sortBy].
  Query<Map<String, dynamic>> _applySorting(
    Query<Map<String, dynamic>> query,
    SearchSortBy sortBy,
  ) {
    switch (sortBy) {
      case SearchSortBy.newest:
        return query.orderBy('createdAt', descending: true);
      case SearchSortBy.lastActive:
        return query.orderBy('lastActive', descending: true);
      case SearchSortBy.ageAsc:
        return query.orderBy('age', descending: false);
      case SearchSortBy.ageDesc:
        return query.orderBy('age', descending: true);
      case SearchSortBy.relevance:
        // Default Firestore ordering (by document ID / relevance).
        return query.orderBy('lastActive', descending: true);
    }
  }

  /// Client-side post-filtering for fields that cannot be expressed
  /// as Firestore query constraints (e.g. height range, income brackets,
  /// occupation lists, diet, caste, online-now).
  ///
  /// Call this on the results returned from Firestore to refine them
  /// before displaying to the user.
  List<UserProfile> postFilter(
    List<UserProfile> profiles,
    SearchFilters filters,
  ) {
    return profiles.where((p) {
      // Height range
      if (p.heightInCm < filters.heightMin ||
          p.heightInCm > filters.heightMax) {
        return false;
      }

      // Caste
      if (filters.castes.isNotEmpty &&
          !filters.castes.contains(p.caste)) {
        return false;
      }

      // Occupation
      if (filters.occupations.isNotEmpty &&
          !filters.occupations.contains(p.occupation)) {
        return false;
      }

      // Diet
      if (filters.dietPreferences.isNotEmpty &&
          !filters.dietPreferences.contains(p.diet.jsonValue)) {
        return false;
      }

      // Annual income
      if (filters.annualIncomeMin != null) {
        if (p.annualIncome.index < filters.annualIncomeMin!) {
          return false;
        }
      }
      if (filters.annualIncomeMax != null) {
        if (p.annualIncome.index > filters.annualIncomeMax!) {
          return false;
        }
      }

      // Online now (approximation: active within last 15 minutes)
      if (filters.onlineNow) {
        final fifteenMinutesAgo =
            DateTime.now().subtract(const Duration(minutes: 15));
        if (p.lastActive.isBefore(fifteenMinutesAgo)) {
          return false;
        }
      }

      // Photo only (double-check: photoUrl is not empty)
      if (filters.photoOnly &&
          (p.profilePhotoUrl == null || p.profilePhotoUrl!.isEmpty)) {
        return false;
      }

      return true;
    }).toList();
  }

  // ══════════════════════════════════════════════════════════════════════════
  // Saved Searches
  // ══════════════════════════════════════════════════════════════════════════

  /// Returns the saved-searches subcollection for the current user.
  CollectionReference<Map<String, dynamic>> get _savedSearchesRef {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('User must be authenticated to access saved searches.');
    }
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .collection(_savedSearchesSubcollection);
  }

  /// Loads all saved searches for the authenticated user, ordered by
  /// most recently used first.
  Future<List<SavedSearch>> loadSavedSearches() async {
    final snapshot = await _savedSearchesRef
        .orderBy('lastUsedAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => SavedSearch.fromFirestore(doc))
        .toList();
  }

  /// Saves a new search filter set to Firestore.
  ///
  /// Returns the Firestore document ID of the newly created saved search.
  Future<String> saveSearch({
    required SearchFilters filters,
    String? name,
    int? resultCount,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('User must be authenticated to save a search.');
    }

    final now = DateTime.now();
    final savedSearch = SavedSearch(
      id: '', // Will be assigned by Firestore.
      userId: uid,
      name: name ?? filters.filterSummary,
      filters: filters,
      createdAt: now,
      lastUsedAt: now,
      resultCount: resultCount,
    );

    final docRef = await _savedSearchesRef.add(savedSearch.toFirestore());
    return docRef.id;
  }

  /// Updates the [lastUsedAt] timestamp and optional [resultCount] for
  /// an existing saved search.
  Future<void> updateSavedSearchUsage({
    required String savedSearchId,
    int? resultCount,
  }) async {
    await _savedSearchesRef.doc(savedSearchId).update({
      'lastUsedAt': Timestamp.fromDate(DateTime.now()),
      if (resultCount != null) 'resultCount': resultCount,
    });
  }

  /// Deletes a saved search by its Firestore document ID.
  Future<void> deleteSavedSearch(String savedSearchId) async {
    await _savedSearchesRef.doc(savedSearchId).delete();
  }
}
