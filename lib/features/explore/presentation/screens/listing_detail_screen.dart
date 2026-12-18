import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Phase 6 stay listing detail placeholder pushed over `rootNavigatorKey` when
/// tapping any property card on Explore.
class ListingDetailScreen extends StatelessWidget {
  /// Creates a [ListingDetailScreen] identified by [stayId] and optional preview [listing].
  const ListingDetailScreen({
    required this.stayId,
    this.listing,
    super.key,
  });

  /// Stay/hotel ID decoded from `/explore/listing/:id`.
  final String stayId;

  /// Optional already-fetched listing snapshot passed via route payload.
  final StayListing? listing;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final StayListing? item = listing;

    return Scaffold(
      appBar: AppBar(
        title: Text(item?.name ?? l10n.listingDetailStubTitle),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.pagePadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.hotel_rounded,
                    size: 32,
                    color: scheme.onTertiaryContainer,
                  ),
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
                Text(
                  item?.name ?? l10n.listingDetailStubTitle,
                  style: textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                if (item != null) ...<Widget>[
                  const SizedBox(height: AppConstants.itemSpacing / 2),
                  Text(
                    item.locationLabel,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: AppConstants.sectionSpacing),
                Text(
                  l10n.listingDetailStubComingSoon,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
