import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/app/theme/app_text_styles.dart';
import 'package:vivahbandhan/features/interests/presentation/providers/interest_provider.dart';
import 'package:vivahbandhan/features/interests/presentation/screens/accepted_interests_screen.dart';
import 'package:vivahbandhan/features/interests/presentation/screens/declined_interests_screen.dart';
import 'package:vivahbandhan/features/interests/presentation/screens/interests_received_screen.dart';
import 'package:vivahbandhan/features/interests/presentation/screens/interests_sent_screen.dart';

/// The main interests tab screen displayed when the "Interests" bottom
/// navigation item is tapped.
///
/// Provides four top-level tabs:
/// - **Received** -- interests sent to the current user (with unread badge).
/// - **Sent** -- interests sent by the current user.
/// - **Accepted** -- mutual matches (both sides accepted).
/// - **Declined** -- declined interests from both sides.
///
/// Each tab lazily loads its corresponding child screen.
class InterestsTabScreen extends ConsumerStatefulWidget {
  const InterestsTabScreen({super.key});

  @override
  ConsumerState<InterestsTabScreen> createState() =>
      _InterestsTabScreenState();
}

class _InterestsTabScreenState extends ConsumerState<InterestsTabScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final counts = ref.watch(interestCountProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(
          'Interests',
          style: AppTextStyles.heading3.copyWith(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            color: AppColors.primary,
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
              indicatorColor: AppColors.accent,
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.label,
              dividerColor: Colors.transparent,
              tabs: [
                // ── Received tab (with badge) ──
                Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Received'),
                      if (counts.unread > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            counts.unread > 99
                                ? '99+'
                                : counts.unread.toString(),
                            style: const TextStyle(
                              color: AppColors.primaryDark,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // ── Sent tab ──
                const Tab(text: 'Sent'),

                // ── Accepted tab ──
                const Tab(text: 'Accepted'),

                // ── Declined tab ──
                const Tab(text: 'Declined'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          InterestsReceivedScreen(),
          InterestsSentScreen(),
          AcceptedInterestsScreen(),
          DeclinedInterestsScreen(),
        ],
      ),
    );
  }
}
