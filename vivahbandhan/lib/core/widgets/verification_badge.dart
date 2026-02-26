import 'package:flutter/material.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';

/// The verification state shown by a [VerificationBadge].
enum VerificationState {
  /// The profile has been verified (green check).
  verified,

  /// Verification is pending (yellow clock).
  pending,

  /// The profile has not been verified (grey shield).
  unverified,
}

/// The size preset for a [VerificationBadge].
enum VerificationBadgeSize {
  /// Small badge suitable for list items and cards (16 px).
  small(16),

  /// Medium badge for general use (22 px).
  medium(22),

  /// Large badge for profile detail views (30 px).
  large(30);

  const VerificationBadgeSize(this.dimension);

  /// The width/height of the badge icon.
  final double dimension;
}

/// The type of verification that has been performed.
enum VerificationType {
  id('ID Verified'),
  phone('Phone Verified'),
  education('Education Verified'),
  income('Income Verified'),
  photo('Photo Verified'),
  full('Fully Verified');

  const VerificationType(this.label);

  /// Human-readable label shown in the tooltip.
  final String label;
}

/// A badge that displays the verification status of a profile.
///
/// Shows a coloured icon representing [verified] (green check),
/// [pending] (yellow clock), or [unverified] (grey shield) states.
///
/// An optional [tooltip] or [verificationType] provides contextual information
/// on long press or hover.
///
/// ```dart
/// VerificationBadge(
///   state: VerificationState.verified,
///   verificationType: VerificationType.id,
///   size: VerificationBadgeSize.small,
/// )
/// ```
class VerificationBadge extends StatelessWidget {
  const VerificationBadge({
    super.key,
    required this.state,
    this.size = VerificationBadgeSize.small,
    this.verificationType,
    this.tooltip,
    this.showLabel = false,
  });

  /// The verification state to display.
  final VerificationState state;

  /// The size of the badge.
  final VerificationBadgeSize size;

  /// The type of verification, used to build the tooltip message.
  ///
  /// If [tooltip] is also provided, [tooltip] takes precedence.
  final VerificationType? verificationType;

  /// An explicit tooltip message. Overrides [verificationType] label.
  final String? tooltip;

  /// Whether to show a text label beside the icon.
  final bool showLabel;

  Color get _color {
    switch (state) {
      case VerificationState.verified:
        return AppColors.verified;
      case VerificationState.pending:
        return AppColors.pending;
      case VerificationState.unverified:
        return AppColors.unverified;
    }
  }

  IconData get _icon {
    switch (state) {
      case VerificationState.verified:
        return Icons.verified_rounded;
      case VerificationState.pending:
        return Icons.schedule_rounded;
      case VerificationState.unverified:
        return Icons.shield_outlined;
    }
  }

  String get _defaultLabel {
    switch (state) {
      case VerificationState.verified:
        return verificationType?.label ?? 'Verified';
      case VerificationState.pending:
        return 'Pending';
      case VerificationState.unverified:
        return 'Unverified';
    }
  }

  String get _tooltipMessage {
    if (tooltip != null) return tooltip!;
    return _defaultLabel;
  }

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(
      _icon,
      size: size.dimension,
      color: _color,
    );

    final Widget badge;

    if (showLabel) {
      badge = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          iconWidget,
          const SizedBox(width: 4),
          Text(
            _defaultLabel,
            style: TextStyle(
              fontSize: size.dimension * 0.55,
              fontWeight: FontWeight.w500,
              color: _color,
            ),
          ),
        ],
      );
    } else {
      badge = iconWidget;
    }

    return Tooltip(
      message: _tooltipMessage,
      preferBelow: false,
      child: badge,
    );
  }
}
