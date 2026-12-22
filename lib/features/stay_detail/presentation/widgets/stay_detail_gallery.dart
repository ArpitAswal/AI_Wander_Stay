import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/extensions/app_glass_theme.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_image_viewer.dart';
import 'package:wanderstay/core/shared_widgets/app_network_image.dart';
import 'package:wanderstay/core/shared_widgets/stay_photo_hero.dart';

/// Swipeable photo gallery hero header for `ListingDetailScreen` powered by
/// [pageIndexNotifier] so swiping images never rebuilds the surrounding body.
class StayDetailGallery extends StatelessWidget {
  /// Creates a [StayDetailGallery].
  const StayDetailGallery({
    required this.photoUrls,
    required this.pageController,
    required this.pageIndexNotifier,
    required this.height,
    this.heroTag,
    super.key,
  });

  /// Ordered gallery photo URLs extracted from room photos and card preview.
  final List<String> photoUrls;

  /// Controller backing the horizontal [PageView].
  final PageController pageController;

  /// Lightweight index state updated on `onPageChanged`.
  final ValueNotifier<int> pageIndexNotifier;

  /// Adaptive hero height calculated from viewport size & short-height guards.
  final double height;

  /// Optional [Hero] tag matching the originating card cover photo.
  final String? heroTag;

  Widget _wrapHero(Widget child) => StayPhotoHero(
        heroTag: heroTag,
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final BorderRadius topRounded = context.isCompactLayout
        ? BorderRadius.zero
        : const BorderRadius.vertical(
            top: Radius.circular(AppConstants.cardRadius),
          );

    if (photoUrls.isEmpty) {
      return ClipRRect(
        borderRadius: topRounded,
        child: _wrapHero(
          AppNetworkImage(
            url: '',
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            errorIconSize: 48,
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: topRounded,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            _buildPager(context),
            _buildBottomScrim(context.glassTheme),
            if (photoUrls.length > 1) _buildDotIndicator(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPager(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    return PageView.builder(
      controller: pageController,
      itemCount: photoUrls.length,
      onPageChanged: (int idx) => pageIndexNotifier.value = idx,
      itemBuilder: (BuildContext context, int index) {
        final Widget image = GestureDetector(
          onTap: () => AppImageViewer.show(
            context,
            imageUrls: photoUrls,
            initialIndex: index,
            counterLabelBuilder: l10n.detailPhotoCounter,
          ),
          child: AppNetworkImage(
            url: photoUrls[index],
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            errorIconSize: 48,
          ),
        );
        return index == 0 ? _wrapHero(image) : image;
      },
    );
  }

  Widget _buildBottomScrim(AppGlassTheme glass) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: 68,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: glass.photoScrim),
        ),
      ),
    );
  }

  Widget _buildDotIndicator(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Positioned(
      left: AppConstants.sectionSpacing,
      right: AppConstants.sectionSpacing,
      bottom: AppConstants.sectionSpacing,
      child: Center(
        child: ValueListenableBuilder<int>(
          valueListenable: pageIndexNotifier,
          builder: (BuildContext context, int currentIndex, Widget? _) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: scheme.inverseSurface.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List<Widget>.generate(
                    photoUrls.length,
                    (int index) => _buildDot(
                      scheme,
                      index: index,
                      isActive: index == currentIndex,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDot(
    ColorScheme scheme, {
    required int index,
    required bool isActive,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 3),
        width: isActive ? 20 : 8,
        height: 8,
        decoration: BoxDecoration(
          color: isActive
              ? scheme.primaryFixed
              : Colors.white.withValues(alpha: 0.70),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
