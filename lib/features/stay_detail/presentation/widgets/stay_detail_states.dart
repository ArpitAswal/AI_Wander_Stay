import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_network_image.dart';
import 'package:wanderstay/core/shared_widgets/stay_photo_hero.dart';

/// Friendly unavailable view shown when `useCache == true` and the tapped
/// `hotel_id` does not exist in local/bundled `getHotelDetails.json` cache.
class StayDetailUnavailableView extends StatelessWidget {
  /// Creates a [StayDetailUnavailableView].
  const StayDetailUnavailableView({
    required this.onGoBack,
    this.stayName,
    super.key,
  });

  /// Optional stay name carried from the tapped card.
  final String? stayName;

  /// Navigates back to the previous list/search screen.
  final VoidCallback onGoBack;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final bool compact = context.isShortViewport;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.pagePadding),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: compact ? 56 : 72,
                height: compact ? 56 : 72,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.hotel_class_outlined,
                  size: compact ? 28 : 34,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: AppConstants.sectionSpacing),
              Text(
                stayName ?? l10n.detailNotAvailableTitle,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppConstants.itemSpacing),
              Text(
                l10n.detailNotAvailableBody,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppConstants.pagePadding),
              context.themedElevatedButton(
                label: l10n.detailGoBack,
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: onGoBack,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Loading skeleton shown while `StayDetailBloc` resolves `getHotelDetails`.
class StayDetailLoadingShimmer extends StatelessWidget {
  /// Creates a [StayDetailLoadingShimmer].
  const StayDetailLoadingShimmer({
    required this.heroHeight,
    this.heroTag,
    this.previewPhotoUrl,
    this.includeHero = true,
    super.key,
  });

  /// Adaptive hero height matching `StayDetailGallery`.
  final double heroHeight;

  /// Optional [Hero] tag matching the originating card cover photo.
  final String? heroTag;

  /// Optional cover photo URL carried from the tapped card preview.
  final String? previewPhotoUrl;

  /// Set to `false` when `ListingDetailScreen` already keeps `StayDetailGallery`
  /// persistently mounted above this body skeleton.
  final bool includeHero;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final Widget bodySkeleton = Padding(
      padding: const EdgeInsets.all(AppConstants.sectionSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _skeletonBox(
            height: 24,
            width: 240,
            color: scheme.surfaceContainerHighest,
            radius: 8,
          ),
          const SizedBox(height: 12),
          _skeletonBox(
            height: 16,
            width: 180,
            color: scheme.surfaceContainerHigh,
            radius: 8,
          ),
          const SizedBox(height: 24),
          _skeletonBox(
            height: 120,
            width: double.infinity,
            color: scheme.surfaceContainerLow,
            radius: AppConstants.cardRadius,
          ),
        ],
      ),
    );

    if (!includeHero) return bodySkeleton;

    final Widget heroBox = StayPhotoHero(
      heroTag: heroTag,
      child: AppNetworkImage(
        url: previewPhotoUrl ?? '',
        height: heroHeight,
        width: double.infinity,
        fit: BoxFit.cover,
        borderRadius: context.isCompactLayout
            ? BorderRadius.zero
            : const BorderRadius.vertical(
                top: Radius.circular(AppConstants.cardRadius),
              ),
        errorIconSize: 48,
      ),
    );

    return ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[heroBox, bodySkeleton],
    );
  }

  static Widget _skeletonBox({
    required double height,
    required double width,
    required Color color,
    required double radius,
  }) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
