import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';
import 'package:vivahbandhan/core/enums/enums.dart';

/// Display mode for the [PremiumBadge].
enum PremiumBadgeMode {
  /// Shown as a small inline chip alongside text.
  inline,

  /// Shown as a positioned overlay (e.g. on top of a photo).
  overlay,
}

/// A badge that displays the user's premium subscription tier.
///
/// Supports Silver, Gold, Platinum, and Diamond tiers with appropriate
/// colours and icons. The Diamond tier includes an animated shimmer effect
/// for visual distinction.
///
/// ```dart
/// PremiumBadge(
///   tier: PremiumTier.gold,
///   mode: PremiumBadgeMode.inline,
/// )
/// ```
class PremiumBadge extends StatelessWidget {
  const PremiumBadge({
    super.key,
    required this.tier,
    this.mode = PremiumBadgeMode.inline,
    this.size = 20,
    this.showLabel = true,
  });

  /// The premium tier to display.
  final PremiumTier tier;

  /// How the badge should be rendered.
  final PremiumBadgeMode mode;

  /// The icon size in logical pixels.
  final double size;

  /// Whether to show the tier label beside the icon.
  final bool showLabel;

  /// Returns the primary colour for the given tier.
  Color get _color {
    switch (tier) {
      case PremiumTier.silver:
        return AppColors.silver;
      case PremiumTier.gold:
        return AppColors.gold;
      case PremiumTier.platinum:
        return const Color(0xFFE5E4E2);
      case PremiumTier.diamond:
        return AppColors.diamond;
      case PremiumTier.free:
        return AppColors.unverified;
    }
  }

  /// Returns a darker accent colour used for text and icon foreground.
  Color get _foregroundColor {
    switch (tier) {
      case PremiumTier.silver:
        return const Color(0xFF6E6E6E);
      case PremiumTier.gold:
        return const Color(0xFF8B6914);
      case PremiumTier.platinum:
        return const Color(0xFF4A4A4A);
      case PremiumTier.diamond:
        return const Color(0xFF0077B6);
      case PremiumTier.free:
        return AppColors.textSecondaryLight;
    }
  }

  /// Returns the background gradient for overlay mode.
  LinearGradient get _gradient {
    switch (tier) {
      case PremiumTier.silver:
        return const LinearGradient(
          colors: [Color(0xFFC0C0C0), Color(0xFFE8E8E8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case PremiumTier.gold:
        return AppColors.goldGradient;
      case PremiumTier.platinum:
        return const LinearGradient(
          colors: [Color(0xFFE5E4E2), Color(0xFFF5F5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case PremiumTier.diamond:
        return const LinearGradient(
          colors: [Color(0xFFB9F2FF), Color(0xFFE0F7FA), Color(0xFFB9F2FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case PremiumTier.free:
        return const LinearGradient(
          colors: [Color(0xFFE0E0E0), Color(0xFFF5F5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  IconData get _icon {
    switch (tier) {
      case PremiumTier.silver:
        return Icons.workspace_premium_rounded;
      case PremiumTier.gold:
        return Icons.workspace_premium_rounded;
      case PremiumTier.platinum:
        return Icons.stars_rounded;
      case PremiumTier.diamond:
        return Icons.diamond_rounded;
      case PremiumTier.free:
        return Icons.person_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Free tier should not display a badge.
    if (tier == PremiumTier.free) {
      return const SizedBox.shrink();
    }

    return mode == PremiumBadgeMode.overlay
        ? _buildOverlay()
        : _buildInline();
  }

  Widget _buildInline() {
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withAlpha(40),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _color.withAlpha(100), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: size * 0.75, color: _foregroundColor),
          if (showLabel) ...[
            const SizedBox(width: 4),
            Text(
              tier.displayName,
              style: TextStyle(
                fontSize: size * 0.55,
                fontWeight: FontWeight.w600,
                color: _foregroundColor,
              ),
            ),
          ],
        ],
      ),
    );

    if (tier == PremiumTier.diamond) {
      return _wrapWithShimmer(content);
    }
    return content;
  }

  Widget _buildOverlay() {
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: _gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _color.withAlpha(60),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: size * 0.8, color: _foregroundColor),
          if (showLabel) ...[
            const SizedBox(width: 4),
            Text(
              tier.displayName,
              style: TextStyle(
                fontSize: size * 0.55,
                fontWeight: FontWeight.bold,
                color: _foregroundColor,
              ),
            ),
          ],
        ],
      ),
    );

    if (tier == PremiumTier.diamond) {
      return _wrapWithShimmer(content);
    }
    return content;
  }

  /// Wraps [child] in a [Shimmer] animation for the Diamond tier effect.
  Widget _wrapWithShimmer(Widget child) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFB9F2FF),
      highlightColor: Colors.white,
      period: const Duration(milliseconds: 2500),
      child: child,
    );
  }
}
