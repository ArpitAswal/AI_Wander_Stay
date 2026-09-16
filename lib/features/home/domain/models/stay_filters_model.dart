import 'package:equatable/equatable.dart';

/// Groups all optional hotel search filter parameters into a single value object.
///
/// Using a value object rather than individual named parameters keeps Cubit and
/// Repository signatures clean and allows the filter state to be compared with
/// [Equatable] for free — no manual `==`/`hashCode` needed.
class StayFiltersModel extends Equatable {
  /// Number of adult guests (≥18 years). API default: 1.
  final int adults;

  /// Number of rooms required. API default: 1.
  final int roomQty;

  /// Minimum price per night (optional — omitted from query when null).
  final int? priceMin;

  /// Maximum price per night (optional — omitted from query when null).
  final int? priceMax;

  /// Check-in date string in `yyyy-MM-dd` format (optional).
  final String? arrivalDate;

  /// Check-out date string in `yyyy-MM-dd` format (optional).
  final String? departureDate;

  const StayFiltersModel({
    this.adults = 1,
    this.roomQty = 1,
    this.priceMin,
    this.priceMax,
    this.arrivalDate,
    this.departureDate,
  });

  /// Convenience factory for a fresh, default filter state.
  factory StayFiltersModel.defaultFilters() => const StayFiltersModel();

  /// Returns a copy of this filter with specified fields replaced.
  StayFiltersModel copyWith({
    int? adults,
    int? roomQty,
    int? priceMin,
    int? priceMax,
    String? arrivalDate,
    String? departureDate,
    bool clearPriceMin = false,
    bool clearPriceMax = false,
    bool clearArrivalDate = false,
    bool clearDepartureDate = false,
  }) {
    return StayFiltersModel(
      adults: adults ?? this.adults,
      roomQty: roomQty ?? this.roomQty,
      priceMin: clearPriceMin ? null : (priceMin ?? this.priceMin),
      priceMax: clearPriceMax ? null : (priceMax ?? this.priceMax),
      arrivalDate: clearArrivalDate ? null : (arrivalDate ?? this.arrivalDate),
      departureDate: clearDepartureDate
          ? null
          : (departureDate ?? this.departureDate),
    );
  }

  /// Whether any filter value differs from the default state.
  bool get hasActiveFilter =>
      adults != 1 ||
      roomQty != 1 ||
      priceMin != null ||
      priceMax != null ||
      arrivalDate != null ||
      departureDate != null;

  @override
  List<Object?> get props => [
    adults,
    roomQty,
    priceMin,
    priceMax,
    arrivalDate,
    departureDate,
  ];
}

/// Maps the active app locale code to Booking.com API parameters and UI constants.
///
/// The price slider max is expressed in the locale's currency, derived by
/// converting the global constant of $1,000 USD/night to the target currency
/// at an approximate fixed rate (no live FX — this is a UI bound only).
class LocaleApiConfig {
  /// The Booking.com `languagecode` query parameter value.
  final String languageCode;

  /// The Booking.com `currency_code` query parameter value.
  final String currencyCode;

  /// The ISO currency symbol to display in the UI (e.g. '$', '₹').
  final String currencySymbol;

  /// The slider maximum in the locale's currency.
  /// Derived from a constant $1,000 USD converted at a fixed approximate rate.
  final int priceSliderMax;

  const LocaleApiConfig._({
    required this.languageCode,
    required this.currencyCode,
    required this.currencySymbol,
    required this.priceSliderMax,
  });

  /// Resolves [LocaleApiConfig] for a given [localeCode] (e.g. 'en', 'hi').
  /// Falls back to English/USD for any unrecognised locale.
  factory LocaleApiConfig.fromLocale(String localeCode) {
    switch (localeCode) {
      case 'hi':
        // $1,000 USD ≈ ₹83,500 INR (fixed approximate rate, UI bound only).
        return const LocaleApiConfig._(
          languageCode: 'hi',
          currencyCode: 'INR',
          currencySymbol: '₹',
          priceSliderMax: 85000,
        );
      case 'en':
      default:
        return const LocaleApiConfig._(
          languageCode: 'en-us',
          currencyCode: 'USD',
          currencySymbol: r'$',
          priceSliderMax: 1000,
        );
    }
  }
}
