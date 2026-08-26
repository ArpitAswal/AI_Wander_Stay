import 'package:flutter/material.dart';
import '../../../../shared/models/image_view_model.dart';
import '../../../../shared/widgets/image_view.dart';

class CarouselSlider extends StatefulWidget {
  final List<String> imageUrls;
  final double height;
  final double? width;
  final BorderRadiusGeometry? borderRadius;
  final Color? activeIndicatorColor;
  final Color? inactiveIndicatorColor;

  const CarouselSlider({
    super.key,
    required this.imageUrls,
    required this.height,
    this.width,
    this.borderRadius,
    this.activeIndicatorColor,
    this.inactiveIndicatorColor,
  });

  @override
  State<CarouselSlider> createState() => _CarouselSliderState();
}

class _CarouselSliderState extends State<CarouselSlider> {
  late final PageController _pageController;
  int _currentIndex = 0;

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor =
        widget.activeIndicatorColor ?? theme.colorScheme.primary;
    final inactiveColor =
        widget.inactiveIndicatorColor ??
        theme.colorScheme.surface.withValues(alpha: 0.6);
    final radius = widget.borderRadius ?? BorderRadius.zero;

    if (widget.imageUrls.isEmpty) {
      return Container(
        height: widget.height,
        width: widget.width ?? double.infinity,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: radius,
        ),
        child: const Icon(Icons.image_not_supported),
      );
    }

    return SizedBox(
      height: widget.height,
      width: widget.width ?? double.infinity,
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: widget.imageUrls.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return ImageView(
                  image: ImageViewData.network(widget.imageUrls[index]),
                  width: double.infinity,
                  height: widget.height,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                );
              },
            ),
            if (widget.imageUrls.length > 1)
              Positioned(
                bottom: 8,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(widget.imageUrls.length, (index) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 3.0),
                      height: 6.0,
                      width: _currentIndex == index ? 16.0 : 6.0,
                      decoration: BoxDecoration(
                        color: _currentIndex == index
                            ? activeColor
                            : inactiveColor,
                        borderRadius: BorderRadius.circular(3.0),
                      ),
                    );
                  }),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
