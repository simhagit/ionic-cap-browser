import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';

/// A collection of shimmer loading placeholder widgets used while data is
/// being fetched. Each variant mimics the layout of its corresponding real
/// widget so the user sees a smooth skeleton-to-content transition.
///
/// Use the named factory constructors for convenience:
/// ```dart
/// LoadingShimmer.profileCard()
/// LoadingShimmer.profileDetail()
/// LoadingShimmer.listItem()
/// LoadingShimmer.grid(crossAxisCount: 2, itemCount: 4)
/// ```
class LoadingShimmer extends StatelessWidget {
  const LoadingShimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.enabled = true,
  });

  /// The placeholder skeleton layout to shimmer.
  final Widget child;

  /// Base colour of the shimmer. Falls back to a light grey.
  final Color? baseColor;

  /// Highlight colour of the shimmer sweep. Falls back to near-white.
  final Color? highlightColor;

  /// Whether the shimmer animation is active.
  final bool enabled;

  // ────────────────────────────────────────────────────────────────────────────
  // Factory: Profile Card (grid item)
  // ────────────────────────────────────────────────────────────────────────────

  /// A shimmer skeleton shaped like a single [ProfileCard] in grid mode.
  factory LoadingShimmer.profileCard({Key? key}) {
    return LoadingShimmer(
      key: key,
      child: const _ProfileCardShimmer(),
    );
  }

  // ────────────────────────────────────────────────────────────────────────────
  // Factory: Profile Detail page
  // ────────────────────────────────────────────────────────────────────────────

  /// A shimmer skeleton shaped like a full profile detail page.
  factory LoadingShimmer.profileDetail({Key? key}) {
    return LoadingShimmer(
      key: key,
      child: const _ProfileDetailShimmer(),
    );
  }

  // ────────────────────────────────────────────────────────────────────────────
  // Factory: List item
  // ────────────────────────────────────────────────────────────────────────────

  /// A shimmer skeleton shaped like a horizontal list item row.
  factory LoadingShimmer.listItem({Key? key, int count = 1}) {
    return LoadingShimmer(
      key: key,
      child: _ListItemShimmer(count: count),
    );
  }

  // ────────────────────────────────────────────────────────────────────────────
  // Factory: Grid of profile cards
  // ────────────────────────────────────────────────────────────────────────────

  /// A shimmer skeleton showing a grid of profile card placeholders.
  factory LoadingShimmer.grid({
    Key? key,
    int crossAxisCount = 2,
    int itemCount = 4,
  }) {
    return LoadingShimmer(
      key: key,
      child: _GridShimmer(
        crossAxisCount: crossAxisCount,
        itemCount: itemCount,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return Shimmer.fromColors(
      baseColor: baseColor ?? Colors.grey.shade300,
      highlightColor: highlightColor ?? Colors.grey.shade100,
      enabled: enabled,
      child: child,
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Profile Card Shimmer
// ──────────────────────────────────────────────────────────────────────────────

class _ProfileCardShimmer extends StatelessWidget {
  const _ProfileCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Photo placeholder
          Expanded(
            flex: 3,
            child: Container(
              color: Colors.white,
            ),
          ),
          // Text placeholders
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ShimmerBox(width: 100, height: 14, borderRadius: 4),
                  const SizedBox(height: 6),
                  _ShimmerBox(width: 140, height: 10, borderRadius: 4),
                  const SizedBox(height: 4),
                  _ShimmerBox(width: 80, height: 10, borderRadius: 4),
                  const Spacer(),
                  Row(
                    children: [
                      _ShimmerBox(width: 28, height: 28, borderRadius: 14),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: _ShimmerBox(
                          width: double.infinity,
                          height: 28,
                          borderRadius: 8,
                        ),
                      ),
                    ],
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

// ──────────────────────────────────────────────────────────────────────────────
// Profile Detail Shimmer
// ──────────────────────────────────────────────────────────────────────────────

class _ProfileDetailShimmer extends StatelessWidget {
  const _ProfileDetailShimmer();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photo gallery placeholder
          Container(
            height: 350,
            color: Colors.white,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name
                _ShimmerBox(width: 180, height: 22, borderRadius: 6),
                const SizedBox(height: 8),
                // Details line
                _ShimmerBox(width: 240, height: 14, borderRadius: 4),
                const SizedBox(height: 6),
                _ShimmerBox(width: 200, height: 14, borderRadius: 4),
                const SizedBox(height: 20),

                // Section: About
                _ShimmerBox(width: 80, height: 16, borderRadius: 4),
                const SizedBox(height: 10),
                _ShimmerBox(width: double.infinity, height: 12, borderRadius: 4),
                const SizedBox(height: 6),
                _ShimmerBox(width: double.infinity, height: 12, borderRadius: 4),
                const SizedBox(height: 6),
                _ShimmerBox(width: 160, height: 12, borderRadius: 4),
                const SizedBox(height: 24),

                // Section: Basic Info
                _ShimmerBox(width: 100, height: 16, borderRadius: 4),
                const SizedBox(height: 12),
                ..._buildInfoRows(5),
                const SizedBox(height: 24),

                // Section: Family
                _ShimmerBox(width: 100, height: 16, borderRadius: 4),
                const SizedBox(height: 12),
                ..._buildInfoRows(4),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildInfoRows(int count) {
    return List.generate(count, (index) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            _ShimmerBox(width: 100, height: 12, borderRadius: 4),
            const Spacer(),
            _ShimmerBox(width: 120, height: 12, borderRadius: 4),
          ],
        ),
      );
    });
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// List Item Shimmer
// ──────────────────────────────────────────────────────────────────────────────

class _ListItemShimmer extends StatelessWidget {
  const _ListItemShimmer({this.count = 1});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(count, (index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              // Avatar placeholder
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShimmerBox(width: 120, height: 14, borderRadius: 4),
                    const SizedBox(height: 6),
                    _ShimmerBox(width: 180, height: 11, borderRadius: 4),
                    const SizedBox(height: 4),
                    _ShimmerBox(width: 80, height: 11, borderRadius: 4),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _ShimmerBox(width: 28, height: 28, borderRadius: 14),
            ],
          ),
        );
      }),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Grid Shimmer
// ──────────────────────────────────────────────────────────────────────────────

class _GridShimmer extends StatelessWidget {
  const _GridShimmer({
    required this.crossAxisCount,
    required this.itemCount,
  });

  final int crossAxisCount;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.65,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: itemCount,
      itemBuilder: (_, __) => const _ProfileCardShimmer(),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Shimmer box primitive
// ──────────────────────────────────────────────────────────────────────────────

/// A simple rectangular shimmer placeholder block.
class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({
    required this.width,
    required this.height,
    this.borderRadius = 4,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
