import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Sort option returned by Booking.com `/api/v1/hotels/getSortBy`.
final class ExploreSortOption extends Equatable {
  /// Creates an [ExploreSortOption].
  const ExploreSortOption({
    required this.id,
    required this.title,
  });

  /// API `sort_by` parameter value (e.g. `popularity`, `price`, `class_descending`).
  final String id;

  /// Human-readable sort label.
  final String title;

  @override
  List<Object?> get props => <Object?>[id, title];
}

/// Budget metadata parsed from `/api/v1/hotels/getFilter` (`field == 'price'`).
final class ExploreSearchFiltersMeta extends Equatable {
  /// Creates an [ExploreSearchFiltersMeta].
  const ExploreSearchFiltersMeta({
    required this.minPrice,
    required this.maxPrice,
    required this.currencyCode,
    this.totalAvailable = 0,
  });

  /// Sensible fallback metadata before `getFilter` completes.
  static const ExploreSearchFiltersMeta empty = ExploreSearchFiltersMeta(
    minPrice: 0,
    maxPrice: 1000,
    currencyCode: 'USD',
  );

  /// Minimum budget slider bound.
  final double minPrice;

  /// Maximum budget slider bound.
  final double maxPrice;

  /// Currency reported by `getFilter` `price` slider.
  final String currencyCode;

  /// Total available results reported by `getFilter`.
  final int totalAvailable;

  @override
  List<Object?> get props => <Object?>[
        minPrice,
        maxPrice,
        currencyCode,
        totalAvailable,
      ];
}

/// Active user-selected filters inside `ExploreSearchScreen`.
final class ExploreSearchFilters extends Equatable {
  /// Creates an [ExploreSearchFilters].
  const ExploreSearchFilters({
    this.roomQty = 1,
    this.adults = 1,
    this.minPrice,
    this.maxPrice,
  });

  /// Requested room quantity (`room_qty`, optional in API, defaults to `1`).
  final int roomQty;

  /// Requested adult guests (`adults`, optional in API, defaults to `1`).
  final int adults;

  /// Optional minimum price selected by the user.
  final double? minPrice;

  /// Optional maximum price selected by the user.
  final double? maxPrice;

  /// Number of non-default filters currently active (drives Filter badge).
  int get activeFilterCount {
    int count = 0;
    if (roomQty > 1) count++;
    if (adults > 1) count++;
    if (minPrice != null || maxPrice != null) count++;
    return count;
  }

  /// `true` when any filter differs from defaults.
  bool get hasActiveFilters => activeFilterCount > 0;

  /// Returns an updated copy of these filters.
  ExploreSearchFilters copyWith({
    int? roomQty,
    int? adults,
    double? minPrice,
    double? maxPrice,
    bool clearPriceRange = false,
  }) {
    return ExploreSearchFilters(
      roomQty: roomQty ?? this.roomQty,
      adults: adults ?? this.adults,
      minPrice: clearPriceRange ? null : (minPrice ?? this.minPrice),
      maxPrice: clearPriceRange ? null : (maxPrice ?? this.maxPrice),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        roomQty,
        adults,
        minPrice,
        maxPrice,
      ];
}

/// Paginated search result slice returned by `ExploreRepository.searchStays`.
final class ExploreSearchResultPage extends Equatable {
  /// Creates an [ExploreSearchResultPage].
  const ExploreSearchResultPage({
    required this.items,
    required this.totalCount,
    required this.pageNumber,
    required this.hasMore,
    required this.isFromCache,
    this.cachedAt,
  });

  /// Stay items in this page.
  final List<StayListing> items;

  /// Total matching items available across pages (or locally filtered total).
  final int totalCount;

  /// 1-based page number returned.
  final int pageNumber;

  /// `true` when more items can be loaded via pagination.
  final bool hasMore;

  /// `true` when served from local JSON cache.
  final bool isFromCache;

  /// Optional timestamp of the cached response.
  final DateTime? cachedAt;

  @override
  List<Object?> get props => <Object?>[
        items,
        totalCount,
        pageNumber,
        hasMore,
        isFromCache,
        cachedAt,
      ];
}

/// Sorts [items] in-memory by [sortById] for Explore sections and single-page
/// search results without spending API quota.
List<StayListing> sortStaysLocally(
  List<StayListing> items,
  String? sortById,
) {
  if (sortById == null || sortById.isEmpty) return items;
  final List<StayListing> copy = List<StayListing>.of(items);
  switch (sortById) {
    case 'price':
      copy.sort(
        (StayListing a, StayListing b) =>
            a.nightlyPrice.compareTo(b.nightlyPrice),
      );
    case 'price_desc':
      copy.sort(
        (StayListing a, StayListing b) =>
            b.nightlyPrice.compareTo(a.nightlyPrice),
      );
    case 'bayesian_review_score':
      copy.sort((StayListing a, StayListing b) {
        final int byScore = b.rawReviewScore.compareTo(a.rawReviewScore);
        return byScore != 0 ? byScore : b.reviewCount.compareTo(a.reviewCount);
      });
    case 'class_descending':
      copy.sort((StayListing a, StayListing b) {
        final int byScore = b.rawReviewScore.compareTo(a.rawReviewScore);
        return byScore != 0
            ? byScore
            : b.propertyClass.compareTo(a.propertyClass);
      });
    case 'class_ascending':
      copy.sort((StayListing a, StayListing b) {
        final int byScore = a.rawReviewScore.compareTo(b.rawReviewScore);
        return byScore != 0
            ? byScore
            : a.propertyClass.compareTo(b.propertyClass);
      });
    case 'popularity':
      copy.sort(
        (StayListing a, StayListing b) =>
            b.reviewCount.compareTo(a.reviewCount),
      );
    default:
      break;
  }
  return List<StayListing>.unmodifiable(copy);
}
