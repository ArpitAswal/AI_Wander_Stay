import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_quantity_stepper.dart';
import 'package:wanderstay/core/shared_widgets/app_section_header.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_action_bar.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_amenities_section.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_policies_card.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_room_card.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_status_tag.dart';

/// Adaptive property header, controls, amenities, rooms, and policies content
/// displayed inside `ListingDetailScreen`.
class StayDetailBodyContent extends StatelessWidget {
  /// Creates a [StayDetailBodyContent].
  const StayDetailBodyContent({
    required this.details,
    required this.onLocationTap,
    required this.onShareTap,
    required this.onCheckoutTap,
    this.favoriteTarget,
    this.savedStaysCubit,
    this.roomQty = 1,
    this.onRoomQtyChanged,
    this.isSaved = false,
    this.onWishlistTap,
    super.key,
  });

  /// Loaded hotel details.
  final StayDetails details;

  /// Optional stay snapshot powering scoped `SavedHeartScope` in the action bar.
  final StayListing? favoriteTarget;

  /// Optional explicit cubit override for isolated widget tests.
  final SavedStaysCubit? savedStaysCubit;

  /// Callback when the user taps the address/location row.
  final VoidCallback onLocationTap;

  /// Callback when the user taps the Share action.
  final VoidCallback onShareTap;

  /// Callback when the user taps the Checkout action.
  final VoidCallback onCheckoutTap;

  /// Selected room count (`1 .. details.availableRooms`).
  final int roomQty;

  /// Callback when the user increments or decrements [roomQty].
  final ValueChanged<int>? onRoomQtyChanged;

  /// Whether this stay is bookmarked in `SavedStaysCubit`.
  final bool isSaved;

  /// Optional wishlist toggle callback; when `null`, Wishlist button is omitted.
  final VoidCallback? onWishlistTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    // M3 Adaptive layout: use two-column master-detail split only at Expanded+
    // (>= 840dp) so Medium tablets (600-839dp) retain roomy single-column cards.
    final bool twoColumnDetails = context.usesMasterDetail;
    final double horizontalPadding = context.isCompactLayout
        ? AppConstants.sectionSpacing
        : AppConstants.pagePadding;

    final List<String> allPolicies = _collectPolicies();
    final Widget highlightsColumn = _buildHighlightsColumn(l10n, scheme);
    final Widget roomsAndPoliciesColumn = _buildRoomsAndPoliciesColumn(
      l10n,
      scheme,
      allPolicies,
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: AppConstants.sectionSpacing,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _buildStatusTags(l10n, scheme),
          const SizedBox(height: 10),
          Text(
            details.name,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (details.hasRating || details.reviewCount > 0) ...<Widget>[
            const SizedBox(height: 8),
            _buildRatingRow(l10n, scheme, textTheme),
          ],
          const SizedBox(height: 10),
          _buildAddressRow(l10n, scheme, textTheme),
          const SizedBox(height: AppConstants.sectionSpacing),
          if (twoColumnDetails)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(flex: 5, child: highlightsColumn),
                const SizedBox(width: AppConstants.pagePadding),
                Expanded(flex: 6, child: roomsAndPoliciesColumn),
              ],
            )
          else ...<Widget>[
            highlightsColumn,
            if (details.rooms.isNotEmpty || allPolicies.isNotEmpty)
              _sectionDivider(scheme),
            roomsAndPoliciesColumn,
          ],
          const SizedBox(height: AppConstants.sectionSpacing),
        ],
      ),
    );
  }

  List<String> _collectPolicies() {
    return <String>[
      ...details.rooms
          .map((StayRoomOption r) => r.cancellationDescription.trim())
          .where((String text) => text.isNotEmpty)
          .toSet(),
      ...details.importantInfo,
    ];
  }

  Widget _buildHighlightsColumn(AppLocalizations l10n, ColorScheme scheme) {
    final bool canSelectRooms = !details.isSoldOut &&
        details.availableRooms > 0 &&
        onRoomQtyChanged != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (canSelectRooms) ...<Widget>[
          AppQuantityStepper(
            label: l10n.detailRoomQuantity,
            value: roomQty,
            minValue: 1,
            maxValue: details.availableRooms,
            displayValue: l10n.detailRoomCountBadge(roomQty),
            onChanged: onRoomQtyChanged!,
          ),
          const SizedBox(height: AppConstants.sectionSpacing),
        ],
        StayDetailActionBar(
          favoriteTarget: favoriteTarget,
          savedStaysCubit: savedStaysCubit,
          isSaved: isSaved,
          onWishlistTap: onWishlistTap,
          onCheckoutTap: onCheckoutTap,
          onShareTap: onShareTap,
        ),
        if (details.amenities.isNotEmpty) ...<Widget>[
          _sectionDivider(scheme),
          StayDetailAmenitiesSection(amenities: details.amenities),
        ],
      ],
    );
  }

  Widget _buildRoomsAndPoliciesColumn(
    AppLocalizations l10n,
    ColorScheme scheme,
    List<String> allPolicies,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (details.rooms.isNotEmpty) ...<Widget>[
          AppSectionHeader(title: l10n.detailRoomOptionsTitle),
          const SizedBox(height: 12),
          for (int i = 0; i < details.rooms.length; i++)
            StayDetailRoomCard(
              room: details.rooms[i],
              isLast: i == details.rooms.length - 1,
            ),
        ],
        if (details.rooms.isNotEmpty && allPolicies.isNotEmpty)
          _sectionDivider(scheme),
        if (allPolicies.isNotEmpty) ...<Widget>[
          AppSectionHeader(title: l10n.detailPoliciesTitle),
          const SizedBox(height: 12),
          StayDetailPoliciesCard(policies: allPolicies),
        ],
      ],
    );
  }

  Widget _sectionDivider(ColorScheme scheme) {
    return Column(
      children: <Widget>[
        const SizedBox(height: AppConstants.sectionSpacing),
        Divider(
          height: AppConstants.dividerSpace,
          thickness: AppConstants.dividerThickness,
          color: scheme.outlineVariant,
        ),
        const SizedBox(height: AppConstants.sectionSpacing),
      ],
    );
  }

  Widget _buildStatusTags(AppLocalizations l10n, ColorScheme scheme) {
    final bool hasRoomsAvailable =
        !details.isSoldOut && details.availableRooms > 0;
    final ({String label, Color bg, Color fg, IconData icon}) availability =
        switch ((details.isSoldOut, details.availableRooms)) {
      (true, _) || (_, <= 0) => (
          label: l10n.detailAllRoomsBooked,
          bg: scheme.errorContainer,
          fg: scheme.onErrorContainer,
          icon: Icons.event_busy_outlined,
        ),
      (_, 1) => (
          label: l10n.detailLastRoomAvailable,
          bg: scheme.secondaryContainer,
          fg: scheme.onSecondaryContainer,
          icon: Icons.local_fire_department_outlined,
        ),
      (_, final int count) when count < 5 => (
          label: l10n.detailFewRoomsLeft(count),
          bg: scheme.secondaryContainer,
          fg: scheme.onSecondaryContainer,
          icon: Icons.local_fire_department_outlined,
        ),
      (_, final int count) => (
          label: l10n.detailRoomsLeft(count),
          bg: scheme.tertiaryContainer,
          fg: scheme.onTertiaryContainer,
          icon: Icons.check_circle_outline_rounded,
        ),
    };

    return Wrap(
      spacing: AppConstants.itemSpacing,
      runSpacing: AppConstants.itemSpacing,
      children: <Widget>[
        StayDetailStatusTag(
          label: availability.label,
          backgroundColor: availability.bg,
          foregroundColor: availability.fg,
          icon: availability.icon,
        ),
        if (details.isGeniusDeal)
          StayDetailStatusTag(
            label: l10n.detailGeniusDeal,
            backgroundColor: hasRoomsAvailable
                ? scheme.primaryContainer
                : scheme.surfaceContainerHigh,
            foregroundColor: hasRoomsAvailable
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
            icon: Icons.workspace_premium_outlined,
          ),
      ],
    );
  }

  Widget _buildRatingRow(
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        if (details.hasRating) ...<Widget>[
          const Icon(Icons.star_rounded, size: 18, color: Color(0xFFF59E0B)),
          Text(
            details.ratingOutOfFive.toStringAsFixed(1),
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          if (details.reviewCount > 0)
            Text(
              l10n.exploreReviewsCount(details.reviewCount),
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
        ] else ...<Widget>[
          Icon(
            Icons.rate_review_outlined,
            size: 18,
            color: scheme.onSurfaceVariant,
          ),
          Text(
            l10n.detailGuestReviewsCount(details.reviewCount),
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAddressRow(
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    return InkWell(
      onTap: onLocationTap,
      borderRadius: BorderRadius.circular(AppConstants.chipRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                Icons.location_on_outlined,
                size: 18,
                color: scheme.tertiary,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    details.fullAddress,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  if (details.distanceToCenterKm != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      l10n.detailDistanceFromCenter(
                        details.distanceToCenterKm!.toStringAsFixed(1),
                      ),
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
