import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/app/theme/app_text_styles.dart';
import 'package:vivahbandhan/core/widgets/empty_state_widget.dart';
import 'package:vivahbandhan/core/widgets/loading_shimmer.dart';
import 'package:vivahbandhan/features/interests/domain/entities/interest.dart';
import 'package:vivahbandhan/features/interests/presentation/providers/interest_provider.dart';
import 'package:vivahbandhan/features/interests/presentation/widgets/interest_card.dart';

/// Displays all interests sent by the current user.
///
/// Features:
/// - Each card shows: profile photo, name, status indicator, sent date.
/// - Status indicators: Pending (yellow), Viewed (blue), Accepted (green),
///   Declined (red).
/// - "Withdraw" option for pending interests.
/// - "Send Reminder" for interests pending > 7 days (premium only).
/// - Pull-to-refresh support.
/// - Empty state with a prompt to browse profiles.
class InterestsSentScreen extends ConsumerWidget {
  const InterestsSentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sentAsync = ref.watch(sentInterestsProvider);

    return sentAsync.when(
      loading: () => LoadingShimmer.listItem(count: 5),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: AppColors.error),
              const SizedBox(height: 12),
              Text(
                'Something went wrong',
                style: AppTextStyles.heading4,
              ),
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
          return EmptyStateWidget(
            icon: Icons.send_outlined,
            title: 'No interests sent yet',
            subtitle:
                'Start connecting! Send interests to profiles you like.',
            actionLabel: 'Browse Profiles',
            onActionTap: () => context.go('/search'),
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(sentInterestsProvider);
          },
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: interests.length,
            itemBuilder: (context, index) {
              final interest = interests[index];
              return InterestCard(
                interest: interest,
                context: InterestCardContext.sent,
                isPremiumUser: false, // TODO: Get from profile provider.
                onWithdraw: interest.isPending
                    ? () => _handleWithdraw(context, ref, interest)
                    : null,
                onSendReminder: () =>
                    _handleSendReminder(context, ref, interest.id),
                onViewProfile: () =>
                    context.push('/profile/${interest.toProfileId}'),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _handleWithdraw(
    BuildContext context,
    WidgetRef ref,
    Interest interest,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Withdraw Interest'),
        content: Text(
          'Are you sure you want to withdraw your interest to ${interest.toProfileName}? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await ref
        .read(interestControllerProvider.notifier)
        .withdrawInterest(interest.id);

    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Interest withdrawn.'),
          backgroundColor: AppColors.textSecondaryLight,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleSendReminder(
    BuildContext context,
    WidgetRef ref,
    String interestId,
  ) async {
    final success = await ref
        .read(interestControllerProvider.notifier)
        .sendReminder(interestId);

    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reminder sent!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
