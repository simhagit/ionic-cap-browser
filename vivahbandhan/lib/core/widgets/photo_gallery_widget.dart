import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';

/// A photo gallery widget that displays images in a [PageView] with a
/// dots indicator. Supports a blurred overlay for non-premium users and
/// tapping to view photos full-screen using [PhotoView].
///
/// ```dart
/// PhotoGalleryWidget(
///   photoUrls: ['https://example.com/1.jpg', 'https://example.com/2.jpg'],
///   blurred: !isPremiumUser,
///   heroTagPrefix: 'gallery',
/// )
/// ```
class PhotoGalleryWidget extends StatefulWidget {
  const PhotoGalleryWidget({
    super.key,
    required this.photoUrls,
    this.blurred = false,
    this.height = 350,
    this.borderRadius = 0,
    this.heroTagPrefix,
    this.onBlurTap,
    this.blurMessage = 'Upgrade to Premium to view photos',
  });

  /// List of photo URLs to display.
  final List<String> photoUrls;

  /// Whether to apply a blur overlay on the photos (for non-premium users).
  final bool blurred;

  /// Height of the gallery widget.
  final double height;

  /// Border radius applied to the gallery container.
  final double borderRadius;

  /// Optional prefix for Hero animation tags. Each photo gets
  /// `$heroTagPrefix_$index` as its Hero tag.
  final String? heroTagPrefix;

  /// Called when the user taps on a blurred photo (e.g. to prompt upgrade).
  final VoidCallback? onBlurTap;

  /// Message displayed on the blur overlay.
  final String blurMessage;

  @override
  State<PhotoGalleryWidget> createState() => _PhotoGalleryWidgetState();
}

class _PhotoGalleryWidgetState extends State<PhotoGalleryWidget> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
  }

  void _openFullScreen(BuildContext context, int initialIndex) {
    if (widget.blurred) {
      widget.onBlurTap?.call();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _FullScreenGallery(
          photoUrls: widget.photoUrls,
          initialIndex: initialIndex,
          heroTagPrefix: widget.heroTagPrefix,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.photoUrls.isEmpty) {
      return _buildEmptyState();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            // Page view
            PageView.builder(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              itemCount: widget.photoUrls.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => _openFullScreen(context, index),
                  child: _buildPhoto(index),
                );
              },
            ),

            // Blur overlay
            if (widget.blurred) _buildBlurOverlay(),

            // Photo count indicator (top right)
            Positioned(
              top: 12,
              right: 12,
              child: _buildPhotoCount(),
            ),

            // Dots indicator (bottom centre)
            if (widget.photoUrls.length > 1)
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: _buildDotsIndicator(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoto(int index) {
    final url = widget.photoUrls[index];
    final heroTag = widget.heroTagPrefix != null
        ? '${widget.heroTagPrefix}_$index'
        : null;

    Widget image = CachedNetworkImage(
      imageUrl: url,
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
      errorWidget: (_, __, ___) => Container(
        color: AppColors.dividerLight,
        child: const Center(
          child: Icon(
            Icons.broken_image_outlined,
            size: 48,
            color: AppColors.textSecondaryLight,
          ),
        ),
      ),
    );

    if (heroTag != null) {
      image = Hero(tag: heroTag, child: image);
    }

    return image;
  }

  Widget _buildBlurOverlay() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: widget.onBlurTap,
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              color: Colors.black.withAlpha(40),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.blurMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Upgrade Now',
                        style: TextStyle(
                          color: AppColors.textPrimaryLight,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoCount() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(140),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.photo_library_outlined, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(
            '${_currentPage + 1}/${widget.photoUrls.length}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDotsIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(widget.photoUrls.length, (index) {
        final isActive = index == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : Colors.white.withAlpha(180),
            borderRadius: BorderRadius.circular(3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(40),
                blurRadius: 2,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildEmptyState() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: Container(
        height: widget.height,
        color: AppColors.dividerLight,
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.photo_outlined, size: 48, color: AppColors.textSecondaryLight),
              SizedBox(height: 8),
              Text(
                'No photos available',
                style: TextStyle(
                  color: AppColors.textSecondaryLight,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Full-screen gallery page using PhotoView
// ──────────────────────────────────────────────────────────────────────────────

class _FullScreenGallery extends StatefulWidget {
  const _FullScreenGallery({
    required this.photoUrls,
    required this.initialIndex,
    this.heroTagPrefix,
  });

  final List<String> photoUrls;
  final int initialIndex;
  final String? heroTagPrefix;

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery> {
  late int _currentIndex;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          '${_currentIndex + 1} / ${widget.photoUrls.length}',
          style: const TextStyle(fontSize: 16, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: PhotoViewGallery.builder(
        scrollPhysics: const BouncingScrollPhysics(),
        pageController: _pageController,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemCount: widget.photoUrls.length,
        builder: (context, index) {
          final heroTag = widget.heroTagPrefix != null
              ? '${widget.heroTagPrefix}_$index'
              : null;
          return PhotoViewGalleryPageOptions(
            imageProvider: CachedNetworkImageProvider(widget.photoUrls[index]),
            heroAttributes: heroTag != null
                ? PhotoViewHeroAttributes(tag: heroTag)
                : null,
            minScale: PhotoViewComputedScale.contained,
            maxScale: PhotoViewComputedScale.covered * 2.5,
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.broken_image_outlined, size: 48, color: Colors.white54),
            ),
          );
        },
        loadingBuilder: (_, __) => const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
        backgroundDecoration: const BoxDecoration(color: Colors.black),
      ),
    );
  }
}
