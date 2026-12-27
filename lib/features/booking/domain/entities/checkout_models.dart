import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';

/// Identifies which screen launched Checkout so back stack & cart selection
/// behave consistently for both direct Stay Detail checkout and full Cart checkout.
enum CheckoutSource {
  /// Triggered from Stay Detail (`Checkout` action) for a single stay only.
  detail,

  /// Triggered from Cart (`Checkout` bottom bar) covering all stays in cart.
  cart,
}

/// Live/cached rate re-verification state evaluated before opening payment.
enum CheckoutRateStatus {
  /// Rate check has not run yet.
  unverified,

  /// Currently fetching refreshed stay details/pricing.
  verifying,

  /// Refreshed rates match the snapshot stored on each [CartItem].
  verifiedUnchanged,

  /// At least one stay's refreshed rate differed from the earlier snapshot.
  rateUpdated,

  /// Rate verification failed (offline/timeout/API error); snapshot pricing kept.
  unavailableOffline,
}

/// Lifecycle state of `CheckoutScreen`.
enum CheckoutStatus {
  /// Initial state before `CheckoutStarted` finishes resolving items.
  initial,

  /// Resolving target stay(s) and ensuring detail stay is synced into Cart.
  loading,

  /// Summary, guest details, and price breakdown are ready for review.
  ready,

  /// Failed to load any stay (e.g. missing stay ID or empty cart).
  unavailable,
}

/// Optional transient arguments passed over `GoRouter` `extra` for instant
/// initial rendering while [CheckoutBloc] still supports full URL reconstruction
/// after guest/unverified auth redirects.
final class CheckoutArgs extends Equatable {
  /// Creates [CheckoutArgs].
  const CheckoutArgs({
    required this.source,
    this.stayId,
    this.previewListing,
    this.stayDetails,
    this.cartItems = const <CartItem>[],
    this.arrivalDate,
    this.departureDate,
    this.adults = 1,
    this.roomQty = 1,
  });

  /// Originating entry flow (`detail` or `cart`).
  final CheckoutSource source;

  /// Stay `hotel_id` when [source] is [CheckoutSource.detail].
  final String? stayId;

  /// Optional card preview snapshot when coming from Stay Detail.
  final StayListing? previewListing;

  /// Loaded [StayDetails] from Stay Detail to avoid redundant loading.
  final StayDetails? stayDetails;

  /// Cart items passed directly from `CartScreen` bottom bar.
  final List<CartItem> cartItems;

  /// Trip check-in date.
  final DateTime? arrivalDate;

  /// Trip check-out date.
  final DateTime? departureDate;

  /// Selected adults count (`>= 1`).
  final int adults;

  /// Selected rooms count (`>= 1`).
  final int roomQty;

  @override
  List<Object?> get props => <Object?>[
        source,
        stayId,
        previewListing,
        stayDetails,
        cartItems,
        arrivalDate,
        departureDate,
        adults,
        roomQty,
      ];
}

/// Normalized stay summary line inside Checkout comparing the cart/detail
/// snapshot against optional refreshed pricing from `StayDetailRepository`.
final class CheckoutStaySummary extends Equatable {
  /// Creates a [CheckoutStaySummary].
  const CheckoutStaySummary({
    required this.item,
    this.refreshedSubtotal,
    this.refreshedTaxes,
    this.refreshedCurrencyCode,
  });

  /// Base stay snapshot (`CartItem`).
  final CartItem item;

  /// Verified room subtotal from pre-payment rate check (`null` if unchecked).
  final double? refreshedSubtotal;

  /// Verified taxes/charges from pre-payment rate check (`null` if unchecked).
  final double? refreshedTaxes;

  /// Currency code associated with refreshed pricing.
  final String? refreshedCurrencyCode;

  /// Active currency code (verified rate currency or snapshot currency).
  String get currencyCode => refreshedCurrencyCode ?? item.currencyCode;

  /// Room subtotal across selected rooms and nights before taxes.
  double get effectiveSubtotal =>
      refreshedSubtotal ?? item.totalForSelectedRooms;

  /// Taxes & excluded charges across selected rooms and nights.
  double get effectiveTaxes =>
      refreshedTaxes ?? (item.excludedChargesForSelectedRooms ?? 0.0);

  /// Total payable for this stay including taxes & charges.
  double get effectiveTotal => effectiveSubtotal + effectiveTaxes;

  /// Signed price difference between refreshed total and original snapshot total.
  double get priceDelta => refreshedSubtotal != null
      ? (effectiveTotal - item.totalWithTaxesForSelectedRooms)
      : 0.0;

  /// `true` when refreshed total shifted meaningfully from the snapshot price.
  bool get hasRateChange => priceDelta.abs() >= 0.5;

  /// Returns a copy updated with refreshed pre-payment rate details.
  CheckoutStaySummary withRefreshedRate({
    required double subtotal,
    required double taxes,
    required String currencyCode,
  }) {
    return CheckoutStaySummary(
      item: item,
      refreshedSubtotal: subtotal,
      refreshedTaxes: taxes,
      refreshedCurrencyCode: currencyCode,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        item,
        refreshedSubtotal,
        refreshedTaxes,
        refreshedCurrencyCode,
      ];
}

/// Immutable checkout payload handed off to the Payment flow route once guest
/// details pass form validation.
final class CheckoutPaymentArgs extends Equatable {
  /// Creates [CheckoutPaymentArgs].
  const CheckoutPaymentArgs({
    required this.source,
    required this.stays,
    required this.guestName,
    required this.guestEmail,
    required this.guestPhone,
    this.checkinProfileId,
    this.govtIdMasked,
    this.checkinPinHash,
    this.isForeignVisitor = false,
  });

  /// Entry source (`detail` vs `cart`).
  final CheckoutSource source;

  /// Verified stay summaries included in this checkout.
  final List<CheckoutStaySummary> stays;

  /// Validated primary guest full name.
  final String guestName;

  /// Validated primary guest email address.
  final String guestEmail;

  /// Validated required guest phone number.
  final String guestPhone;

  /// Linked Check-in Profile document ID (`WanderStay/data/users/{uid}/checkin_profiles/{id}`).
  final String? checkinProfileId;

  /// Masked Government ID (`XXXX XXXX 9012`) bound to this booking.
  final String? govtIdMasked;

  /// SHA-256 verification PIN digest used at destination reception.
  final String? checkinPinHash;

  /// Whether this booking is flagged under international visitor passport rules.
  final bool isForeignVisitor;

  /// Total number of rooms summed across all stays.
  int get totalRooms => stays.fold<int>(
        0,
        (int sum, CheckoutStaySummary stay) => sum + stay.item.roomQty,
      );

  /// Active currency code (defaults to first stay's currency).
  String get currencyCode =>
      stays.isNotEmpty ? stays.first.currencyCode : 'USD';

  @override
  List<Object?> get props => <Object?>[
        source,
        stays,
        guestName,
        guestEmail,
        guestPhone,
        checkinProfileId,
        govtIdMasked,
        checkinPinHash,
        isForeignVisitor,
      ];
}
