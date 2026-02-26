import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/app/theme/app_text_styles.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/core/widgets/empty_state_widget.dart';
import 'package:vivahbandhan/core/widgets/loading_shimmer.dart';
import 'package:vivahbandhan/features/interests/domain/entities/interest.dart';
import 'package:vivahbandhan/features/interests/presentation/providers/interest_provider.dart';
import 'package:vivahbandhan/features/interests/presentation/widgets/interest_card.dart';

/// Filter used within the received interests sub-tabs.
enum _ReceivedFilter { all, pending, viewed }

/// Displays all interests received by the current user.
///
/// Features:
/// - Top tab bar with filters: All, Pending, Viewed.
/// - Badge count for unread/new interests on the Pending tab.
/// - Pull-to-refresh support.
/// - Empty state when no interests exist.
class InterestsReceivedScreen extends ConsumerStatefulWidget {
  const InterestsReceivedScreen({super.key});

  @override
  ConsumerState<InterestsReceivedScreen> createState() =>
      _InterestsReceivedScreenState();
}

class _InterestsReceivedScreenState
    extends ConsumerState<InterestsReceivedScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Interest> _applyFilter(List<Interest> interests, _ReceivedFilter filter) {
    switch (filter) {
      case _ReceivedFilter.all:
        return interests;
      case _ReceivedFilter.pending:
        return interests
            .where((i) => i.status == InterestStatus.pending)
            .toList();
      case _ReceivedFilter.viewed:
        return interests
            .where((i) => i.isViewed && i.status == InterestStatus.pending)
            .toList();
    }
  }

  Future<void> _handleAccept(String interestId) async {
    final success = await ref
        .read(interestControllerProvider.notifier)
        .acceptInterest(interestId);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Interest accepted! You can now chat.'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleDecline(String interestId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Decline Interest'),
        content: const Text(
          'Are you sure you want to decline this interest? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Decline'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final success = await ref
        .read(interestControllerProvider.notifier)
        .declineInterest(interestId);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Interest declined.'),
          backgroundColor: AppColors.textSecondaryLight,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleViewProfile(String profileId) {
    context.push('/profile/$profileId');
  }

  @override
  Widget build(BuildContext context) {
    final receivedAsync = ref.watch(receivedInterestsProvider);
    final counts = ref.watch(interestCountProvider);

    return Column(
      children: [
        // ── Sub-tab bar ──
        Container(
          color: AppColors.surfaceLight,
          child: TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondaryLight,
            labelStyle: AppTextStyles.labelLarge.copyWith(fontSize: 13),
            unselectedLabelStyle:
                AppTextStyles.labelMedium.copyWith(fontSize: 13),
            indicatorColor: AppColors.primary,
            indicatorWeight: 2.5,
            dividerColor: AppColors.dividerLight,
            tabs: [
              const Tab(text: 'All'),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Pending'),
                    if (counts.unread > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          counts.unread > 99
                              ? '99+'
                              : counts.unread.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Tab(text: 'Viewed'),
            ],
          ),
        ),

        // ── Content ──
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildFilteredList(receivedAsync, _ReceivedFilter.all),
              _buildFilteredList(receivedAsync, _ReceivedFilter.pending),
              _buildFilteredList(receivedAsync, _ReceivedFilter.viewed),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilteredList(
    AsyncValue<List<Interest>> asyncInterests,
    _ReceivedFilter filter,
  ) {
    return asyncInterests.when(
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
        final filtered = _applyFilter(interests, filter);

        if (filtered.isEmpty) {
          return _buildEmptyState(filter);
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(receivedInterestsProvider);
          },
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final interest = filtered[index];

              // Mark as viewed when displayed.
              if (!interest.isViewed && interest.isPending) {
                Future.microtask(() {
                  ref
                      .read(interestControllerProvider.notifier)
                      .markAsViewed(interest.id);
                });
              }

              return InterestCard(
                interest: interest,
                context: InterestCardContext.received,
                onAccept: () => _handleAccept(interest.id),
                onDecline: () => _handleDecline(interest.id),
                onViewProfile: () =>
                    _handleViewProfile(interest.fromProfileId),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(_ReceivedFilter filter) {
    String title;
    String? subtitle;
    IconData icon;

    switch (filter) {
      case _ReceivedFilter.all:
        title = 'No interests received yet';
        subtitle =
            'When someone expresses interest in your profile, it will appear here.';
        icon = Icons.mail_outline;
      case _ReceivedFilter.pending:
        title = 'No pending interests';
        subtitle = 'All caught up! No new interests awaiting your response.';
        icon = Icons.done_all;
      case _ReceivedFilter.viewed:
        title = 'No viewed interests';
        subtitle =
            'Interests you have viewed but not yet responded to will appear here.';
        icon = Icons.visibility_outlined;
    }

    return EmptyStateWidget(
      icon: icon,
      title: title,
      subtitle: subtitle,
    );
  }
}
