import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';

/// Horizontal Material 3 property-type filter chip strip backed by Booking.com
/// `getFilter` (`ht_id`) categories (`All`, `Hotels`, `Villas`, `Apartments`, etc.).
class ExploreCategoryChips extends StatelessWidget {
  /// Creates an [ExploreCategoryChips] bar.
  const ExploreCategoryChips({
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppConstants.sectionSpacing,
    ),
    super.key,
  });

  /// Categories returned dynamically from `getFilter` or default fallback.
  final List<ExploreFilterCategory> categories;

  /// Currently active [StayCategory].
  final StayCategory selectedCategory;

  /// Invoked when the user selects a property-type chip.
  final ValueChanged<StayCategory> onCategorySelected;

  /// Outer horizontal padding around the scrollable chip strip.
  final EdgeInsetsGeometry padding;

  IconData _iconForCategory(StayCategory category) {
    return switch (category) {
      StayCategory.all => Icons.explore_outlined,
      StayCategory.hotels => Icons.hotel_outlined,
      StayCategory.villas => Icons.villa_outlined,
      StayCategory.apartments => Icons.apartment_outlined,
      StayCategory.resorts => Icons.beach_access_outlined,
      StayCategory.holidayHomes => Icons.holiday_village_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final double scale =
        MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.5);

    return SizedBox(
      height: 46.0 * scale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        shrinkWrap: true,
        padding: padding,
        itemCount: categories.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: AppConstants.itemSpacing),
        itemBuilder: (BuildContext context, int index) {
          final ExploreFilterCategory entry = categories[index];
          final bool selected = entry.category == selectedCategory;
          final String label =
              AppLocalization.resolveStayCategory(l10n, entry.category);

          return FilterChip(
            selected: selected,
            showCheckmark: false,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  _iconForCategory(entry.category),
                  size: 16,
                  color:
                      selected ? scheme.onSecondaryContainer : scheme.primary,
                ),
                const SizedBox(width: 6),
                Text(label),
              ],
            ),
            onSelected: (_) => onCategorySelected(entry.category),
          );
        },
      ),
    );
  }
}
