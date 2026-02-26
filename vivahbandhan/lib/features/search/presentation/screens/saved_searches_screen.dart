import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/features/search/data/repositories/search_repository.dart';
import 'package:vivahbandhan/features/search/presentation/providers/search_provider.dart';

/// Displays a list of the user's saved search criteria, allowing them to
/// re-run a search or delete a saved entry.
///
/// Each item shows:
/// * Filter summary text
/// * Result count from the last time the search was executed
/// * Last-used date
///
/// Supports swipe-to-delete and tap to re-run the search.
class SavedSearchesScreen extends ConsumerWidget {
  const SavedSearchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedSearches = ref.watch(savedSearchesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Searches'),
      ),
      body: savedSearches.when(
        data: (searches) => searches.isEmpty
            ? _buildEmptyState(context)
            : _buildSearchList(context, ref, searches),
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 2,
          ),
        ),
        error: (error, _) => _buildErrorState(context, ref, error),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Empty State
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_border,
              size: 80,
              color: AppColors.textSecondaryLight.withAlpha(100),
            ),
            const SizedBox(height: 16),
            const Text(
              'No saved searches',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Save your search filters to quickly run them again later.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.search),
              label: const Text('Start Searching'),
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

  // ────────────────────────────────────────────────────────────────────────
  // Search List
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildSearchList(
    BuildContext context,
    WidgetRef ref,
    List<SavedSearch> searches,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: searches.length,
      itemBuilder: (context, index) {
        final savedSearch = searches[index];
        return _SavedSearchTile(
          savedSearch: savedSearch,
          onTap: () => _rerunSearch(context, ref, savedSearch),
          onDelete: () => _deleteSavedSearch(context, ref, savedSearch),
        );
      },
    );
  }

  // ────────────────────────────────────────────────────────────────────────
  // Error State
  // ────────────────────────────────────────────────────────────────────────

  Widget _buildErrorState(
    BuildContext context,
    WidgetRef ref,
    Object error,
  ) {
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
              'Failed to load saved searches',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => ref.invalidate(savedSearchesProvider),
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

  // ────────────────────────────────────────────────────────────────────────
  // Actions
  // ────────────────────────────────────────────────────────────────────────

  void _rerunSearch(
    BuildContext context,
    WidgetRef ref,
    SavedSearch savedSearch,
  ) {
    ref.read(searchFiltersProvider.notifier).state = savedSearch.filters;
    ref
        .read(searchResultsProvider.notifier)
        .performSearch(savedSearch.filters);

    // Update the last-used timestamp in Firestore.
    ref.read(searchRepositoryProvider).updateSavedSearchUsage(
          savedSearchId: savedSearch.id,
        );

    context.push('/search/results');
  }

  void _deleteSavedSearch(
    BuildContext context,
    WidgetRef ref,
    SavedSearch savedSearch,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Saved Search?'),
        content: Text(
          'Are you sure you want to delete "${savedSearch.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref
            .read(searchResultsProvider.notifier)
            .deleteSavedSearch(savedSearch.id);
        // Refresh the list.
        ref.invalidate(savedSearchesProvider);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Saved search deleted.'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Saved Search Tile
// ══════════════════════════════════════════════════════════════════════════════

class _SavedSearchTile extends StatelessWidget {
  const _SavedSearchTile({
    required this.savedSearch,
    required this.onTap,
    required this.onDelete,
  });

  final SavedSearch savedSearch;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy, h:mm a');
    final lastUsed = savedSearch.lastUsedAt ?? savedSearch.createdAt;

    return Dismissible(
      key: ValueKey(savedSearch.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.error,
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      confirmDismiss: (direction) async {
        onDelete();
        // We handle deletion in onDelete which shows a dialog,
        // so return false to prevent automatic dismissal.
        return false;
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 1,
        child: InkWell(
          onTap: onTap,
          onLongPress: onDelete,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.saved_search,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),

                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        savedSearch.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        savedSearch.filters.filterSummary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondaryLight,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          // Result count
                          if (savedSearch.resultCount != null) ...[
                            Icon(
                              Icons.people_outline,
                              size: 14,
                              color:
                                  AppColors.textSecondaryLight.withAlpha(180),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${savedSearch.resultCount} results',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondaryLight
                                    .withAlpha(180),
                              ),
                            ),
                            const SizedBox(width: 16),
                          ],
                          // Last used
                          Icon(
                            Icons.access_time,
                            size: 14,
                            color:
                                AppColors.textSecondaryLight.withAlpha(180),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            dateFormat.format(lastUsed),
                            style: TextStyle(
                              fontSize: 11,
                              color:
                                  AppColors.textSecondaryLight.withAlpha(180),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Arrow
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textSecondaryLight,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
