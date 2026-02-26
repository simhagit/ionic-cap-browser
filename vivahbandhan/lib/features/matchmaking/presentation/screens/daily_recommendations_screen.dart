import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/core/widgets/empty_state_widget.dart';
import 'package:vivahbandhan/core/widgets/loading_shimmer.dart';
import 'package:vivahbandhan/core/widgets/profile_card.dart';
import 'package:vivahbandhan/core/widgets/section_header.dart';
import 'package:vivahbandhan/features/matchmaking/presentation/providers/matchmaking_provider.dart';
import 'package:vivahbandhan/features/profile/domain/entities/user_profile.dart';

/// Filter criteria for daily recommendations.
enum _SortBy { matchScore, religion, location }

/// Full-screen daily recommendations with grid/swipe view, filters, and
/// "Why this match?" expandable sections.
class DailyRecommendationsScreen extends ConsumerStatefulWidget {
  const DailyRecommendationsScreen({super.key});

  @override
  ConsumerState<DailyRecommendationsScreen> createState() =>
      _DailyRecommendationsScreenState();
}

class _DailyRecommendationsScreenState
    extends ConsumerState<DailyRecommendationsScreen> {
  bool _isSwipeView = false;
  _SortBy _sortBy = _SortBy.matchScore;
  int _currentSwipeIndex = 0;

  List<Map<String, dynamic>> _applySort(List<Map<String, dynamic>> recs) {
    final sorted = List<Map<String, dynamic>>.from(recs);
    switch (_sortBy) {
      case _SortBy.matchScore:
        sorted.sort((a, b) => ((b['matchScore'] as num?) ?? 0)
            .compareTo((a['matchScore'] as num?) ?? 0));
        break;
      case _SortBy.religion:
        sorted.sort((a, b) {
          final profileA = a['profile'] as UserProfile;
          final profileB = b['profile'] as UserProfile;
          return profileA.religion.displayName
              .compareTo(profileB.religion.displayName);
        });
        break;
      case _SortBy.location:
        sorted.sort((a, b) {
          final profileA = a['profile'] as UserProfile;
          final profileB = b['profile'] as UserProfile;
          return profileA.city.compareTo(profileB.city);
        });
        break;
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final recsAsync = ref.watch(dailyRecommendationsProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          "Today's Recommendations",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Toggle grid/swipe view
          IconButton(
            icon: Icon(
              _isSwipeView ? Icons.grid_view_rounded : Icons.swipe_rounded,
              color: Colors.white,
            ),
            tooltip: _isSwipeView ? 'Grid View' : 'Swipe View',
            onPressed: () => setState(() => _isSwipeView = !_isSwipeView),
          ),
          // Sort dropdown
          PopupMenuButton<_SortBy>(
            icon: const Icon(Icons.filter_list_rounded, color: Colors.white),
            tooltip: 'Sort By',
            onSelected: (value) => setState(() => _sortBy = value),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _SortBy.matchScore,
                child: Row(
                  children: [
                    Icon(Icons.star_rounded,
                        size: 18,
                        color: _sortBy == _SortBy.matchScore
                            ? AppColors.primary
                            : AppColors.textSecondaryLight),
                    const SizedBox(width: 8),
                    const Text('Match Score'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: _SortBy.religion,
                child: Row(
                  children: [
                    Icon(Icons.temple_hindu_rounded,
                        size: 18,
                        color: _sortBy == _SortBy.religion
                            ? AppColors.primary
                            : AppColors.textSecondaryLight),
                    const SizedBox(width: 8),
                    const Text('Religion'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: _SortBy.location,
                child: Row(
                  children: [
                    Icon(Icons.location_on_outlined,
                        size: 18,
                        color: _sortBy == _SortBy.location
                            ? AppColors.primary
                            : AppColors.textSecondaryLight),
                    const SizedBox(width: 8),
                    const Text('Location'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: recsAsync.when(
        loading: () => LoadingShimmer.grid(crossAxisCount: 2, itemCount: 6),
        error: (error, _) => Center(
          child: EmptyStateWidget(
            icon: Icons.error_outline,
            title: 'Something went wrong',
            subtitle: error.toString(),
            actionLabel: 'Retry',
            onActionTap: () => ref.invalidate(dailyRecommendationsProvider),
          ),
        ),
        data: (recs) {
          if (recs.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.recommend_outlined,
              title: 'No recommendations yet',
              subtitle:
                  'Complete your profile and set preferences to get personalised matches.',
            );
          }

          final sorted = _applySort(recs);

          if (_isSwipeView) {
            return _buildSwipeView(sorted);
          }
          return _buildGridView(sorted);
        },
      ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Grid View
  // ──────────────────────────────────────────────────────────────────────────

  Widget _buildGridView(List<Map<String, dynamic>> recs) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.58,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: recs.length,
      itemBuilder: (context, index) {
        final rec = recs[index];
        final profile = rec['profile'] as UserProfile;
        final matchScore = (rec['matchScore'] as num?)?.toDouble() ?? 0.0;
        final matchReasons =
            (rec['matchReasons'] as List<dynamic>?)?.cast<String>() ?? [];

        return _RecommendationCard(
          profile: profile,
          matchScore: matchScore,
          matchReasons: matchReasons,
          onTap: () {
            ref
                .read(matchmakingControllerProvider.notifier)
                .recordProfileView(profile.uid);
            context.push('/profile/${profile.profileId}');
          },
          onShortlistTap: () {
            ref
                .read(matchmakingControllerProvider.notifier)
                .shortlistProfile(profile.uid);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${profile.fullName} shortlisted!'),
                duration: const Duration(seconds: 2),
                backgroundColor: AppColors.success,
              ),
            );
          },
        );
      },
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Swipe View (Tinder-like)
  // ──────────────────────────────────────────────────────────────────────────

  Widget _buildSwipeView(List<Map<String, dynamic>> recs) {
    if (_currentSwipeIndex >= recs.length) {
      return const Center(
        child: EmptyStateWidget(
          icon: Icons.check_circle_outline_rounded,
          title: "You've seen all recommendations!",
          subtitle: 'Come back tomorrow for fresh matches.',
        ),
      );
    }

    final rec = recs[_currentSwipeIndex];
    final profile = rec['profile'] as UserProfile;
    final matchScore = (rec['matchScore'] as num?)?.toDouble() ?? 0.0;
    final matchReasons =
        (rec['matchReasons'] as List<dynamic>?)?.cast<String>() ?? [];

    return Column(
      children: [
        // Progress indicator
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Text(
                '${_currentSwipeIndex + 1} / ${recs.length}',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (_currentSwipeIndex + 1) / recs.length,
                    backgroundColor: AppColors.dividerLight,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary),
                    minHeight: 4,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Swipeable card
        Expanded(
          child: Dismissible(
            key: ValueKey(profile.uid),
            direction: DismissDirection.horizontal,
            onDismissed: (direction) {
              if (direction == DismissDirection.endToStart) {
                // Swiped left -- skip
              } else {
                // Swiped right -- shortlist
                ref
                    .read(matchmakingControllerProvider.notifier)
                    .shortlistProfile(profile.uid);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${profile.fullName} shortlisted!'),
                    duration: const Duration(seconds: 1),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
              setState(() => _currentSwipeIndex++);
            },
            background: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 40),
              color: AppColors.success.withAlpha(40),
              child: const Icon(Icons.favorite, color: AppColors.success, size: 48),
            ),
            secondaryBackground: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 40),
              color: AppColors.error.withAlpha(40),
              child: const Icon(Icons.close, color: AppColors.error, size: 48),
            ),
            child: _SwipeProfileCard(
              profile: profile,
              matchScore: matchScore,
              matchReasons: matchReasons,
              onTap: () {
                ref
                    .read(matchmakingControllerProvider.notifier)
                    .recordProfileView(profile.uid);
                context.push('/profile/${profile.profileId}');
              },
            ),
          ),
        ),

        // Action buttons
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Skip
              _CircleActionButton(
                icon: Icons.close,
                color: AppColors.error,
                label: 'Skip',
                onTap: () => setState(() => _currentSwipeIndex++),
              ),
              // Kundali Match
              _CircleActionButton(
                icon: Icons.auto_awesome,
                color: AppColors.saffron,
                label: 'Kundali',
                onTap: () =>
                    context.push('/matches/kundali/${profile.profileId}'),
              ),
              // Shortlist
              _CircleActionButton(
                icon: Icons.favorite,
                color: AppColors.success,
                label: 'Shortlist',
                onTap: () {
                  ref
                      .read(matchmakingControllerProvider.notifier)
                      .shortlistProfile(profile.uid);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${profile.fullName} shortlisted!'),
                      duration: const Duration(seconds: 1),
                      backgroundColor: AppColors.success,
                    ),
                  );
                  setState(() => _currentSwipeIndex++);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// Recommendation Card (Grid Item)
// ════════════════════════════════════════════════════════════════════════════════

class _RecommendationCard extends StatefulWidget {
  const _RecommendationCard({
    required this.profile,
    required this.matchScore,
    required this.matchReasons,
    this.onTap,
    this.onShortlistTap,
  });

  final UserProfile profile;
  final double matchScore;
  final List<String> matchReasons;
  final VoidCallback? onTap;
  final VoidCallback? onShortlistTap;

  @override
  State<_RecommendationCard> createState() => _RecommendationCardState();
}

class _RecommendationCardState extends State<_RecommendationCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Photo with match score badge
            Expanded(
              flex: 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (widget.profile.profilePhotoUrl != null &&
                      widget.profile.profilePhotoUrl!.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: widget.profile.profilePhotoUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: AppColors.dividerLight,
                        child: const Center(
                          child: Icon(Icons.person,
                              size: 40, color: AppColors.textSecondaryLight),
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: AppColors.dividerLight,
                        child: const Center(
                          child: Icon(Icons.broken_image_outlined,
                              size: 40, color: AppColors.textSecondaryLight),
                        ),
                      ),
                    )
                  else
                    Container(
                      color: AppColors.dividerLight,
                      child: const Center(
                        child: Icon(Icons.person,
                            size: 40, color: AppColors.textSecondaryLight),
                      ),
                    ),
                  // Match score badge
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _scoreColor(widget.matchScore).withAlpha(220),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${widget.matchScore.round()}%',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  // Shortlist button
                  Positioned(
                    top: 8,
                    left: 8,
                    child: GestureDetector(
                      onTap: widget.onShortlistTap,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(200),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite_border,
                          size: 16,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Info section
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.profile.fullName}, ${widget.profile.age}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryLight,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${widget.profile.occupation} | ${widget.profile.city}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondaryLight,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    // "Why this match?" expandable
                    if (widget.matchReasons.isNotEmpty)
                      GestureDetector(
                        onTap: () => setState(() => _isExpanded = !_isExpanded),
                        child: Row(
                          children: [
                            Text(
                              'Why this match?',
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            Icon(
                              _isExpanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              size: 14,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    if (_isExpanded && widget.matchReasons.isNotEmpty)
                      ...widget.matchReasons.take(3).map(
                            (reason) => Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.check_circle,
                                      size: 10, color: AppColors.success),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      reason,
                                      style: const TextStyle(
                                        fontSize: 9,
                                        color: AppColors.textSecondaryLight,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _scoreColor(double score) {
    if (score >= 80) return AppColors.success;
    if (score >= 60) return AppColors.saffron;
    return AppColors.error;
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// Swipe Profile Card (Full-screen card for swipe view)
// ════════════════════════════════════════════════════════════════════════════════

class _SwipeProfileCard extends StatelessWidget {
  const _SwipeProfileCard({
    required this.profile,
    required this.matchScore,
    required this.matchReasons,
    this.onTap,
  });

  final UserProfile profile;
  final double matchScore;
  final List<String> matchReasons;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Card(
          elevation: 6,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo
              Expanded(
                flex: 5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (profile.profilePhotoUrl != null &&
                        profile.profilePhotoUrl!.isNotEmpty)
                      CachedNetworkImage(
                        imageUrl: profile.profilePhotoUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          color: AppColors.dividerLight,
                          child: const Center(
                            child: Icon(Icons.person,
                                size: 64,
                                color: AppColors.textSecondaryLight),
                          ),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          color: AppColors.dividerLight,
                          child: const Center(
                            child: Icon(Icons.person,
                                size: 64,
                                color: AppColors.textSecondaryLight),
                          ),
                        ),
                      )
                    else
                      Container(
                        color: AppColors.dividerLight,
                        child: const Center(
                          child: Icon(Icons.person,
                              size: 64,
                              color: AppColors.textSecondaryLight),
                        ),
                      ),
                    // Match score badge
                    Positioned(
                      top: 16,
                      right: 16,
                      child: CircularPercentIndicator(
                        radius: 28,
                        lineWidth: 4,
                        percent: (matchScore / 100).clamp(0.0, 1.0),
                        center: Text(
                          '${matchScore.round()}%',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        progressColor: AppColors.accent,
                        backgroundColor: Colors.white30,
                        circularStrokeCap: CircularStrokeCap.round,
                      ),
                    ),
                    // Gradient overlay at bottom
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withAlpha(160),
                            ],
                            begin: Alignment.center,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),
                    // Name and details
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${profile.fullName}, ${profile.age}',
                            style: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${profile.occupation} | ${profile.city}, ${profile.state}',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Match reasons
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Why this match?',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView(
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildInfoRow(Icons.temple_hindu_rounded,
                                profile.religion.displayName),
                            _buildInfoRow(
                                Icons.school_outlined, profile.educationDetail),
                            _buildInfoRow(
                                Icons.location_on_outlined, profile.city),
                            if (matchReasons.isNotEmpty)
                              ...matchReasons.take(2).map(
                                    (r) => _buildInfoRow(
                                        Icons.check_circle_outline, r),
                                  ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryLight,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// Circle Action Button
// ════════════════════════════════════════════════════════════════════════════════

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.icon,
    required this.color,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          elevation: 4,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withAlpha(25),
                border: Border.all(color: color.withAlpha(80), width: 2),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondaryLight,
          ),
        ),
      ],
    );
  }
}
