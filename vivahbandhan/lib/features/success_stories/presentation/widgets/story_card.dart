import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/app/theme/app_text_styles.dart';
import 'package:vivahbandhan/features/success_stories/domain/entities/success_story.dart';

/// A reusable card that displays a success story summary.
///
/// Shows the couple's photo(s), names, optional wedding date, a short excerpt
/// of their story, and a "Verified" badge when applicable. Tapping the card
/// calls [onTap] which typically navigates to the full story detail view.
///
/// Use [StoryCard.featured] for the large featured card at the top of the list.
class StoryCard extends StatelessWidget {
  const StoryCard({
    super.key,
    required this.story,
    this.onTap,
    this.isFeatured = false,
  });

  /// Creates a featured (large) variant of the story card.
  const StoryCard.featured({
    super.key,
    required this.story,
    this.onTap,
  }) : isFeatured = true;

  /// The success story data to display.
  final SuccessStory story;

  /// Called when the card is tapped (e.g. to show the full story).
  final VoidCallback? onTap;

  /// Whether to render the larger featured card layout.
  final bool isFeatured;

  @override
  Widget build(BuildContext context) {
    if (isFeatured) {
      return _buildFeaturedCard(context);
    }
    return _buildStandardCard(context);
  }

  // ===========================================================================
  // Featured Card Layout
  // ===========================================================================

  Widget _buildFeaturedCard(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withAlpha(30),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Couple photo
            SizedBox(
              height: 220,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildCouplePhoto(large: true),
                  // Gradient overlay at bottom for text readability
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withAlpha(160),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // "Featured" badge
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: AppColors.textPrimaryLight,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Featured',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Names over image
                  Positioned(
                    bottom: 12,
                    left: 16,
                    right: 16,
                    child: Text(
                      '${story.partnerOneName} & ${story.partnerTwoName}',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          const Shadow(
                            blurRadius: 8,
                            color: Colors.black54,
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            // Story details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Wedding date and verified badge
                  Row(
                    children: [
                      if (story.weddingDate != null) ...[
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 14,
                          color: AppColors.textSecondaryLight,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Married on ${DateFormat('dd MMM yyyy').format(story.weddingDate!)}',
                          style: AppTextStyles.bodySmall,
                        ),
                        const Spacer(),
                      ] else
                        const Spacer(),
                      if (story.isVerified) _buildVerifiedBadge(),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Story excerpt
                  Text(
                    story.storyText,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondaryLight,
                      height: 1.6,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),

                  // Read more link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Read Full Story',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // Standard Card Layout
  // ===========================================================================

  Widget _buildStandardCard(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Couple photo section
              SizedBox(
                width: 120,
                child: _buildCouplePhoto(large: false),
              ),

              // Story details
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Names
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${story.partnerOneName} & ${story.partnerTwoName}',
                              style: AppTextStyles.labelLarge.copyWith(
                                fontSize: 15,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (story.isVerified) ...[
                            const SizedBox(width: 6),
                            _buildVerifiedBadge(),
                          ],
                        ],
                      ),

                      // Wedding date
                      if (story.weddingDate != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 12,
                              color: AppColors.textSecondaryLight,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat('dd MMM yyyy')
                                  .format(story.weddingDate!),
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 8),

                      // Story excerpt
                      Text(
                        story.storyText,
                        style: AppTextStyles.bodySmall.copyWith(
                          height: 1.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const Spacer(),
                      const SizedBox(height: 4),

                      // Read more
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Read More',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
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
      ),
    );
  }

  // ===========================================================================
  // Shared Helpers
  // ===========================================================================

  /// Builds the couple photo section.
  ///
  /// If the story has photo URLs, shows the first photo. Otherwise shows
  /// stacked circular avatar placeholders with the partners' initials.
  Widget _buildCouplePhoto({required bool large}) {
    if (story.photoUrls.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: story.photoUrls.first,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (_, __) => Container(
          color: AppColors.dividerLight,
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
        errorWidget: (_, __, ___) => _buildAvatarFallback(large: large),
      );
    }

    return _buildAvatarFallback(large: large);
  }

  /// Fallback when no photos are available -- stacked circular avatars with
  /// partner initials.
  Widget _buildAvatarFallback({required bool large}) {
    final double avatarRadius = large ? 36 : 22;

    return Container(
      color: AppColors.backgroundLight,
      child: Center(
        child: SizedBox(
          width: avatarRadius * 3,
          height: avatarRadius * 2,
          child: Stack(
            children: [
              // Partner one avatar
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: CircleAvatar(
                  radius: avatarRadius,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    _initial(story.partnerOneName),
                    style: GoogleFonts.poppins(
                      fontSize: avatarRadius * 0.7,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              // Partner two avatar (overlapping)
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: CircleAvatar(
                  radius: avatarRadius,
                  backgroundColor: AppColors.saffron,
                  child: Text(
                    _initial(story.partnerTwoName),
                    style: GoogleFonts.poppins(
                      fontSize: avatarRadius * 0.7,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              // Heart icon in between
              Positioned.fill(
                child: Center(
                  child: Container(
                    width: avatarRadius * 0.7,
                    height: avatarRadius * 0.7,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.favorite,
                      size: avatarRadius * 0.45,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The "Verified" badge shown next to story details.
  Widget _buildVerifiedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.verified.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.verified.withAlpha(60),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.verified_rounded,
            size: 13,
            color: AppColors.verified,
          ),
          const SizedBox(width: 3),
          Text(
            'Verified',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.verified,
            ),
          ),
        ],
      ),
    );
  }

  /// Returns the first character of [name] in uppercase, or "?" if empty.
  String _initial(String name) {
    if (name.isEmpty) return '?';
    return name[0].toUpperCase();
  }
}
