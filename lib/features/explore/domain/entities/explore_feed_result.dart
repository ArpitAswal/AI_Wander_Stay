import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/features/explore/domain/entities/destination_item.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';

/// Wraps a section response alongside cache provenance metadata so UI can show
/// `"Showing saved results"` whenever [isFromCache] is `true`.
final class ExploreFeedResult<T> extends Equatable {
  /// Creates an [ExploreFeedResult].
  const ExploreFeedResult({
    required this.items,
    required this.isFromCache,
    this.cachedAt,
    this.totalCount,
    this.pageNumber = 1,
    this.hasMore = false,
  });

  /// Loaded items for the section.
  final List<T> items;

  /// `true` when served from local JSON cache (`useCache == true`), `false`
  /// when freshly fetched from Booking.com RapidAPI.
  final bool isFromCache;

  /// Timestamp when the cached response was stored locally.
  final DateTime? cachedAt;

  /// Optional total matching item count reported by the API (`meta`).
  final int? totalCount;

  /// 1-based page number of this slice.
  final int pageNumber;

  /// `true` when additional pages exist beyond [pageNumber].
  final bool hasMore;

  @override
  List<Object?> get props => <Object?>[
        items,
        isFromCache,
        cachedAt,
        totalCount,
        pageNumber,
        hasMore,
      ];
}

/// Property-type filter chip metadata derived dynamically from `getFilter` (`ht_id`)
/// or mapped locally to Booking.com `property_type::` IDs.
final class ExploreFilterCategory extends Equatable {
  /// Creates an [ExploreFilterCategory].
  const ExploreFilterCategory({
    required this.category,
    required this.apiCount,
    this.apiTitle,
  });

  /// Mapped WanderStay category enum.
  final StayCategory category;

  /// Available property count reported by `getFilter`.
  final int apiCount;

  /// Raw API title returned by `getFilter` (optional diagnostic reference).
  final String? apiTitle;

  @override
  List<Object?> get props => <Object?>[category, apiCount, apiTitle];
}

/// Route payload passed via `AppNavigationOptions` when opening `/explore/search`.
final class ExploreSearchArgs extends Equatable {
  /// Creates an [ExploreSearchArgs].
  const ExploreSearchArgs({
    this.destination,
    this.category = StayCategory.all,
    this.arrivalDate,
    this.departureDate,
    this.sectionTitle,
  });

  /// Optional preselected destination.
  final DestinationItem? destination;

  /// Selected property-type chip filter.
  final StayCategory category;

  /// Selected check-in date.
  final DateTime? arrivalDate;

  /// Selected check-out date.
  final DateTime? departureDate;

  /// Optional heading context (`Featured stays`, `Top rated`, etc.).
  final String? sectionTitle;

  @override
  List<Object?> get props => <Object?>[
        destination,
        category,
        arrivalDate,
        departureDate,
        sectionTitle,
      ];
}

/// Route payload passed via `AppNavigationOptions` when opening `/explore/listing/:id`.
final class ListingDetailArgs extends Equatable {
  /// Creates a [ListingDetailArgs].
  const ListingDetailArgs({
    required this.stayId,
    this.listing,
    this.arrivalDate,
    this.departureDate,
    this.adults = 1,
    this.roomQty = 1,
    this.heroTag,
  });

  /// Stay/hotel identifier matching `:id` path parameter.
  final String stayId;

  /// Optional already-loaded [StayListing] preview carried from Explore/Saved.
  final StayListing? listing;

  /// Check-in date selected on Explore/Search passed to `getHotelDetails`.
  final DateTime? arrivalDate;

  /// Check-out date selected on Explore/Search passed to `getHotelDetails`.
  final DateTime? departureDate;

  /// Optional adult guest count passed to `getHotelDetails` (defaults to `1`).
  final int adults;

  /// Optional room quantity passed to `getHotelDetails` (defaults to `1`).
  final int roomQty;

  /// Scoped [Hero] tag matching the tapped card's cover image.
  final String? heroTag;

  @override
  List<Object?> get props => <Object?>[
        stayId,
        listing,
        arrivalDate,
        departureDate,
        adults,
        roomQty,
        heroTag,
      ];
}

/// Optional route payload passing the active `ExploreBloc` reference to
/// `/explore/section/:key` or `/explore/destinations` without copying item lists.
///
/// Remains `null` on cold starts or deep links, allowing those screens to resolve
/// a fresh `ExploreBloc` from `Injection` and load the target section once.
final class ExploreRouteBlocArgs {
  /// Creates an [ExploreRouteBlocArgs].
  const ExploreRouteBlocArgs({this.exploreBloc});

  /// Shared `ExploreBloc` instance from `ExploreScreen` (typed as `Object?`
  /// to keep domain entities free of `flutter_bloc` imports).
  final Object? exploreBloc;
}
