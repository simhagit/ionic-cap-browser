import 'package:flutter/material.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';

/// A generic empty-state widget used to communicate that there is no data
/// to display. Supports an icon, title, subtitle, and an optional action
/// button.
///
/// Common use-cases include:
/// - Empty search results
/// - No matches found
/// - Empty inbox / shortlist
/// - Feature under maintenance
///
/// ```dart
/// EmptyStateWidget(
///   icon: Icons.search_off_rounded,
///   title: 'No results found',
///   subtitle: 'Try adjusting your filters or search criteria.',
///   actionLabel: 'Clear Filters',
///   onActionTap: () => clearFilters(),
/// )
/// ```
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    this.icon,
    this.iconWidget,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onActionTap,
    this.iconSize = 72,
    this.iconColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
  }) : assert(
         icon != null || iconWidget != null,
         'Either icon or iconWidget must be provided.',
       );

  /// The [IconData] to display at the top. Ignored if [iconWidget] is set.
  final IconData? icon;

  /// A custom widget displayed in place of the default [Icon]. Takes
  /// precedence over [icon] if both are provided.
  final Widget? iconWidget;

  /// Primary message text (e.g. "No results found").
  final String title;

  /// Secondary message text with additional context.
  final String? subtitle;

  /// Label for the optional action button.
  final String? actionLabel;

  /// Called when the action button is tapped.
  final VoidCallback? onActionTap;

  /// Size of the icon in logical pixels.
  final double iconSize;

  /// Colour of the icon. Defaults to [AppColors.textSecondaryLight].
  final Color? iconColor;

  /// Outer padding around the entire widget.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            iconWidget ??
                Icon(
                  icon,
                  size: iconSize,
                  color: iconColor ?? AppColors.textSecondaryLight.withAlpha(150),
                ),
            const SizedBox(height: 20),

            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
            ),

            // Subtitle
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondaryLight,
                  height: 1.5,
                ),
              ),
            ],

            // Action button
            if (actionLabel != null && onActionTap != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onActionTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
