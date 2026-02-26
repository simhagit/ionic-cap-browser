import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vivahbandhan/features/profile/domain/entities/user_profile.dart';
import 'package:vivahbandhan/features/search/data/repositories/search_repository.dart';
import 'package:vivahbandhan/features/search/domain/entities/search_filters.dart';

// ══════════════════════════════════════════════════════════════════════════════
// Search State
// ══════════════════════════════════════════════════════════════════════════════

/// Represents the various states of a search operation.
///
/// * [SearchStateInitial] -- no search performed yet.
/// * [SearchStateLoading] -- a search / load-more is in progress.
/// * [SearchStateLoaded] -- results available; [hasMore] indicates pagination.
/// * [SearchStateError] -- an error occurred; [message] describes it.
sealed class SearchState {
  const SearchState();
}

class SearchStateInitial extends SearchState {
  const SearchStateInitial();
}

class SearchStateLoading extends SearchState {
  const SearchStateLoading({this.existingProfiles = const []});

  /// When loading more pages, retain existing results for UI continuity.
  final List<UserProfile> existingProfiles;
}

class SearchStateLoaded extends SearchState {
  const SearchStateLoaded({
    required this.profiles,
    required this.hasMore,
    this.totalFetched = 0,
  });

  /// The accumulated list of profile results.
  final List<UserProfile> profiles;

  /// Whether additional pages are available for infinite scroll.
  final bool hasMore;

  /// Total number of profiles fetched across all pages.
  final int totalFetched;
}

class SearchStateError extends SearchState {
  const SearchStateError(this.message);

  /// Human-readable error description.
  final String message;
}

// ══════════════════════════════════════════════════════════════════════════════
// Search Controller (StateNotifier)
// ══════════════════════════════════════════════════════════════════════════════

/// Controls the search lifecycle: performing searches, loading additional
/// pages, and saving / deleting saved searches.
///
/// Exposes [SearchState] so the UI can react to loading, loaded, and error
/// states.
class SearchController extends StateNotifier<SearchState> {
  SearchController(this._repository) : super(const SearchStateInitial());

  final SearchRepository _repository;

  /// The filters currently being used.
  SearchFilters _currentFilters = const SearchFilters();

  /// Cursor for Firestore pagination.
  DocumentSnapshot? _lastDocument;

  /// Accumulated profiles across all pages.
  List<UserProfile> _allProfiles = [];

  /// The filters that are actively applied.
  SearchFilters get currentFilters => _currentFilters;

  // ────────────────────────────────────────────────────────────────────────
  // Perform Search
  // ────────────────────────────────────────────────────────────────────────

  /// Executes a new search with [filters], resetting any pagination state.
  Future<void> performSearch(SearchFilters filters) async {
    _currentFilters = filters;
    _lastDocument = null;
    _allProfiles = [];

    state = const SearchStateLoading();

    try {
      final result = await _repository.searchProfiles(
        filters: filters,
      );

      // Apply client-side post-filtering for fields Firestore cannot handle.
      final filtered = _repository.postFilter(result.profiles, filters);
      _allProfiles = filtered;
      _lastDocument = result.lastDocument;

      state = SearchStateLoaded(
        profiles: _allProfiles,
        hasMore: result.profiles.length >= SearchRepository.pageSize,
        totalFetched: _allProfiles.length,
      );
    } catch (e) {
      state = SearchStateError(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  // ────────────────────────────────────────────────────────────────────────
  // Load More (Pagination)
  // ────────────────────────────────────────────────────────────────────────

  /// Fetches the next page of results using cursor-based pagination.
  ///
  /// No-ops if the state is not [SearchStateLoaded] or [hasMore] is false.
  Future<void> loadMore() async {
    final currentState = state;
    if (currentState is! SearchStateLoaded || !currentState.hasMore) return;
    if (_lastDocument == null) return;

    state = SearchStateLoading(existingProfiles: _allProfiles);

    try {
      final result = await _repository.searchProfiles(
        filters: _currentFilters,
        startAfterDocument: _lastDocument,
      );

      final filtered = _repository.postFilter(result.profiles, _currentFilters);
      _allProfiles = [..._allProfiles, ...filtered];
      _lastDocument = result.lastDocument;

      state = SearchStateLoaded(
        profiles: _allProfiles,
        hasMore: result.profiles.length >= SearchRepository.pageSize,
        totalFetched: _allProfiles.length,
      );
    } catch (e) {
      state = SearchStateError(
        e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  // ────────────────────────────────────────────────────────────────────────
  // Save Search
  // ────────────────────────────────────────────────────────────────────────

  /// Persists the given [filters] as a saved search in Firestore.
  ///
  /// Returns the document ID of the saved search.
  Future<String> saveSearch(SearchFilters filters, {String? name}) async {
    final resultCount =
        state is SearchStateLoaded
            ? (state as SearchStateLoaded).profiles.length
            : null;

    return _repository.saveSearch(
      filters: filters,
      name: name,
      resultCount: resultCount,
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Delete Saved Search
  // ────────────────────────────────────────────────────────────────────────

  /// Removes a saved search from Firestore by [id].
  Future<void> deleteSavedSearch(String id) async {
    await _repository.deleteSavedSearch(id);
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Providers
// ══════════════════════════════════════════════════════════════════════════════

/// Provides the [SearchRepository] singleton.
final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository();
});

/// Provides the [SearchController] state notifier for search results.
final searchResultsProvider =
    StateNotifierProvider<SearchController, SearchState>((ref) {
  final repository = ref.watch(searchRepositoryProvider);
  return SearchController(repository);
});

/// Holds the current [SearchFilters] selected by the user.
///
/// Widgets read this to display the active filter state and write to it
/// when the user adjusts filters via the UI.
final searchFiltersProvider = StateProvider<SearchFilters>((ref) {
  return const SearchFilters();
});

/// Loads saved searches from Firestore for the authenticated user.
///
/// Watching this provider triggers a re-fetch. Invalidating it forces a
/// refresh (e.g. after saving or deleting a search).
final savedSearchesProvider = FutureProvider<List<SavedSearch>>((ref) async {
  final repository = ref.watch(searchRepositoryProvider);
  return repository.loadSavedSearches();
});

/// Tracks the current view mode for search results (grid vs. list).
final searchViewModeProvider = StateProvider<SearchViewMode>((ref) {
  return SearchViewMode.grid;
});

/// View mode toggle for the search results screen.
enum SearchViewMode {
  grid,
  list,
}
