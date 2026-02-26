import 'package:firebase_auth/firebase_auth.dart';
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

/// Displays all accepted (mutual) interests for the current user.
///
/// Shows profiles that accepted the user's interest OR profiles whose
/// interest the user accepted. Each card displays:
/// - Profile photo, name, matched date.
/// - Quick actions: Chat, View Profile, View Contact (premium).
/// - A "Start a conversation" prompt for new mutual matches.
class AcceptedInterestsScreen extends ConsumerWidget {
  const AcceptedInterestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final acceptedAsync = ref.watch(acceptedInterestsProvider);

    return acceptedAsync.when(
      loading: () => LoadingShimmer.listItem(count: 4),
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
            icon: Icons.handshake_outlined,
            title: 'No mutual matches yet',
            subtitle:
                'When you and another profile mutually accept interests, '
                'they will appear here.',
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(acceptedInterestsProvider);
          },
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: interests.length + 1, // +1 for the header prompt
            itemBuilder: (context, index) {
              // ── Header: conversation prompt ──
              if (index == 0) {
                return _buildConversationPrompt(context);
              }

              final interest = interests[index - 1];
              final currentUid = FirebaseAuth.instance.currentUser?.uid;
              final otherProfileId = interest.fromProfileId == currentUid
                  ? interest.toProfileId
                  : interest.fromProfileId;

              return InterestCard(
                interest: interest,
                context: InterestCardContext.accepted,
                isPremiumUser: false, // TODO: Get from profile provider.
                onChat: () => _navigateToChat(context, interest, otherProfileId),
                onViewProfile: () => context.push('/profile/$otherProfileId'),
                onViewContact: () =>
                    _showContactInfo(context, otherProfileId),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildConversationPrompt(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withAlpha(15),
            AppColors.saffron.withAlpha(10),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withAlpha(30)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.chat_bubble_outline,
                color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Start a conversation!',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Say hello to your mutual matches and get to know each other better.',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToChat(
      BuildContext context, Interest interest, String otherProfileId) {
    // Navigate to a chat room using a deterministic room ID
    // (sorted concatenation of both profile IDs).
    final ids = [interest.fromProfileId, interest.toProfileId]..sort();
    final roomId = ids.join('_');
    context.push('/chat/$roomId');
  }

  void _showContactInfo(BuildContext context, String profileId) {
    // Placeholder -- in production this would fetch and display contact details
    // only for premium users.
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.workspace_premium_rounded,
                color: AppColors.gold, size: 24),
            const SizedBox(width: 8),
            const Text('Premium Feature'),
          ],
        ),
        content: const Text(
          'View contact details of your accepted matches with a Premium subscription.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.push('/premium');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Upgrade'),
          ),
        ],
      ),
    );
  }
}
