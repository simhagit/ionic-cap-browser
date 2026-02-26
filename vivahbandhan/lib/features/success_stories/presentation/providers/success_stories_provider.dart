import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vivahbandhan/features/success_stories/data/repositories/success_stories_repository.dart';
import 'package:vivahbandhan/features/success_stories/domain/entities/success_story.dart';

// =============================================================================
// Repository Provider
// =============================================================================

/// Provides a singleton [SuccessStoriesRepository] instance.
final successStoriesRepositoryProvider =
    Provider<SuccessStoriesRepository>((ref) {
  return SuccessStoriesRepository();
});

// =============================================================================
// Approved Stories Provider (paginated)
// =============================================================================

/// Holds the current pagination state for the success stories list.
class StoriesPaginationState {
  const StoriesPaginationState({
    this.stories = const [],
    this.lastDocument,
    this.isLoadingMore = false,
    this.hasMore = true,
  });

  final List<SuccessStory> stories;
  final DocumentSnapshot? lastDocument;
  final bool isLoadingMore;
  final bool hasMore;

  StoriesPaginationState copyWith({
    List<SuccessStory>? stories,
    DocumentSnapshot? lastDocument,
    bool? isLoadingMore,
    bool? hasMore,
  }) {
    return StoriesPaginationState(
      stories: stories ?? this.stories,
      lastDocument: lastDocument ?? this.lastDocument,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

/// Fetches the first page of approved success stories from Firestore.
///
/// This provider returns a [StoriesPaginationState] containing the initial
/// batch of stories and the cursor for subsequent pages. Use
/// [storiesPaginationControllerProvider] to load additional pages.
final successStoriesProvider =
    FutureProvider<StoriesPaginationState>((ref) async {
  final repo = ref.watch(successStoriesRepositoryProvider);
  final result = await repo.getApprovedStories(limit: 10);

  return StoriesPaginationState(
    stories: result.stories,
    lastDocument: result.lastDocument,
    hasMore: result.stories.length >= 10,
  );
});

// =============================================================================
// Pagination Controller
// =============================================================================

/// A [StateNotifier] that manages paginated loading of success stories.
///
/// The initial page is loaded by [successStoriesProvider]; this controller
/// appends subsequent pages via [loadMore].
final storiesPaginationControllerProvider = StateNotifierProvider<
    StoriesPaginationController, StoriesPaginationState>((ref) {
  final initialAsync = ref.watch(successStoriesProvider);
  final repo = ref.watch(successStoriesRepositoryProvider);

  final initial = initialAsync.whenOrNull(data: (s) => s);

  return StoriesPaginationController(
    repo,
    initial ?? const StoriesPaginationState(),
  );
});

/// Controller for infinite-scroll pagination of success stories.
class StoriesPaginationController
    extends StateNotifier<StoriesPaginationState> {
  StoriesPaginationController(this._repository, StoriesPaginationState initial)
      : super(initial);

  final SuccessStoriesRepository _repository;

  /// Loads the next page of approved stories.
  ///
  /// Does nothing if already loading or if no more pages remain.
  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);

    try {
      final result = await _repository.getApprovedStories(
        limit: 10,
        lastDocument: state.lastDocument,
      );

      state = StoriesPaginationState(
        stories: [...state.stories, ...result.stories],
        lastDocument: result.lastDocument ?? state.lastDocument,
        isLoadingMore: false,
        hasMore: result.stories.length >= 10,
      );
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
    }
  }
}

// =============================================================================
// Featured Stories Provider
// =============================================================================

/// Fetches featured success stories for the home screen.
///
/// Featured stories are approved stories that have been manually marked
/// as `isFeatured == true` by an admin.
final featuredStoriesProvider =
    FutureProvider<List<SuccessStory>>((ref) async {
  final repo = ref.watch(successStoriesRepositoryProvider);
  return repo.getFeaturedStories();
});

// =============================================================================
// Couple Count Provider
// =============================================================================

/// Returns the total number of approved success stories (couples matched).
///
/// Used for the "X,XXX+ couples matched" banner display.
final coupleCountProvider = FutureProvider<int>((ref) async {
  final repo = ref.watch(successStoriesRepositoryProvider);
  return repo.getCoupleCount();
});

// =============================================================================
// Story Submission Controller
// =============================================================================

/// Tracks the state of a story submission operation.
enum StorySubmissionStatus { idle, loading, success, error }

/// State emitted by [StorySubmissionController].
class StorySubmissionState {
  const StorySubmissionState({
    this.status = StorySubmissionStatus.idle,
    this.errorMessage,
    this.successMessage,
  });

  final StorySubmissionStatus status;
  final String? errorMessage;
  final String? successMessage;

  bool get isLoading => status == StorySubmissionStatus.loading;
  bool get isError => status == StorySubmissionStatus.error;
  bool get isSuccess => status == StorySubmissionStatus.success;

  StorySubmissionState copyWith({
    StorySubmissionStatus? status,
    String? errorMessage,
    String? successMessage,
  }) {
    return StorySubmissionState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

/// Provides a [StorySubmissionController] for submitting success stories and
/// uploading associated photos.
final storySubmissionProvider =
    StateNotifierProvider<StorySubmissionController, StorySubmissionState>(
        (ref) {
  return StorySubmissionController(
    ref.read(successStoriesRepositoryProvider),
  );
});

/// Controller that handles story submission and photo uploads.
class StorySubmissionController extends StateNotifier<StorySubmissionState> {
  StorySubmissionController(this._repository)
      : super(const StorySubmissionState());

  final SuccessStoriesRepository _repository;

  // ---------------------------------------------------------------------------
  // Submit Story
  // ---------------------------------------------------------------------------

  /// Submits a new success story for admin review.
  ///
  /// The story is persisted with `isApproved: false` and `isVerified: false`
  /// so it must go through moderation before being publicly visible.
  ///
  /// Returns `true` on success, `false` on failure.
  Future<bool> submitStory(SuccessStory story) async {
    state = const StorySubmissionState(
      status: StorySubmissionStatus.loading,
    );

    try {
      await _repository.submitStory(story);
      state = const StorySubmissionState(
        status: StorySubmissionStatus.success,
        successMessage:
            'Thank you! Your story will be reviewed and published within 48 hours.',
      );
      return true;
    } catch (e) {
      state = StorySubmissionState(
        status: StorySubmissionStatus.error,
        errorMessage: 'Failed to submit story: ${e.toString()}',
      );
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Upload Story Photos
  // ---------------------------------------------------------------------------

  /// Uploads couple photos to Firebase Storage.
  ///
  /// Returns the list of download URLs on success, or an empty list on failure.
  Future<List<String>> uploadStoryPhotos(List<File> images) async {
    state = const StorySubmissionState(
      status: StorySubmissionStatus.loading,
    );

    try {
      final urls = await _repository.uploadPhotos(images);
      state = const StorySubmissionState(
        status: StorySubmissionStatus.idle,
      );
      return urls;
    } catch (e) {
      state = StorySubmissionState(
        status: StorySubmissionStatus.error,
        errorMessage: 'Failed to upload photos: ${e.toString()}',
      );
      return [];
    }
  }

  // ---------------------------------------------------------------------------
  // Validate Profile IDs
  // ---------------------------------------------------------------------------

  /// Checks whether a profile ID exists in the `profiles` collection.
  Future<bool> validateProfileId(String profileId) async {
    try {
      return await _repository.profileExists(profileId);
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Reset
  // ---------------------------------------------------------------------------

  /// Resets the controller state back to idle.
  void resetState() {
    state = const StorySubmissionState();
  }
}
