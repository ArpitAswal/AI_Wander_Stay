import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';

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

  static int _parseInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw.trim()) ?? 0;
    return 0;
  }
}
