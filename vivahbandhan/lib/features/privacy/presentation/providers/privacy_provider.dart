import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vivahbandhan/core/constants/app_constants.dart';

// =============================================================================
// Privacy settings state
// =============================================================================

class PrivacySettings {
  const PrivacySettings({
    this.photoPrivacy = PhotoPrivacyOption.visibleToAll,
    this.profileVisibility = ProfileVisibilityOption.allMembers,
    this.contactAfterMutualMatch = true,
    this.incognitoBrowsing = false,
    this.showActivityStatus = true,
    this.showLastActive = true,
    this.twoFactorEnabled = false,
  });

  final PhotoPrivacyOption photoPrivacy;
  final ProfileVisibilityOption profileVisibility;
  final bool contactAfterMutualMatch;
  final bool incognitoBrowsing;
  final bool showActivityStatus;
  final bool showLastActive;
  final bool twoFactorEnabled;

  PrivacySettings copyWith({
    PhotoPrivacyOption? photoPrivacy,
    ProfileVisibilityOption? profileVisibility,
    bool? contactAfterMutualMatch,
    bool? incognitoBrowsing,
    bool? showActivityStatus,
    bool? showLastActive,
    bool? twoFactorEnabled,
  }) {
    return PrivacySettings(
      photoPrivacy: photoPrivacy ?? this.photoPrivacy,
      profileVisibility: profileVisibility ?? this.profileVisibility,
      contactAfterMutualMatch:
          contactAfterMutualMatch ?? this.contactAfterMutualMatch,
      incognitoBrowsing: incognitoBrowsing ?? this.incognitoBrowsing,
      showActivityStatus: showActivityStatus ?? this.showActivityStatus,
      showLastActive: showLastActive ?? this.showLastActive,
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
    );
  }

  Map<String, dynamic> toMap() => {
        'photoPrivacy': photoPrivacy.name,
        'profileVisibility': profileVisibility.name,
        'contactAfterMutualMatch': contactAfterMutualMatch,
        'incognitoBrowsing': incognitoBrowsing,
        'showActivityStatus': showActivityStatus,
        'showLastActive': showLastActive,
        'twoFactorEnabled': twoFactorEnabled,
      };

  factory PrivacySettings.fromMap(Map<String, dynamic> map) {
    return PrivacySettings(
      photoPrivacy: PhotoPrivacyOption.values.firstWhere(
        (e) => e.name == map['photoPrivacy'],
        orElse: () => PhotoPrivacyOption.visibleToAll,
      ),
      profileVisibility: ProfileVisibilityOption.values.firstWhere(
        (e) => e.name == map['profileVisibility'],
        orElse: () => ProfileVisibilityOption.allMembers,
      ),
      contactAfterMutualMatch:
          map['contactAfterMutualMatch'] as bool? ?? true,
      incognitoBrowsing: map['incognitoBrowsing'] as bool? ?? false,
      showActivityStatus: map['showActivityStatus'] as bool? ?? true,
      showLastActive: map['showLastActive'] as bool? ?? true,
      twoFactorEnabled: map['twoFactorEnabled'] as bool? ?? false,
    );
  }
}

enum PhotoPrivacyOption {
  visibleToAll('Visible to All'),
  premiumMembersOnly('Premium Members Only'),
  onRequest('On Request'),
  passwordProtected('Password Protected');

  const PhotoPrivacyOption(this.displayName);
  final String displayName;
}

enum ProfileVisibilityOption {
  allMembers('All Members'),
  premiumOnly('Premium Members Only'),
  onlyShortlisted('Only Shortlisted');

  const ProfileVisibilityOption(this.displayName);
  final String displayName;
}

// =============================================================================
// Privacy settings provider -- fetches from Firestore
// =============================================================================

final privacySettingsProvider =
    FutureProvider<PrivacySettings>((ref) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return const PrivacySettings();

  final doc = await FirebaseFirestore.instance
      .collection(AppConstants.profilesCollection)
      .where('uid', isEqualTo: uid)
      .limit(1)
      .get();

  if (doc.docs.isEmpty) return const PrivacySettings();

  final data = doc.docs.first.data();
  final privacyMap = data['privacySettings'] as Map<String, dynamic>?;
  if (privacyMap == null) return const PrivacySettings();

  return PrivacySettings.fromMap(privacyMap);
});

// =============================================================================
// Privacy controller provider
// =============================================================================

final privacyControllerProvider =
    StateNotifierProvider<PrivacyController, PrivacyControllerState>((ref) {
  return PrivacyController(ref);
});

class PrivacyControllerState {
  const PrivacyControllerState({
    this.isLoading = false,
    this.isSaved = false,
    this.error,
    this.settings = const PrivacySettings(),
  });

  final bool isLoading;
  final bool isSaved;
  final String? error;
  final PrivacySettings settings;

  PrivacyControllerState copyWith({
    bool? isLoading,
    bool? isSaved,
    String? error,
    PrivacySettings? settings,
  }) {
    return PrivacyControllerState(
      isLoading: isLoading ?? this.isLoading,
      isSaved: isSaved ?? this.isSaved,
      error: error,
      settings: settings ?? this.settings,
    );
  }
}

class PrivacyController extends StateNotifier<PrivacyControllerState> {
  PrivacyController(this._ref) : super(const PrivacyControllerState());

  final Ref _ref;

  /// Loads the current privacy settings from Firestore.
  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    try {
      final settings = await _ref.read(privacySettingsProvider.future);
      state = state.copyWith(isLoading: false, settings: settings);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load privacy settings: $e',
      );
    }
  }

  /// Updates a field locally before saving.
  void updateSettings(PrivacySettings settings) {
    state = state.copyWith(settings: settings, isSaved: false);
  }

  /// Saves the current privacy settings to Firestore.
  Future<void> save() async {
    state = state.copyWith(isLoading: true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) throw Exception('User not authenticated');

      final query = await FirebaseFirestore.instance
          .collection(AppConstants.profilesCollection)
          .where('uid', isEqualTo: uid)
          .limit(1)
          .get();

      if (query.docs.isEmpty) throw Exception('Profile not found');

      await query.docs.first.reference.update({
        'privacySettings': state.settings.toMap(),
      });

      _ref.invalidate(privacySettingsProvider);

      state = state.copyWith(isLoading: false, isSaved: true);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to save: $e',
      );
    }
  }
}

// =============================================================================
// Blocked profiles provider
// =============================================================================

class BlockedProfile {
  const BlockedProfile({
    required this.uid,
    required this.name,
    this.photoUrl,
    required this.blockedDate,
  });

  final String uid;
  final String name;
  final String? photoUrl;
  final DateTime blockedDate;
}

final blockedProfilesProvider =
    FutureProvider<List<BlockedProfile>>((ref) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return [];

  final query = await FirebaseFirestore.instance
      .collection(AppConstants.profilesCollection)
      .where('uid', isEqualTo: uid)
      .limit(1)
      .get();

  if (query.docs.isEmpty) return [];

  final blockedList =
      query.docs.first.data()['blockedProfiles'] as List<dynamic>? ?? [];

  final List<BlockedProfile> results = [];
  for (final blocked in blockedList) {
    final map = blocked as Map<String, dynamic>;
    results.add(BlockedProfile(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? 'Unknown',
      photoUrl: map['photoUrl'] as String?,
      blockedDate: map['blockedDate'] != null
          ? (map['blockedDate'] as Timestamp).toDate()
          : DateTime.now(),
    ));
  }

  return results;
});

/// Provider for unblocking a profile.
final unblockProfileProvider =
    FutureProvider.family<void, String>((ref, targetUid) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return;

  final query = await FirebaseFirestore.instance
      .collection(AppConstants.profilesCollection)
      .where('uid', isEqualTo: uid)
      .limit(1)
      .get();

  if (query.docs.isEmpty) return;

  final blockedList =
      query.docs.first.data()['blockedProfiles'] as List<dynamic>? ?? [];

  blockedList.removeWhere((item) => (item as Map)['uid'] == targetUid);

  await query.docs.first.reference.update({
    'blockedProfiles': blockedList,
  });

  ref.invalidate(blockedProfilesProvider);
});
