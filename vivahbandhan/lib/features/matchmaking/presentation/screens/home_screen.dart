import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/core/constants/app_constants.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/core/widgets/loading_shimmer.dart';
import 'package:vivahbandhan/core/widgets/profile_card.dart';
import 'package:vivahbandhan/core/widgets/section_header.dart';
import 'package:vivahbandhan/features/matchmaking/presentation/providers/matchmaking_provider.dart';
import 'package:vivahbandhan/features/profile/domain/entities/user_profile.dart';
import 'package:vivahbandhan/features/profile/presentation/providers/profile_provider.dart';

/// The main dashboard / home screen of VivahBandhan.
///
/// Displays the user's welcome banner with profile completeness, daily
/// recommendations carousel, new matches, premium matches, near me,
/// recently viewed, who viewed you, and shortlisted profiles. Supports
/// pull-to-refresh and provides a FAB for quick search access.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    ref.read(matchmakingControllerProvider.notifier).refreshAll();
    ref.invalidate(currentUserProfileProvider);
    // Allow time for providers to re-fetch.
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: _buildAppBar(context),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _onRefresh,
        child: profileAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline,
                      size: 56, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(
                    'Something went wrong',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _onRefresh,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          data: (profile) => _buildBody(context, profile),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => context.push('/search'),
        tooltip: 'Quick Search',
        child: const Icon(Icons.search, color: Colors.white),
      ),
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // AppBar
  // ──────────────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      title: Text(
        AppConstants.appName,
        style: GoogleFonts.playfairDisplay(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
      actions: [
        // Notification bell with badge
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined,
                  color: Colors.white),
              onPressed: () => context.push('/notifications'),
              tooltip: 'Notifications',
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.saffron,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
        // Settings gear
        IconButton(
          icon: const Icon(Icons.settings_outlined, color: Colors.white),
          onPressed: () => context.push('/settings'),
          tooltip: 'Settings',
        ),
      ],
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Body
  // ──────────────────────────────────────────────────────────────────────────

  Widget _buildBody(BuildContext context, UserProfile? profile) {
    return ListView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        // Welcome banner
        _WelcomeBanner(profile: profile),

        // Complete your profile CTA
        if (profile != null) _ProfileCompleteCTA(profile: profile),

        const SizedBox(height: 8),

        // Today's Matches carousel
        _TodaysMatchesSection(),

        const SizedBox(height: 16),

        // New Matches
        _NewMatchesSection(),

        const SizedBox(height: 16),

        // Premium Matches
        _PremiumMatchesSection(
          isPremium: profile?.isPremium ?? false,
        ),

        const SizedBox(height: 16),

        // Near Me
        _NearMeSection(),

        const SizedBox(height: 16),

        // Recently Viewed
        _RecentlyViewedSection(),

        const SizedBox(height: 16),

        // Who Viewed You
        _WhoViewedYouSection(
          isPremium: profile?.isPremium ?? false,
        ),

        const SizedBox(height: 16),

        // Shortlisted
        _ShortlistedSection(),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// Welcome Banner
// ════════════════════════════════════════════════════════════════════════════════

class _WelcomeBanner extends ConsumerWidget {
  const _WelcomeBanner({this.profile});

  final UserProfile? profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completenessAsync = ref.watch(profileCompletenessProvider);
    final completeness = completenessAsync.valueOrNull ?? 0.0;
    final firstName = profile?.fullName.split(' ').first ?? 'User';

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withAlpha(80),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, $firstName!',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppConstants.appTagline,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          // Profile completeness indicator
          CircularPercentIndicator(
            radius: 36,
            lineWidth: 5,
            percent: completeness.clamp(0.0, 1.0),
            center: Text(
              '${(completeness * 100).round()}%',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            progressColor: AppColors.accent,
            backgroundColor: Colors.white24,
            circularStrokeCap: CircularStrokeCap.round,
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// Profile Complete CTA
// ════════════════════════════════════════════════════════════════════════════════

class _ProfileCompleteCTA extends ConsumerWidget {
  const _ProfileCompleteCTA({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completenessAsync = ref.watch(profileCompletenessProvider);
    final completeness = completenessAsync.valueOrNull ?? 0.0;

    if (completeness >= 1.0) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => context.push('/profile/edit'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.saffron.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.edit_note_rounded,
                    color: AppColors.saffron,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Complete your profile',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Complete profiles get 5x more responses',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: AppColors.textSecondaryLight,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// Today's Matches Section (Carousel)
// ════════════════════════════════════════════════════════════════════════════════

class _TodaysMatchesSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recsAsync = ref.watch(dailyRecommendationsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: "Today's Matches",
          onSeeAllTap: () => context.push('/matches'),
        ),
        recsAsync.when(
          loading: () => const SizedBox(
            height: 220,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ),
          error: (_, __) => const SizedBox(
            height: 100,
            child: Center(
              child: Text(
                'Unable to load recommendations',
                style: TextStyle(color: AppColors.textSecondaryLight),
              ),
            ),
          ),
          data: (recs) {
            if (recs.isEmpty) {
              return const SizedBox(
                height: 100,
                child: Center(
                  child: Text(
                    'No recommendations yet. Check back later!',
                    style: TextStyle(color: AppColors.textSecondaryLight),
                  ),
                ),
              );
            }
            return CarouselSlider.builder(
              itemCount: recs.length,
              options: CarouselOptions(
                height: 240,
                enlargeCenterPage: true,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 5),
                viewportFraction: 0.8,
                enlargeStrategy: CenterPageEnlargeStrategy.height,
              ),
              itemBuilder: (context, index, _) {
                final rec = recs[index];
                final profile = rec['profile'] as UserProfile;
                final matchScore =
                    (rec['matchScore'] as num?)?.toDouble() ?? 0.0;

                return _DailyMatchCard(
                  profile: profile,
                  matchScore: matchScore,
                  onTap: () {
                    ref
                        .read(matchmakingControllerProvider.notifier)
                        .recordProfileView(profile.uid);
                    context.push('/profile/${profile.profileId}');
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }
}

/// A card used within the daily matches carousel.
class _DailyMatchCard extends StatelessWidget {
  const _DailyMatchCard({
    required this.profile,
    required this.matchScore,
    this.onTap,
  });

  final UserProfile profile;
  final double matchScore;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background photo
            if (profile.profilePhotoUrl != null &&
                profile.profilePhotoUrl!.isNotEmpty)
              CachedNetworkImage(
                imageUrl: profile.profilePhotoUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: AppColors.dividerLight,
                  child: const Center(
                    child: Icon(Icons.person, size: 48,
                        color: AppColors.textSecondaryLight),
                  ),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: AppColors.dividerLight,
                  child: const Center(
                    child: Icon(Icons.person, size: 48,
                        color: AppColors.textSecondaryLight),
                  ),
                ),
              )
            else
              Container(
                color: AppColors.dividerLight,
                child: const Center(
                  child: Icon(Icons.person, size: 56,
                      color: AppColors.textSecondaryLight),
                ),
              ),

            // Gradient overlay
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withAlpha(180),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.4, 1.0],
                  ),
                ),
              ),
            ),

            // Match score badge
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.success.withAlpha(220),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.favorite, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${matchScore.round()}% Match',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Profile info at bottom
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${profile.fullName}, ${profile.age}',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${profile.occupation} | ${profile.city}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// New Matches Section
// ════════════════════════════════════════════════════════════════════════════════

class _NewMatchesSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesAsync = ref.watch(newMatchesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'New Matches',
          onSeeAllTap: () => context.push('/matches'),
        ),
        matchesAsync.when(
          loading: () => _buildHorizontalShimmer(),
          error: (_, __) => _buildErrorPlaceholder('Unable to load matches'),
          data: (profiles) {
            if (profiles.isEmpty) {
              return _buildEmptyPlaceholder('No new matches yet');
            }
            return _HorizontalProfileList(
              profiles: profiles,
              onProfileTap: (profile) {
                ref
                    .read(matchmakingControllerProvider.notifier)
                    .recordProfileView(profile.uid);
                context.push('/profile/${profile.profileId}');
              },
            );
          },
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// Premium Matches Section
// ════════════════════════════════════════════════════════════════════════════════

class _PremiumMatchesSection extends ConsumerWidget {
  const _PremiumMatchesSection({required this.isPremium});

  final bool isPremium;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesAsync = ref.watch(premiumMatchesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Premium Matches',
          trailing: GestureDetector(
            onTap: () => context.push('/premium'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                isPremium ? 'See All' : 'Upgrade',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryLight,
                ),
              ),
            ),
          ),
        ),
        matchesAsync.when(
          loading: () => _buildHorizontalShimmer(),
          error: (_, __) =>
              _buildErrorPlaceholder('Unable to load premium matches'),
          data: (profiles) {
            if (profiles.isEmpty) {
              return _buildEmptyPlaceholder('Premium matches coming soon');
            }
            return SizedBox(
              height: 200,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: profiles.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final profile = profiles[index];
                  return SizedBox(
                    width: 150,
                    child: Stack(
                      children: [
                        ProfileCard(
                          name: profile.fullName,
                          photoUrl: profile.profilePhotoUrl,
                          age: profile.age,
                          heightCm: profile.heightInCm.round(),
                          occupation: profile.occupation,
                          location: '${profile.city}, ${profile.state}',
                          premiumTier:
                              profile.premiumTier ?? PremiumTier.free,
                          onTap: isPremium
                              ? () {
                                  ref
                                      .read(matchmakingControllerProvider
                                          .notifier)
                                      .recordProfileView(profile.uid);
                                  context.push(
                                      '/profile/${profile.profileId}');
                                }
                              : null,
                        ),
                        // Blur overlay for free users
                        if (!isPremium)
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                                child: Container(
                                  color: Colors.white.withAlpha(30),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.lock_outlined,
                                          color: AppColors.accent,
                                          size: 28,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Upgrade to view',
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// Near Me Section
// ════════════════════════════════════════════════════════════════════════════════

class _NearMeSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Near Me',
          onSeeAllTap: () => context.push('/matches/near-me'),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => context.push('/matches/near-me'),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.info.withAlpha(25),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.info,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Find matches near you',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Discover profiles within 50km of your location',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: AppColors.textSecondaryLight,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// Recently Viewed Section
// ════════════════════════════════════════════════════════════════════════════════

class _RecentlyViewedSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewedAsync = ref.watch(recentlyViewedProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Recently Viewed',
          onSeeAllTap: () => context.push('/matches'),
        ),
        viewedAsync.when(
          loading: () => _buildHorizontalShimmer(),
          error: (_, __) =>
              _buildErrorPlaceholder('Unable to load recently viewed'),
          data: (items) {
            if (items.isEmpty) {
              return _buildEmptyPlaceholder(
                  'Start browsing profiles to see them here');
            }
            final profiles =
                items.map((m) => m['profile'] as UserProfile).toList();
            return _HorizontalProfileList(
              profiles: profiles,
              onProfileTap: (profile) {
                context.push('/profile/${profile.profileId}');
              },
            );
          },
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// Who Viewed You Section
// ════════════════════════════════════════════════════════════════════════════════

class _WhoViewedYouSection extends ConsumerWidget {
  const _WhoViewedYouSection({required this.isPremium});

  final bool isPremium;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visitorsAsync = ref.watch(recentVisitorsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Who Viewed You',
          onSeeAllTap: () => context.push('/matches'),
        ),
        visitorsAsync.when(
          loading: () => _buildHorizontalShimmer(),
          error: (_, __) =>
              _buildErrorPlaceholder('Unable to load profile visitors'),
          data: (items) {
            if (items.isEmpty) {
              return _buildEmptyPlaceholder('No one has viewed your profile yet');
            }
            final profiles =
                items.map((m) => m['profile'] as UserProfile).toList();
            return SizedBox(
              height: 200,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: profiles.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final profile = profiles[index];
                  return SizedBox(
                    width: 150,
                    child: Stack(
                      children: [
                        ProfileCard(
                          name: profile.fullName,
                          photoUrl: profile.profilePhotoUrl,
                          age: profile.age,
                          occupation: profile.occupation,
                          location: profile.city,
                          premiumTier:
                              profile.premiumTier ?? PremiumTier.free,
                          onTap: isPremium
                              ? () => context.push(
                                  '/profile/${profile.profileId}')
                              : null,
                        ),
                        // Blur overlay for free users
                        if (!isPremium)
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                                child: Container(
                                  color: Colors.white.withAlpha(20),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.visibility_off_outlined,
                                          color: AppColors.primary,
                                          size: 28,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Upgrade to see',
                                          style: GoogleFonts.poppins(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// Shortlisted Section
// ════════════════════════════════════════════════════════════════════════════════

class _ShortlistedSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shortlistedAsync = ref.watch(shortlistedProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Shortlisted',
          onSeeAllTap: () => context.push('/matches'),
        ),
        shortlistedAsync.when(
          loading: () => _buildHorizontalShimmer(),
          error: (_, __) =>
              _buildErrorPlaceholder('Unable to load shortlisted profiles'),
          data: (profiles) {
            if (profiles.isEmpty) {
              return _buildEmptyPlaceholder(
                  'Shortlist profiles you like for quick access');
            }
            return _HorizontalProfileList(
              profiles: profiles,
              onProfileTap: (profile) {
                context.push('/profile/${profile.profileId}');
              },
              showShortlistHeart: true,
            );
          },
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════════
// Shared Widgets
// ════════════════════════════════════════════════════════════════════════════════

/// A horizontally scrollable list of profile cards.
class _HorizontalProfileList extends ConsumerWidget {
  const _HorizontalProfileList({
    required this.profiles,
    this.onProfileTap,
    this.showShortlistHeart = false,
  });

  final List<UserProfile> profiles;
  final void Function(UserProfile profile)? onProfileTap;
  final bool showShortlistHeart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 200,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: profiles.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final profile = profiles[index];
          return SizedBox(
            width: 150,
            child: ProfileCard(
              name: profile.fullName,
              photoUrl: profile.profilePhotoUrl,
              age: profile.age,
              heightCm: profile.heightInCm.round(),
              occupation: profile.occupation,
              location: '${profile.city}, ${profile.state}',
              premiumTier: profile.premiumTier ?? PremiumTier.free,
              profileId: profile.profileId,
              isShortlisted: showShortlistHeart,
              onTap: () => onProfileTap?.call(profile),
              onShortlistTap: () {
                if (showShortlistHeart) {
                  ref
                      .read(matchmakingControllerProvider.notifier)
                      .removeFromShortlist(profile.uid);
                } else {
                  ref
                      .read(matchmakingControllerProvider.notifier)
                      .shortlistProfile(profile.uid);
                }
              },
              onSendInterestTap: () {
                // Navigate to profile for sending interest.
                onProfileTap?.call(profile);
              },
            ),
          );
        },
      ),
    );
  }
}

/// Shimmer placeholder for horizontal scrolling sections.
Widget _buildHorizontalShimmer() {
  return SizedBox(
    height: 200,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 3,
      separatorBuilder: (_, __) => const SizedBox(width: 12),
      itemBuilder: (_, __) => SizedBox(
        width: 150,
        child: LoadingShimmer.profileCard(),
      ),
    ),
  );
}

/// Error placeholder for sections.
Widget _buildErrorPlaceholder(String message) {
  return SizedBox(
    height: 80,
    child: Center(
      child: Text(
        message,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textSecondaryLight,
        ),
      ),
    ),
  );
}

/// Empty state placeholder for sections.
Widget _buildEmptyPlaceholder(String message) {
  return SizedBox(
    height: 80,
    child: Center(
      child: Text(
        message,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textSecondaryLight,
        ),
      ),
    ),
  );
}
