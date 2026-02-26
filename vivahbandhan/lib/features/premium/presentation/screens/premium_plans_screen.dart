import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/core/widgets/loading_shimmer.dart';
import 'package:vivahbandhan/features/premium/presentation/providers/premium_provider.dart';

/// Displays available premium subscription plans with feature comparisons,
/// pricing cards, and testimonials.
class PremiumPlansScreen extends ConsumerWidget {
  const PremiumPlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionAsync = ref.watch(currentSubscriptionProvider);
    final currentTier = ref.watch(premiumTierProvider);

    return Scaffold(
      body: subscriptionAsync.when(
        loading: () => LoadingShimmer.profileDetail(),
        error: (error, _) => Center(
          child: Text('Error loading subscription: $error'),
        ),
        data: (_) => CustomScrollView(
          slivers: [
            // -- App bar with gradient
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: AppColors.primary,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primaryDark, AppColors.primary],
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 32),
                        const Icon(
                          Icons.workspace_premium_rounded,
                          size: 48,
                          color: AppColors.accent,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Find Your Perfect Match Faster',
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Upgrade to unlock premium features',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: AppColors.accentLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => context.pop(),
              ),
            ),

            // -- Current plan indicator
            if (currentTier != null && currentTier != PremiumTier.free)
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.success.withAlpha(80),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.success,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'You are currently on the ${currentTier.displayName} plan',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // -- Feature comparison table
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Compare Plans',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _FeatureComparisonTable(currentTier: currentTier),
            ),

            // -- Pricing cards
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'Choose Your Plan',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _PricingCards(currentTier: currentTier),
            ),

            // -- Money-back guarantee
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      color: AppColors.success.withAlpha(200),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '30-day money back guarantee',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // -- Testimonials
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  'What Our Members Say',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: _TestimonialsSection(),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Feature Comparison Table
// =============================================================================

class _FeatureComparisonTable extends StatelessWidget {
  const _FeatureComparisonTable({this.currentTier});

  final PremiumTier? currentTier;

  static const _features = <_FeatureRow>[
    _FeatureRow('View Profiles', [true, true, true, true]),
    _FeatureRow('Send Interests', [true, true, true, true]),
    _FeatureRow('View Contact Details', [false, true, true, true]),
    _FeatureRow('Chat', [false, true, true, true]),
    _FeatureRow('Video Call', [false, false, true, true]),
    _FeatureRow('Who Viewed Me', [false, true, true, true]),
    _FeatureRow('Profile Boost', [false, false, true, true]),
    _FeatureRow('Kundali Match', [false, false, true, true]),
    _FeatureRow('Priority Support', [false, false, false, true]),
    _FeatureRow('Profile Highlighter', [false, false, false, true]),
  ];

  static const _tiers = ['Free', 'Silver', 'Gold', 'Diamond'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(
          AppColors.primary.withAlpha(15),
        ),
        columnSpacing: 20,
        horizontalMargin: 12,
        headingTextStyle: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
        dataTextStyle: GoogleFonts.poppins(
          fontSize: 13,
          color: AppColors.textPrimaryLight,
        ),
        columns: [
          const DataColumn(label: Text('Feature')),
          for (final tier in _tiers) DataColumn(label: Text(tier)),
        ],
        rows: _features.map((feature) {
          return DataRow(
            cells: [
              DataCell(Text(feature.name)),
              for (int i = 0; i < feature.availability.length; i++)
                DataCell(
                  Icon(
                    feature.availability[i]
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: feature.availability[i]
                        ? AppColors.success
                        : AppColors.dividerLight,
                    size: 20,
                  ),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _FeatureRow {
  const _FeatureRow(this.name, this.availability);

  final String name;
  final List<bool> availability;
}

// =============================================================================
// Pricing Cards
// =============================================================================

class _PricingCards extends StatelessWidget {
  const _PricingCards({this.currentTier});

  final PremiumTier? currentTier;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _PlanCard(
            tier: PremiumTier.silver,
            tierName: 'Silver',
            price: 999,
            durationMonths: 3,
            durationLabel: '3 months',
            color: AppColors.silver,
            foregroundColor: const Color(0xFF6E6E6E),
            isCurrent: currentTier == PremiumTier.silver,
            isPopular: false,
            highlights: const [
              'View Contact Details',
              'Chat with Matches',
              'Who Viewed Me',
              'Unlimited Interests',
            ],
          ),
          const SizedBox(height: 16),
          _PlanCard(
            tier: PremiumTier.gold,
            tierName: 'Gold',
            price: 2499,
            durationMonths: 6,
            durationLabel: '6 months',
            color: AppColors.gold,
            foregroundColor: const Color(0xFF8B6914),
            isCurrent: currentTier == PremiumTier.gold,
            isPopular: true,
            highlights: const [
              'Everything in Silver',
              'Video Calling',
              'Profile Boost',
              'Kundali Match',
              'Incognito Browsing',
            ],
          ),
          const SizedBox(height: 16),
          _PlanCard(
            tier: PremiumTier.diamond,
            tierName: 'Diamond',
            price: 4999,
            durationMonths: 12,
            durationLabel: '12 months',
            color: AppColors.diamond,
            foregroundColor: const Color(0xFF0077B6),
            isCurrent: currentTier == PremiumTier.diamond,
            isPopular: false,
            highlights: const [
              'Everything in Gold',
              'Priority Support',
              'Profile Highlighter',
              'Dedicated Relationship Manager',
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends ConsumerWidget {
  const _PlanCard({
    required this.tier,
    required this.tierName,
    required this.price,
    required this.durationMonths,
    required this.durationLabel,
    required this.color,
    required this.foregroundColor,
    required this.isCurrent,
    required this.isPopular,
    required this.highlights,
  });

  final PremiumTier tier;
  final String tierName;
  final int price;
  final int durationMonths;
  final String durationLabel;
  final Color color;
  final Color foregroundColor;
  final bool isCurrent;
  final bool isPopular;
  final List<String> highlights;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perMonth = (price / durationMonths).ceil();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isPopular ? AppColors.gold : AppColors.dividerLight,
              width: isPopular ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withAlpha(30),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      tierName,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: foregroundColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '\u20B9',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: foregroundColor,
                          ),
                        ),
                        Text(
                          '$price',
                          style: GoogleFonts.poppins(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: foregroundColor,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '/ $durationLabel',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: foregroundColor.withAlpha(180),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: foregroundColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '\u20B9$perMonth / month',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: foregroundColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Features
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: highlights.map((feature) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: foregroundColor,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              feature,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Subscribe button
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isCurrent
                        ? null
                        : () {
                            context.push(
                              '/premium/payment',
                              extra: {
                                'tier': tier,
                                'tierName': tierName,
                                'price': price,
                                'durationMonths': durationMonths,
                                'durationLabel': durationLabel,
                              },
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isCurrent ? AppColors.dividerLight : foregroundColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.dividerLight,
                      disabledForegroundColor: AppColors.textSecondaryLight,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(isCurrent ? 'Current Plan' : 'Subscribe'),
                  ),
                ),
              ),
            ],
          ),
        ),

        // "Most Popular" badge
        if (isPopular)
          Positioned(
            top: -12,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withAlpha(60),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                'Most Popular',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// =============================================================================
// Testimonials Section
// =============================================================================

class _TestimonialsSection extends StatelessWidget {
  const _TestimonialsSection();

  static const _testimonials = [
    _Testimonial(
      name: 'Priya & Rahul',
      quote:
          'VivahBandhan Gold membership helped us find each other. The Kundali match feature confirmed our compatibility!',
      location: 'Mumbai',
    ),
    _Testimonial(
      name: 'Anita & Suresh',
      quote:
          'The video call feature saved us so much time. We were able to connect deeply before meeting in person.',
      location: 'Delhi',
    ),
    _Testimonial(
      name: 'Meera & Vikram',
      quote:
          'Diamond membership was worth every rupee. The dedicated support team made our journey smooth and stress-free.',
      location: 'Bangalore',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _testimonials.length,
        itemBuilder: (context, index) {
          final testimonial = _testimonials[index];
          return Container(
            width: 280,
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(8),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withAlpha(30)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.format_quote_rounded,
                      color: AppColors.accent,
                      size: 24,
                    ),
                    const Spacer(),
                    Row(
                      children: List.generate(
                        5,
                        (i) => const Icon(
                          Icons.star_rounded,
                          color: AppColors.accent,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Text(
                    testimonial.quote,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.textPrimaryLight,
                      height: 1.4,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '- ${testimonial.name}, ${testimonial.location}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Testimonial {
  const _Testimonial({
    required this.name,
    required this.quote,
    required this.location,
  });

  final String name;
  final String quote;
  final String location;
}
