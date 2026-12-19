import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_search_models.dart';

/// Parses `/api/v1/hotels/getFilter` (`rapidAPIJson/getFilter.json`) `ht_id`
/// property-type options into supported [ExploreFilterCategory] entries.
abstract final class FilterCategoryMapper {
  /// Extracts supported [StayCategory] chips from a raw `getFilter` response
  /// body (`data.filters` where `field == 'ht_id'`), keeping `StayCategory.all`
  /// always available at the front.
  static List<ExploreFilterCategory> parsePropertyCategories(
    Map<String, dynamic> json,
  ) {
    final List<ExploreFilterCategory> resolved = <ExploreFilterCategory>[];
    final Set<StayCategory> seen = <StayCategory>{};

    final Object? data = json['data'];
    if (data is Map<String, dynamic>) {
      final Object? filters = data['filters'];
      if (filters is List<dynamic>) {
        for (final Object? entry in filters) {
          if (entry is! Map<String, dynamic>) continue;
          if (entry['field'] != 'ht_id') continue;
          final Object? options = entry['options'];
          if (options is! List<dynamic>) continue;

          for (final Object? option in options) {
            if (option is! Map<String, dynamic>) continue;
            final String? genericId = option['genericId'] as String?;
            final StayCategory? mapped = StayCategory.fromGenericId(genericId);
            if (mapped == null || seen.contains(mapped)) continue;

            seen.add(mapped);
            final int count = _parseInt(
              option['countNotAutoextended'] ?? option['count'],
            );
            resolved.add(
              ExploreFilterCategory(
                category: mapped,
                apiCount: count,
                apiTitle: option['title'] as String?,
              ),
            );
          }
        }
      }
    }

    // Preserve a predictable order (`All` first, followed by supported API types
    // or fallback order when API omits a count).
    final List<ExploreFilterCategory> ordered = <ExploreFilterCategory>[
      const ExploreFilterCategory(category: StayCategory.all, apiCount: 0),
    ];
    for (final StayCategory cat in StayCategory.values) {
      if (cat == StayCategory.all) continue;
      final ExploreFilterCategory? found =
          resolved.cast<ExploreFilterCategory?>().firstWhere(
                (ExploreFilterCategory? item) => item?.category == cat,
                orElse: () => null,
              );
      if (found != null) {
        ordered.add(found);
      }
    }

    if (ordered.length == 1) {
      // Fallback to standard Booking.com categories if getFilter omitted ht_id.
      return const <ExploreFilterCategory>[
        ExploreFilterCategory(category: StayCategory.all, apiCount: 0),
        ExploreFilterCategory(category: StayCategory.hotels, apiCount: 0),
        ExploreFilterCategory(category: StayCategory.villas, apiCount: 0),
        ExploreFilterCategory(category: StayCategory.apartments, apiCount: 0),
        ExploreFilterCategory(category: StayCategory.resorts, apiCount: 0),
        ExploreFilterCategory(
          category: StayCategory.holidayHomes,
          apiCount: 0,
        ),
      ];
    }

    return ordered;
  }

  /// Extracts budget bounds (`price`) and total available count from `getFilter`.
  static ExploreSearchFiltersMeta parseSearchFilters(
    Map<String, dynamic> json,
  ) {
    double minPrice = 0;
    double maxPrice = 1000;
    String currency = 'USD';
    int totalAvailable = 0;

    final Object? data = json['data'];
    if (data is Map<String, dynamic>) {
      final Object? availability = data['availabilityInfo'];
      if (availability is Map<String, dynamic>) {
        totalAvailable = _parseInt(
          availability['totalAvailableNotAutoextended'],
        );
      }
      if (totalAvailable == 0 && data['pagination'] is Map<String, dynamic>) {
        totalAvailable = _parseInt(
          (data['pagination'] as Map<String, dynamic>)['nbResultsTotal'],
        );
      }

      final Object? filters = data['filters'];
      if (filters is List<dynamic>) {
        for (final Object? entry in filters) {
          if (entry is! Map<String, dynamic>) continue;
          if ('${entry['field'] ?? ''}'.trim() != 'price') continue;
          final double? rawMin = _parseDouble(entry['min']);
          final double? rawMax = _parseDouble(entry['max']);
          if (rawMin != null && rawMax != null && rawMax > rawMin) {
            minPrice = rawMin;
            maxPrice = rawMax;
          }
          final String rawCurr = '${entry['currency'] ?? ''}'.trim();
          if (rawCurr.isNotEmpty) currency = rawCurr;
        }
      }
    }

    return ExploreSearchFiltersMeta(
      minPrice: minPrice,
      maxPrice: maxPrice,
      currencyCode: currency,
      totalAvailable: totalAvailable,
    );
  }

  static const Map<String, String> _allowedSortTitles = <String, String>{
    'popularity': 'Popularity',
    'class_descending': 'Rating (High to Low)',
    'class_ascending': 'Rating (Low to High)',
    'price': 'Price (Low to High)',
  };

  /// Parses `/api/v1/hotels/getSortBy` (`data[]`) into the supported
  /// [ExploreSortOption]s (`Popularity`, `Rating (High to Low)`,
  /// `Rating (Low to High)`, `Price (Low to High)`, `Price (High to Low)`).
  static List<ExploreSortOption> parseSortOptions(Map<String, dynamic> json) {
    final Object? rawData = json['data'];
    if (rawData is! List<dynamic>) return const <ExploreSortOption>[];
    final List<ExploreSortOption> options = <ExploreSortOption>[];
    for (final Object? entry in rawData) {
      if (entry is! Map<String, dynamic>) continue;
      final String id = '${entry['id'] ?? ''}'.trim();
      final String? normalizedTitle = _allowedSortTitles[id];
      if (normalizedTitle != null) {
        options.add(ExploreSortOption(id: id, title: normalizedTitle));
        if (id == 'price') {
          options.add(
            const ExploreSortOption(
              id: 'price_desc',
              title: 'Price (High to Low)',
            ),
          );
        }
      }
    }
    return List<ExploreSortOption>.unmodifiable(options);
  }

  static double? _parseDouble(Object? raw) {
    if (raw is double) return raw;
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw.trim());
    return null;
  }

  static int _parseInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw.trim()) ?? 0;
    return 0;
  }
}
