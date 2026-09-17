import 'package:carousel_slider/carousel_slider.dart' as cs;
import 'package:flutter/material.dart';

import '../../../../shared/models/image_view_model.dart';
import '../../../../shared/widgets/image_view.dart';
import '../../core/extensions/media_query_extension.dart';

/// Re-export CarouselSliderController and CarouselOptions for parent customization if needed
export 'package:carousel_slider/carousel_slider.dart'
    show CarouselSliderController, CarouselOptions;

/// A shared, highly-customizable carousel slider widget powered by `package:carousel_slider`.
///
/// Supports full parent override for:
/// - [height], [width], [borderRadius]
/// - [autoPlay], [autoPlayInterval], [autoPlayAnimationDuration], [autoPlayCurve]
/// - [enableInfiniteScroll], [viewportFraction], [enlargeCenterPage]
/// - [activeIndicatorColor], [inactiveIndicatorColor], [showIndicators]
/// - [fit], [onPageChanged], [controller]
class CarouselSlider extends StatefulWidget {
  /// The list of image URLs to display.
  final List<String> imageUrls;

  /// Height of the carousel slider.
  final double height;

  /// Optional width of the carousel slider (defaults to double.infinity).
  final double? width;

  /// Optional border radius for clipping the carousel.
  final BorderRadiusGeometry? borderRadius;

  /// Whether the carousel should automatically slide to the next image (defaults to true).
  final bool autoPlay;

  /// Duration interval between automatic slide transitions (defaults to 4 seconds).
  final Duration autoPlayInterval;

  /// Animation duration when transitioning slides (defaults to 800ms).
  final Duration autoPlayAnimationDuration;

  /// Animation curve for automatic slide transitions.
  final Curve autoPlayCurve;

  /// Determines if carousel should continuously loop.
  final bool enableInfiniteScroll;

  /// The fraction of viewport that each page should occupy (default: 1.0 for edge-to-edge).
  final double viewportFraction;

  /// Whether to enlarge the active centered page.
  final bool enlargeCenterPage;

  /// Image fit inside the carousel.
  final BoxFit fit;

  /// Custom active indicator color (defaults to theme primaryContainer / primary).
  final Color? activeIndicatorColor;

  /// Custom inactive indicator color (defaults to surface with alpha).
  final Color? inactiveIndicatorColor;

  /// Whether to show the bottom pill/dot page indicators.
  final bool showIndicators;

  /// Optional callback invoked when the page changes.
  final void Function(int index)? onPageChanged;

  /// Optional carousel slider controller for programmatic control.
  final cs.CarouselSliderController? controller;

  const CarouselSlider({
    super.key,
    required this.imageUrls,
    required this.height,
    this.width,
    this.borderRadius,
    this.autoPlay = true,
    this.autoPlayInterval = const Duration(seconds: 4),
    this.autoPlayAnimationDuration = const Duration(milliseconds: 800),
    this.autoPlayCurve = Curves.fastOutSlowIn,
    this.enableInfiniteScroll = true,
    this.viewportFraction = 1.0,
    this.enlargeCenterPage = false,
    this.fit = BoxFit.cover,
    this.activeIndicatorColor,
    this.inactiveIndicatorColor,
    this.showIndicators = true,
    this.onPageChanged,
    this.controller,
  });

  @override
  State<CarouselSlider> createState() => _CarouselSliderState();
}

class _CarouselSliderState extends State<CarouselSlider> {
  late final ValueNotifier<int> _currentIndexNotifier;

  @override
  void initState() {
    super.initState();
    _currentIndexNotifier = ValueNotifier<int>(0);
  }

  @override
  void dispose() {
    _currentIndexNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final activeColor =
        widget.activeIndicatorColor ?? colorScheme.primaryContainer;
    final inactiveColor =
        widget.inactiveIndicatorColor ??
        colorScheme.surface.withValues(alpha: 0.6);
    final radius = widget.borderRadius ?? BorderRadius.zero;

    if (widget.imageUrls.isEmpty) {
      return Container(
        height: widget.height,
        width: widget.width ?? double.infinity,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainer,
          borderRadius: radius,
        ),
        alignment: AlignmentGeometry.center,
        child: Icon(
          Icons.image_not_supported,
          size: context.screenWidth * 0.2,
          color: theme.colorScheme.primaryContainer,
        ),
      );
    }

    final hasMultipleImages = widget.imageUrls.length > 1;

    return SizedBox(
      height: widget.height,
      width: widget.width ?? double.infinity,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            cs.CarouselSlider.builder(
              carouselController: widget.controller,
              itemCount: widget.imageUrls.length,
              options: cs.CarouselOptions(
                height: widget.height,
                viewportFraction: widget.viewportFraction,
                initialPage: 0,
                enableInfiniteScroll:
                    hasMultipleImages && widget.enableInfiniteScroll,
                reverse: false,
                autoPlay: hasMultipleImages && widget.autoPlay,
                autoPlayInterval: widget.autoPlayInterval,
                autoPlayAnimationDuration: widget.autoPlayAnimationDuration,
                autoPlayCurve: widget.autoPlayCurve,
                enlargeCenterPage: widget.enlargeCenterPage,
                scrollDirection: Axis.horizontal,
                onPageChanged: (index, reason) {
                  _currentIndexNotifier.value = index;
                  widget.onPageChanged?.call(index);
                },
              ),
              itemBuilder: (context, index, realIndex) {
                return ImageView(
                  image: ImageViewData.network(widget.imageUrls[index]),
                  width: widget.width ?? double.infinity,
                  height: widget.height,
                  fit: widget.fit,
                  filterQuality: FilterQuality.high,
                );
              },
            ),

            // ── Indicator Dots ──
            if (hasMultipleImages && widget.showIndicators)
              Positioned(
                bottom: 8,
                left: 0,
                right: 0,
                child: ValueListenableBuilder<int>(
                  valueListenable: _currentIndexNotifier,
                  builder: (context, currentIndex, child) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(widget.imageUrls.length, (index) {
                        final isSelected = currentIndex == index;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 3.0),
                          height: 6.0,
                          width: isSelected ? 16.0 : 6.0,
                          decoration: BoxDecoration(
                            color: isSelected ? activeColor : inactiveColor,
                            borderRadius: BorderRadius.circular(3.0),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
