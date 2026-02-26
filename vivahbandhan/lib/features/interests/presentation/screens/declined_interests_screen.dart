import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/app/theme/app_text_styles.dart';
import 'package:vivahbandhan/core/widgets/empty_state_widget.dart';
import 'package:vivahbandhan/core/widgets/loading_shimmer.dart';
import 'package:vivahbandhan/features/interests/presentation/providers/interest_provider.dart';
import 'package:vivahbandhan/features/interests/presentation/widgets/interest_card.dart';

/// Displays all declined interests for the current user.
///
/// Shows both declined interests sent by the user and declined interests
/// received by the user. Features:
/// - Minimal info to maintain privacy.
/// - "Clear All" button to remove all declined interests.
/// - Informational text about auto-deletion after 30 days.
/// - Pull-to-refresh support.
class DeclinedInterestsScreen extends ConsumerWidget {
  const DeclinedInterestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final declinedAsync = ref.watch(declinedInterestsProvider);

    return declinedAsync.when(
      loading: () => LoadingShimmer.listItem(count: 3),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: AppColors.error),
              const SizedBox(height: 12),
              Text('Something went wrong', style: AppTextStyles.heading4),
              const SizedBox(height: 4),
              Text(
                error.toString(),
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      data: (interests) {
        if (interests.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.block_outlined,
            title: 'No declined interests',
            subtitle:
                'Declined interests from both sides will appear here.',
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(declinedInterestsProvider);
          },
          child: Column(
            children: [
              // ── Info banner + Clear All button ──
              _buildInfoBanner(context, ref, interests.length),

              // ── List ──
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  itemCount: interests.length,
                  itemBuilder: (context, index) {
                    final interest = interests[index];
                    return InterestCard(
                      interest: interest,
                      context: InterestCardContext.declined,
                      onViewProfile: () =>
                          context.push('/profile/${interest.toProfileId}'),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoBanner(BuildContext context, WidgetRef ref, int count) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.info.withAlpha(12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.info.withAlpha(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Info text ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline,
                  size: 18, color: AppColors.info),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Declined interests are automatically hidden after 30 days to '
                  'maintain privacy.',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.info,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ── Clear All button ──
          Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              height: 32,
              child: OutlinedButton.icon(
                onPressed: () => _handleClearAll(context, ref, count),
                icon:
                    const Icon(Icons.delete_sweep_outlined, size: 16),
                label: const Text('Clear All'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side:
                      BorderSide(color: AppColors.error.withAlpha(100)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleClearAll(
    BuildContext context,
    WidgetRef ref,
    int count,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear Declined Interests'),
        content: Text(
          'This will permanently remove all $count declined '
          'interest${count == 1 ? '' : 's'}. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await ref
        .read(interestControllerProvider.notifier)
        .clearDeclinedInterests();

    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Declined interests cleared.'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
