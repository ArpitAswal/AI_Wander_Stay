import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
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

  @override
  Widget build(BuildContext context) {
    final double scale =
        MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.45);

    return SizedBox(
      height: 194.0 * scale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.sectionSpacing,
        ),
        itemCount: destinations.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (BuildContext context, int index) {
          final DestinationItem item = destinations[index];
          final bool isSelected = activeDestination?.destId == item.destId;
          final ValueChanged<DestinationItem>? locationHandler = onLocationTap;
          return _DestinationCard(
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

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({
    required this.item,
    required this.isSelected,
    required this.onTap,
    this.onLocationTap,
  });

  final DestinationItem item;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLocationTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final String? photoUrl = item.imageUrl;

    return SizedBox(
      width: 168,
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          side: BorderSide(
            color: isSelected ? scheme.primary : scheme.outlineVariant,
            width: isSelected
                ? AppConstants.focusedBorderWidth
                : AppConstants.defaultBorderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                height: 108,
                width: double.infinity,
                child: photoUrl != null && photoUrl.isNotEmpty
                    ? Image.network(
                        photoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _DestinationPlaceholder(
                          scheme: scheme,
                        ),
                      )
                    : _DestinationPlaceholder(scheme: scheme),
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

class _DestinationPlaceholder extends StatelessWidget {
  const _DestinationPlaceholder({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: scheme.secondaryContainer,
      child: Center(
        child: Icon(
          Icons.location_city_rounded,
          color: scheme.onSecondaryContainer,
          size: 32,
        ),
      ),
    );
  }
}
