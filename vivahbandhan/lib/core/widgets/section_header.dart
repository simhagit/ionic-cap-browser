import 'package:flutter/material.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';

/// A section header row with a title on the left and an optional
/// "See All" action button on the right.
///
/// Used throughout the app to introduce grouped content sections
/// (e.g. "New Matches", "Premium Profiles", "Recently Viewed").
///
/// ```dart
/// SectionHeader(
///   title: 'New Matches',
///   onSeeAllTap: () => navigateToAllMatches(),
/// )
/// ```
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.onSeeAllTap,
    this.seeAllLabel = 'See All',
    this.titleStyle,
    this.actionStyle,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.trailing,
  });

  /// The section title text.
  final String title;

  /// Called when the "See All" button is tapped. If `null`, the button
  /// is not displayed.
  final VoidCallback? onSeeAllTap;

  /// Label for the trailing action. Defaults to `'See All'`.
  final String seeAllLabel;

  /// Optional custom text style for the title. Falls back to a sensible
  /// default that matches the app theme.
  final TextStyle? titleStyle;

  /// Optional custom text style for the "See All" action label.
  final TextStyle? actionStyle;

  /// Outer padding around the header row.
  final EdgeInsetsGeometry padding;

  /// An optional custom trailing widget. When provided, it replaces
  /// the default "See All" text button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: titleStyle ??
                  const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryLight,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailing != null)
            trailing!
          else if (onSeeAllTap != null)
            GestureDetector(
              onTap: onSeeAllTap,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      seeAllLabel,
                      style: actionStyle ??
                          const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
