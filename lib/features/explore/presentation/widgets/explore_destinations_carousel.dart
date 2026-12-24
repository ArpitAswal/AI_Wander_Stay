import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_network_image.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';

/// Horizontal carousel of Booking.com popular destination cards.
///
/// Highlights the active destination and invokes [onDestinationTap] so tapping
/// either switches Explore's active city or opens Search filtered to it.
class ExploreDestinationsCarousel extends StatelessWidget {
  /// Creates an [ExploreDestinationsCarousel].
  const ExploreDestinationsCarousel({
    required this.destinations,
    required this.activeDestination,
    required this.onDestinationTap,
    this.onLocationTap,
    this.horizontalPadding = AppConstants.sectionSpacing,
    super.key,
  });

  /// Loaded popular destination items.
  final List<DestinationItem> destinations;

  /// Currently selected destination (highlighted with primary outline).
  final DestinationItem? activeDestination;

  /// Called when the user taps a destination card.
  final ValueChanged<DestinationItem> onDestinationTap;

  /// Called when the user taps the compact map-pin icon (`latitude` / `longitude`).
  final ValueChanged<DestinationItem>? onLocationTap;

  /// Horizontal inset aligned with phone or tablet section margins.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final bool isTablet = !context.isCompactLayout;
    final double cardWidth = isTablet ? 210.0 : 168.0;
    final double photoHeight =
        isTablet ? 124.0 : ExploreDestinationCard.defaultPhotoHeight;

    return SizedBox(
      height: ExploreDestinationCard.calculateCardHeight(
        context,
        photoHeight: photoHeight,
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        itemCount: destinations.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (BuildContext context, int index) {
          final DestinationItem item = destinations[index];
          final bool isSelected = activeDestination?.destId == item.destId;
          final ValueChanged<DestinationItem>? locationHandler = onLocationTap;
          return ExploreDestinationCard(
            width: cardWidth,
            photoHeight: photoHeight,
            item: item,
            isSelected: isSelected,
            onTap: () => onDestinationTap(item),
            onLocationTap:
                locationHandler != null ? () => locationHandler(item) : null,
          );
        },
      ),
    );
  }
}

/// Adaptive grid of Booking.com popular destination cards for tablet+ screens.
class ExploreDestinationsGrid extends StatelessWidget {
  /// Creates an [ExploreDestinationsGrid].
  const ExploreDestinationsGrid({
    required this.destinations,
    required this.activeDestination,
    required this.onDestinationTap,
    this.onLocationTap,
    this.maxCrossAxisExtent = defaultMaxCrossAxisExtent,
    this.photoHeight = defaultTabletPhotoHeight,
    this.horizontalPadding = AppConstants.pagePadding,
    super.key,
  });

  /// Default max card width (`350dp`) producing 2 columns on Medium portrait
  /// tablets and 3 columns on Expanded `1024px+` landscape tablets.
  static const double defaultMaxCrossAxisExtent = 350.0;

  /// Cover photo height (`124dp`) for wider tablet destination cards.
  static const double defaultTabletPhotoHeight = 124.0;

  /// Loaded popular destination items.
  final List<DestinationItem> destinations;

  /// Currently selected destination.
  final DestinationItem? activeDestination;

  /// Called when the user taps a destination card.
  final ValueChanged<DestinationItem> onDestinationTap;

  /// Called when the user taps the compact map-pin icon (`latitude` / `longitude`).
  final ValueChanged<DestinationItem>? onLocationTap;

  /// Maximum tile width driving dynamic responsive column counts.
  final double maxCrossAxisExtent;

  /// Cover photo height passed to each [ExploreDestinationCard].
  final double photoHeight;

  /// Outer horizontal padding matching surrounding Explore tablet sections.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final ValueChanged<DestinationItem>? locationHandler = onLocationTap;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: destinations.length,
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: maxCrossAxisExtent,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: ExploreDestinationCard.calculateCardHeight(
            context,
            photoHeight: photoHeight,
          ),
        ),
        itemBuilder: (BuildContext context, int index) {
          final DestinationItem item = destinations[index];
          final bool isSelected = activeDestination?.destId == item.destId;
          return ExploreDestinationCard(
            item: item,
            photoHeight: photoHeight,
            isSelected: isSelected,
            onTap: () => onDestinationTap(item),
            onLocationTap:
                locationHandler != null ? () => locationHandler(item) : null,
          );
        },
      ),
    );
  }
}

/// Reusable Booking.com destination card shared by `ExploreDestinationsCarousel`
/// and `ExploreDestinationsScreen`.
class ExploreDestinationCard extends StatelessWidget {
  /// Creates an [ExploreDestinationCard].
  const ExploreDestinationCard({
    required this.item,
    required this.onTap,
    this.isSelected = false,
    this.onLocationTap,
    this.width,
    this.photoHeight = defaultPhotoHeight,
    super.key,
  });

  /// Default cover photo height (`108dp`) used in carousels and compact lists.
  static const double defaultPhotoHeight = 108.0;

  /// Calculates overflow-free destination card height across text scales and
  /// active locale line height (`1.4` Hindi / `1.3` Latin).
  static double calculateCardHeight(
    BuildContext context, {
    double photoHeight = defaultPhotoHeight,
  }) {
    final TextTheme textTheme = context.textTheme;
    final double scale = MediaQuery.textScalerOf(context).scale(1.0);
    final String lang = Localizations.localeOf(context).languageCode;
    final double lineHeight = lang == 'hi' ? 1.4 : 1.3;

    final double titleHeight =
        (textTheme.titleSmall?.fontSize ?? 14.0) * lineHeight * scale;
    final double countryHeight =
        (textTheme.bodySmall?.fontSize ?? 12.0) * lineHeight * scale;
    final double footerHeight =
        ((textTheme.labelSmall?.fontSize ?? 11.0) * lineHeight * scale)
            .clamp(20.0, double.infinity);

    return photoHeight +
        20.0 + // 10dp top + 10dp bottom inner padding
        titleHeight +
        2.0 +
        countryHeight +
        4.0 +
        footerHeight +
        6.0; // border + rounding margin
  }

  /// Destination metadata to display.
  final DestinationItem item;

  /// Whether this destination is currently active in Explore.
  final bool isSelected;

  /// Called when the user taps the card.
  final VoidCallback onTap;

  /// Optional map-pin callback when coordinates are available.
  final VoidCallback? onLocationTap;

  /// Optional explicit card width for horizontal carousels (`null` in grids).
  final double? width;

  /// Cover photo height (`defaultPhotoHeight` on phones, `124dp` on tablets).
  final double photoHeight;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final String? photoUrl = item.imageUrl;

    return SizedBox(
      width: width,
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          side: BorderSide(
            color: scheme.outlineVariant,
            width: AppConstants.defaultBorderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppNetworkImage(
                url: photoUrl ?? '',
                height: photoHeight,
                width: double.infinity,
                fit: BoxFit.cover,
                errorIconSize: 32,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.country,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (item.hotelsCount > 0 ||
                          (item.latitude != null &&
                              item.longitude != null)) ...<Widget>[
                        const SizedBox(height: 4),
                        Row(
                          children: <Widget>[
                            if (item.hotelsCount > 0)
                              Expanded(
                                child: Text(
                                  l10n.exploreDestinationsCount(
                                    item.hotelsCount,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            else
                              const Spacer(),
                            if (item.latitude != null && item.longitude != null)
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: onLocationTap,
                                child: Padding(
                                  padding: const EdgeInsets.all(2),
                                  child: Icon(
                                    Icons.location_on_outlined,
                                    size: 16,
                                    color: scheme.primary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
