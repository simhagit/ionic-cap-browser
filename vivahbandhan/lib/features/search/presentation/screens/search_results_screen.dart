import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/core/widgets/loading_shimmer.dart';
import 'package:vivahbandhan/core/widgets/profile_card.dart';
import 'package:vivahbandhan/core/widgets/verification_badge.dart';
import 'package:vivahbandhan/features/profile/domain/entities/user_profile.dart';
import 'package:vivahbandhan/features/search/domain/entities/search_filters.dart';
import 'package:vivahbandhan/features/search/presentation/providers/search_provider.dart';

/// Displays the search results with infinite scroll pagination, toggle between
/// grid (2 columns) and list view, sort dropdown, and quick actions on each
/// profile card.
class SearchResultsScreen extends ConsumerStatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  ConsumerState<SearchResultsScreen> createState() =>
      _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  /// Triggers load-more when the user scrolls near the bottom.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;

    // Load more when within 200px of the bottom.
    if (currentScroll >= maxScroll - 200) {
      ref.read(searchResultsProvider.notifier).loadMore();
    }
  }

  void _onSortChanged(SearchSortBy? sortBy) {
    if (sortBy == null) return;
    final filters = ref.read(searchFiltersProvider);
    final updated = filters.copyWith(sortBy: sortBy);
    ref.read(searchFiltersProvider.notifier).state = updated;
    ref.read(searchResultsProvider.notifier).performSearch(updated);
  }

  void _saveCurrentSearch() async {
    final filters = ref.read(searchFiltersProvider);
    if (filters.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No filters to save.')),
      );
      return;
    }

    try {
      await ref.read(searchResultsProvider.notifier).saveSearch(filters);
      // Invalidate saved searches so the list refreshes.
      ref.invalidate(savedSearchesProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Search saved successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save search: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchResultsProvider);
    final filters = ref.watch(searchFiltersProvider);
    final viewMode = ref.watch(searchViewModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: _buildTitle(searchState),
        actions: [
          // Save search button
          IconButton(
            icon: const Icon(Icons.bookmark_add_outlined),
            tooltip: 'Save this search',
            onPressed: _saveCurrentSearch,
          ),
          // View mode toggle
          IconButton(
            icon: Icon(
              viewMode == SearchViewMode.grid
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
            ),
            tooltip: viewMode == SearchViewMode.grid
                ? 'Switch to list view'
                : 'Switch to grid view',
            onPressed: () {
              ref.read(searchViewModeProvider.notifier).state =
                  viewMode == SearchViewMode.grid
                      ? SearchViewMode.list
                      : SearchViewMode.grid;
            },
          ),
          // Sort dropdown
          PopupMenuButton<SearchSortBy>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort results',
            initialValue: filters.sortBy,
            onSelected: _onSortChanged,
            itemBuilder: (context) => SearchSortBy.values.map((sort) {
              return PopupMenuItem(
                value: sort,
                child: Row(
                  children: [
                    if (sort == filters.sortBy)
                      const Icon(Icons.check, size: 18, color: AppColors.primary)
                    else
                      const SizedBox(width: 18),
                    const SizedBox(width: 8),
                    Text(sort.displayName),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
      body: _buildBody(searchState, viewMode),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // App Bar Title
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildTitle(SearchState searchState) {
    if (searchState is SearchStateLoaded) {
      return Text(
        '${searchState.profiles.length} Results',
        style: const TextStyle(fontSize: 18),
      );
    }
    return const Text('Search Results');
  }

  // ────────────────────────────────────────────────────────────────────────
  // Body
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildBody(SearchState searchState, SearchViewMode viewMode) {
    return switch (searchState) {
      SearchStateInitial() => _buildEmptyState(
          icon: Icons.search,
          title: 'Start searching',
          subtitle: 'Use filters to find your perfect match.',
        ),
      SearchStateLoading(existingProfiles: final existing) =>
        existing.isNotEmpty
            ? _buildResultsWithLoadingIndicator(existing, viewMode)
            : _buildShimmerLoading(viewMode),
      SearchStateLoaded(
        profiles: final profiles,
        hasMore: final hasMore,
      ) =>
        profiles.isEmpty
            ? _buildEmptyState(
                icon: Icons.search_off,
                title: 'No results found',
                subtitle: 'Try adjusting your filters to see more profiles.',
              )
            : _buildResultsList(profiles, viewMode, hasMore),
      SearchStateError(message: final message) => _buildErrorState(message),
    };
  }

  // ────────────────────────────────────────────────────────────────────────
  // Shimmer Loading
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildShimmerLoading(SearchViewMode viewMode) {
    if (viewMode == SearchViewMode.grid) {
      return LoadingShimmer.grid(crossAxisCount: 2, itemCount: 6);
    }
    return LoadingShimmer.listItem(count: 6);
  }

  // ────────────────────────────────────────────────────────────────────────
  // Results with bottom loading indicator (load more)
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildResultsWithLoadingIndicator(
    List<UserProfile> profiles,
    SearchViewMode viewMode,
  ) {
    return Column(
      children: [
        Expanded(child: _buildResultsList(profiles, viewMode, true)),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 2,
            ),
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Results List / Grid
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildResultsList(
    List<UserProfile> profiles,
    SearchViewMode viewMode,
    bool hasMore,
  ) {
    if (viewMode == SearchViewMode.grid) {
      return _buildGridView(profiles, hasMore);
    }
    return _buildListView(profiles, hasMore);
  }

  Widget _buildGridView(List<UserProfile> profiles, bool hasMore) {
    // +1 for the loading indicator at the bottom when hasMore is true.
    final itemCount = profiles.length + (hasMore ? 1 : 0);

    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.65,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index >= profiles.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2,
              ),
            ),
          );
        }
        return _buildProfileGridCard(profiles[index]);
      },
    );
  }

  Widget _buildListView(List<UserProfile> profiles, bool hasMore) {
    final itemCount = profiles.length + (hasMore ? 1 : 0);

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index >= profiles.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2,
              ),
            ),
          );
        }
        return _buildProfileListCard(profiles[index]);
      },
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Profile Card Builders
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildProfileGridCard(UserProfile profile) {
    return ProfileCard(
      name: profile.fullName,
      photoUrl: profile.profilePhotoUrl,
      age: profile.age,
      heightCm: profile.heightInCm.round(),
      occupation: profile.occupation,
      location: '${profile.city}, ${profile.state}',
      verificationState: profile.idVerified
          ? VerificationState.verified
          : VerificationState.unverified,
      verificationType:
          profile.idVerified ? VerificationType.id : null,
      premiumTier: profile.premiumTier ?? PremiumTier.free,
      isManagedByFamily: profile.profileManagedByFamily,
      layout: ProfileCardLayout.grid,
      profileId: profile.profileId,
      onTap: () => context.push('/profile/${profile.profileId}'),
      onShortlistTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${profile.fullName} shortlisted!'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      onSendInterestTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Interest sent to ${profile.fullName}!'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
    );
  }

  Widget _buildProfileListCard(UserProfile profile) {
    return ProfileCard(
      name: profile.fullName,
      photoUrl: profile.profilePhotoUrl,
      age: profile.age,
      heightCm: profile.heightInCm.round(),
      occupation: profile.occupation,
      location: '${profile.city}, ${profile.state}',
      verificationState: profile.idVerified
          ? VerificationState.verified
          : VerificationState.unverified,
      verificationType:
          profile.idVerified ? VerificationType.id : null,
      premiumTier: profile.premiumTier ?? PremiumTier.free,
      isManagedByFamily: profile.profileManagedByFamily,
      layout: ProfileCardLayout.list,
      profileId: profile.profileId,
      onTap: () => context.push('/profile/${profile.profileId}'),
      onShortlistTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${profile.fullName} shortlisted!'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      onSendInterestTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Interest sent to ${profile.fullName}!'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Empty State
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 80,
              color: AppColors.textSecondaryLight.withAlpha(100),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.tune),
              label: const Text('Adjust Filters'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Error State
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            const Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                final filters = ref.read(searchFiltersProvider);
                ref
                    .read(searchResultsProvider.notifier)
                    .performSearch(filters);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
