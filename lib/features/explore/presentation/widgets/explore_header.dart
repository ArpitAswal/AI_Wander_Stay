import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/extensions/app_glass_theme.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/services/location_service.dart';

/// Top greeting banner displaying personalized user name (or guest tagline)
/// and equal-sized `Current city` and `Use my location` control pills.
class ExploreGreetingBanner extends StatelessWidget {
  /// Creates an [ExploreGreetingBanner].
  const ExploreGreetingBanner({
    required this.firstName,
    required this.resolvedLocation,
    required this.activeCityName,
    required this.nights,
    required this.isResolvingLocation,
    required this.onRequestLocation,
    required this.onCalendarTap,
    this.onDefaultCityTap,
    super.key,
  });

  /// Signed-in user's first name, or `null` for guest sessions.
  final String? firstName;

  /// Latest native OS location resolution state (or `India` / `Mumbai` default).
  final ResolvedLocation? resolvedLocation;

  /// Currently selected destination city displayed when browsing stays.
  final String activeCityName;

  /// Active night count for the header date-range picker pill.
  final int nights;

  /// `true` while OS location permission/geocoding is actively running.
  final bool isResolvingLocation;

  /// Requests native OS location permission (`ExploreLocationPermissionRequested`).
  final VoidCallback onRequestLocation;

  /// Opens Material 3 [showDateRangePicker] cleanly from the top header.
  final VoidCallback onCalendarTap;

  /// Reloads/switches Explore stays for the default city (`Mumbai, India`).
  final VoidCallback? onDefaultCityTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final ResolvedLocation? loc = resolvedLocation;
    final bool isUsingDevice = loc?.isFromDevice ?? false;
    final String city = isUsingDevice
        ? (loc?.city ?? activeCityName)
        : (activeCityName.trim().isNotEmpty
            ? activeCityName
            : (loc?.city ?? l10n.exploreGreetingGuest));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          firstName != null && firstName!.trim().isNotEmpty
              ? l10n.exploreGreetingNamed(firstName!.trim())
              : l10n.exploreGreetingGuest,
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppConstants.itemSpacing / 2),
        Text(
          l10n.exploreSubtitle,
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppConstants.itemSpacing),
        Wrap(
          spacing: AppConstants.itemSpacing,
          runSpacing: AppConstants.itemSpacing,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            _StatusBadge(
              label: isUsingDevice
                  ? l10n.exploreLocationUsingDevice(city)
                  : l10n.exploreLocationFallback(city),
              backgroundColor: scheme.secondaryContainer,
              foregroundColor: scheme.onSecondaryContainer,
              onTap: !isUsingDevice ? onDefaultCityTap : null,
            ),
            _StatusBadge(
              icon: Icons.gps_fixed_rounded,
              label: l10n.exploreLocationEnableAction,
              backgroundColor: isUsingDevice
                  ? scheme.primary.withValues(alpha: 0.08)
                  : scheme.surfaceContainerHigh,
              foregroundColor:
                  isUsingDevice ? scheme.primary : scheme.onSurfaceVariant,
              borderSide:
                  isUsingDevice ? BorderSide(color: scheme.primary) : null,
              onTap: isResolvingLocation ? null : onRequestLocation,
            ),
            Semantics(
              button: true,
              label: l10n.exploreSelectDatesSemantic,
              child: _StatusBadge(
                icon: Icons.calendar_month_outlined,
                label: l10n.exploreNightsLabel(nights),
                backgroundColor: scheme.surfaceContainerHigh,
                foregroundColor: scheme.primary,
                onTap: onCalendarTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
    this.borderSide,
    this.onTap,
  });

  final IconData? icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final BorderSide? borderSide;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(AppConstants.chipRadius);
    final IconData? leadingIcon = icon;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 36),
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: borderSide ?? BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (leadingIcon != null) ...<Widget>[
                  Icon(leadingIcon, size: 16, color: foregroundColor),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: foregroundColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pinned search pill delegate capped at `640.0dp` across tablets
/// and dynamically scaled for larger font accessibility settings.
class ExplorePinnedSearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  /// Creates an [ExplorePinnedSearchHeaderDelegate].
  ExplorePinnedSearchHeaderDelegate({
    required this.textScaleFactor,
    required this.onSearchTap,
    this.chips,
  });

  /// Active accessibility scale multiplier preventing tall font clipping.
  final double textScaleFactor;

  /// Navigates to Phase 5 Search stub.
  final VoidCallback onSearchTap;

  /// Optional category-chips strip pinned directly beneath the search pill.
  final Widget? chips;

  static const double _maxSearchPillWidth = 640.0;

  @override
  double get minExtent =>
      (72.0 * textScaleFactor.clamp(1.0, 1.45) + 12.0) +
      (chips == null ? 0.0 : 52.0 * textScaleFactor.clamp(1.0, 1.45));

  @override
  double get maxExtent => minExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final AppGlassTheme glass = context.glassTheme;

    return Container(
      color: scheme.surface.withValues(alpha: overlapsContent ? 0.94 : 1.0),
      padding: const EdgeInsets.symmetric(
        vertical: AppConstants.itemSpacing,
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.sectionSpacing,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxSearchPillWidth),
              child: Hero(
                tag: AppConstants.exploreSearchHeroTag,
                flightShuttleBuilder: (
                  BuildContext _,
                  Animation<double> __,
                  HeroFlightDirection ___,
                  BuildContext ____,
                  BuildContext toHeroContext,
                ) =>
                    Material(
                  type: MaterialType.transparency,
                  child: toHeroContext.widget,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: glass.blurSigma / 2,
                      sigmaY: glass.blurSigma / 2,
                    ),
                    child: Material(
                      color: scheme.surfaceContainerLowest,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                        side: BorderSide(color: scheme.outlineVariant),
                      ),
                      child: InkWell(
                        onTap: onSearchTap,
                        borderRadius: BorderRadius.circular(28),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.search_rounded,
                                color: scheme.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  l10n.exploreSearchWhereTo,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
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
              ),
            ),
          ),
          if (chips != null) ...<Widget>[
            const SizedBox(height: AppConstants.itemSpacing),
            chips!,
          ],
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant ExplorePinnedSearchHeaderDelegate oldDelegate) {
    return oldDelegate.textScaleFactor != textScaleFactor ||
        oldDelegate.chips != chips;
  }
}
