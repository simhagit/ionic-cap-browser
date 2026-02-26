import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/core/enums/enums.dart';
import 'package:vivahbandhan/core/widgets/premium_badge.dart';
import 'package:vivahbandhan/core/widgets/verification_badge.dart';

/// Controls whether the [ProfileCard] renders in grid or list mode.
enum ProfileCardLayout {
  /// Vertical card suited for grid views.
  grid,

  /// Horizontal card suited for list views.
  list,
}

/// A summary card displaying a profile's key information.
///
/// Shows the profile photo (via [CachedNetworkImage]), name, age, height,
/// occupation, and location. Overlays include a [VerificationBadge] and
/// an optional [PremiumBadge]. Action buttons for shortlisting (heart)
/// and sending interest are provided at the bottom.
///
/// Supports both [ProfileCardLayout.grid] and [ProfileCardLayout.list] modes.
///
/// ```dart
/// ProfileCard(
///   photoUrl: 'https://example.com/photo.jpg',
///   name: 'Priya S.',
///   age: 26,
///   heightCm: 162,
///   occupation: 'Software Engineer',
///   location: 'Mumbai, Maharashtra',
///   verificationState: VerificationState.verified,
///   premiumTier: PremiumTier.gold,
///   onTap: () => navigateToProfile(),
/// )
/// ```
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    required this.name,
    this.photoUrl,
    this.age,
    this.heightCm,
    this.occupation,
    this.location,
    this.verificationState = VerificationState.unverified,
    this.verificationType,
    this.premiumTier = PremiumTier.free,
    this.isManagedByFamily = false,
    this.isShortlisted = false,
    this.layout = ProfileCardLayout.grid,
    this.onTap,
    this.onShortlistTap,
    this.onSendInterestTap,
    this.profileId,
  });

  /// The candidate's display name.
  final String name;

  /// URL of the primary profile photo.
  final String? photoUrl;

  /// Age of the candidate in years.
  final int? age;

  /// Height of the candidate in centimetres.
  final int? heightCm;

  /// Occupation / job title.
  final String? occupation;

  /// City / state / location string.
  final String? location;

  /// Verification status shown as a badge overlay on the photo.
  final VerificationState verificationState;

  /// The specific verification type for the tooltip.
  final VerificationType? verificationType;

  /// Premium tier badge shown if the user is on a paid plan.
  final PremiumTier premiumTier;

  /// Whether the profile is managed by a family member.
  final bool isManagedByFamily;

  /// Whether the viewer has already shortlisted this profile.
  final bool isShortlisted;

  /// Layout mode: grid (vertical) or list (horizontal).
  final ProfileCardLayout layout;

  /// Called when the entire card is tapped (e.g. to navigate to detail).
  final VoidCallback? onTap;

  /// Called when the shortlist (heart) button is tapped.
  final VoidCallback? onShortlistTap;

  /// Called when the "Send Interest" button is tapped.
  final VoidCallback? onSendInterestTap;

  /// Optional profile ID for Hero animation tags.
  final String? profileId;

  /// Converts centimetres to a human-readable height string (e.g. "5'4\"").
  String _formatHeight(int cm) {
    final totalInches = (cm / 2.54).round();
    final feet = totalInches ~/ 12;
    final inches = totalInches % 12;
    return "$feet'$inches\"";
  }

  @override
  Widget build(BuildContext context) {
    return layout == ProfileCardLayout.grid
        ? _buildGridCard(context)
        : _buildListCard(context);
  }

  // ────────────────────────────────────────────────────────────────────────────
  // Grid Layout
  // ────────────────────────────────────────────────────────────────────────────

  Widget _buildGridCard(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Photo section
            Expanded(
              flex: 3,
              child: _buildPhotoSection(context),
            ),
            // Info section
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildNameRow(),
                    const SizedBox(height: 2),
                    _buildDetailsText(),
                    const Spacer(),
                    _buildActionRow(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────────────────
  // List Layout
  // ────────────────────────────────────────────────────────────────────────────

  Widget _buildListCard(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 130,
          child: Row(
            children: [
              // Photo (left side)
              SizedBox(
                width: 120,
                child: _buildPhotoSection(context),
              ),
              // Info (right side)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildNameRow(),
                      const SizedBox(height: 4),
                      _buildDetailsText(),
                      if (isManagedByFamily) ...[
                        const SizedBox(height: 4),
                        _buildFamilyIndicator(),
                      ],
                      const Spacer(),
                      _buildActionRow(),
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

  // ────────────────────────────────────────────────────────────────────────────
  // Shared Sub-widgets
  // ────────────────────────────────────────────────────────────────────────────

  Widget _buildPhotoSection(BuildContext context) {
    final heroTag = profileId != null ? 'profile_photo_$profileId' : null;

    Widget image;
    if (photoUrl != null && photoUrl!.isNotEmpty) {
      image = CachedNetworkImage(
        imageUrl: photoUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (_, __) => Container(
          color: AppColors.dividerLight,
          child: const Center(
            child: Icon(Icons.person, size: 40, color: AppColors.textSecondaryLight),
          ),
        ),
        errorWidget: (_, __, ___) => Container(
          color: AppColors.dividerLight,
          child: const Center(
            child: Icon(Icons.broken_image_outlined, size: 40, color: AppColors.textSecondaryLight),
          ),
        ),
      );
    } else {
      image = Container(
        color: AppColors.dividerLight,
        child: const Center(
          child: Icon(Icons.person, size: 48, color: AppColors.textSecondaryLight),
        ),
      );
    }

    if (heroTag != null) {
      image = Hero(tag: heroTag, child: image);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        image,
        // Verification badge
        Positioned(
          top: 8,
          left: 8,
          child: VerificationBadge(
            state: verificationState,
            verificationType: verificationType,
            size: VerificationBadgeSize.small,
          ),
        ),
        // Premium badge
        if (premiumTier.isPaid)
          Positioned(
            top: 8,
            right: 8,
            child: PremiumBadge(
              tier: premiumTier,
              mode: PremiumBadgeMode.overlay,
              size: 16,
              showLabel: false,
            ),
          ),
        // Family managed indicator (grid only)
        if (isManagedByFamily && layout == ProfileCardLayout.grid)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 3),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withAlpha(140),
                    Colors.black.withAlpha(0),
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.family_restroom, size: 12, color: Colors.white70),
                  SizedBox(width: 4),
                  Text(
                    'Profile by family',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNameRow() {
    return Row(
      children: [
        Expanded(
          child: Text(
            name,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryLight,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (premiumTier.isPaid && layout == ProfileCardLayout.list) ...[
          const SizedBox(width: 4),
          PremiumBadge(
            tier: premiumTier,
            mode: PremiumBadgeMode.inline,
            size: 14,
            showLabel: false,
          ),
        ],
      ],
    );
  }

  Widget _buildDetailsText() {
    final parts = <String>[];
    if (age != null) parts.add('$age yrs');
    if (heightCm != null) parts.add(_formatHeight(heightCm!));
    if (occupation != null && occupation!.isNotEmpty) parts.add(occupation!);
    if (location != null && location!.isNotEmpty) parts.add(location!);

    return Text(
      parts.join(' | '),
      style: const TextStyle(
        fontSize: 11,
        color: AppColors.textSecondaryLight,
        height: 1.4,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildFamilyIndicator() {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.family_restroom, size: 12, color: AppColors.saffron),
        SizedBox(width: 4),
        Text(
          'Profile managed by family',
          style: TextStyle(
            fontSize: 10,
            color: AppColors.saffron,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildActionRow() {
    return Row(
      children: [
        // Shortlist (heart) button
        _ActionIconButton(
          icon: isShortlisted ? Icons.favorite : Icons.favorite_border,
          color: isShortlisted ? AppColors.error : AppColors.textSecondaryLight,
          tooltip: isShortlisted ? 'Remove from shortlist' : 'Shortlist',
          onTap: onShortlistTap,
          size: 20,
        ),
        const SizedBox(width: 8),
        // Send Interest button
        Expanded(
          child: SizedBox(
            height: 28,
            child: ElevatedButton(
              onPressed: onSendInterestTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                textStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Send Interest'),
            ),
          ),
        ),
      ],
    );
  }
}

/// A small icon button used in the profile card action row.
class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    this.onTap,
    this.size = 22,
  });

  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: size, color: color),
        ),
      ),
    );
  }
}
