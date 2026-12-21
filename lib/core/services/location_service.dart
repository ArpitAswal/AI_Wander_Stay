import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:wanderstay/core/network/api_config.dart';

/// Native OS location permission / availability result when resolving Explore's
/// default destination city and country.
enum LocationPermissionOutcome {
  /// Location granted (`whileInUse` / `always`, including iOS/Android "Only this time").
  granted,

  /// User denied location permission for this request; fallback location applied.
  denied,

  /// User permanently denied permission; OS dialog won't prompt unless opened in settings.
  deniedForever,

  /// Device-wide GPS / Location Services toggle is turned off.
  serviceDisabled,

  /// Coordinates or reverse geocoding timed out / failed cleanly; fallback applied.
  unavailable,
}

/// Immutable city & country pair resolved either from native OS location or
/// `ApiConfig` default constants (`India` / `Mumbai`).
final class ResolvedLocation extends Equatable {
  /// Creates a [ResolvedLocation].
  const ResolvedLocation({
    required this.city,
    required this.country,
    required this.isFromDevice,
    required this.outcome,
    this.latitude,
    this.longitude,
  });

  /// Returns `ApiConfig.defaultCity` (`Mumbai`) and `ApiConfig.defaultCountry` (`India`).
  factory ResolvedLocation.defaultFallback(LocationPermissionOutcome outcome) {
    return ResolvedLocation(
      city: ApiConfig.defaultCity,
      country: ApiConfig.defaultCountry,
      isFromDevice: false,
      outcome: outcome,
    );
  }

  /// Resolved city name passed to Booking.com `searchDestination` (e.g. `Mumbai`).
  final String city;

  /// Resolved country name for verifying destination matches (e.g. `India`).
  final String country;

  /// Optional latitude from device GPS (`null` when fallback is used).
  final double? latitude;

  /// Optional longitude from device GPS (`null` when fallback is used).
  final double? longitude;

  /// `true` when resolved via OS permission; `false` when using fallback constants.
  final bool isFromDevice;

  /// Exact permission/availability state reported by the OS.
  final LocationPermissionOutcome outcome;

  /// Formatted `"City, Country"` display string (e.g. `"Mumbai, India"`).
  String get displayLabel => '$city, $country';

  @override
  List<Object?> get props => <Object?>[
        city,
        country,
        latitude,
        longitude,
        isFromDevice,
        outcome,
      ];
}

/// Contract resolving the user's current city and country via OS location
/// permissions with graceful fallback to `ApiConfig.defaultCity` & `defaultCountry`.
abstract interface class LocationService {
  /// Checks (and optionally requests) app location permission and verifies the
  /// device-wide location service toggle without fetching GPS coordinates yet.
  Future<LocationPermissionOutcome> ensureLocationAccess({
    bool requestPermissionIfNeeded = true,
  });

  /// Fetches GPS coordinates and reverse-geocodes city/country after
  /// [ensureLocationAccess] returns [LocationPermissionOutcome.granted].
  Future<ResolvedLocation> fetchDeviceCityAndCountry();

  /// Resolves device city & country if permission allows, or returns
  /// [ResolvedLocation.defaultFallback] cleanly without throwing.
  Future<ResolvedLocation> resolveCityAndCountry({
    bool requestPermissionIfNeeded = true,
  });

  /// Opens device location settings when GPS is disabled.
  Future<bool> openLocationSettings();

  /// Opens app-level permission settings when OS permission is [LocationPermissionOutcome.deniedForever].
  Future<bool> openAppPermissionSettings();
}

/// Production [LocationService] backed by `geolocator` and `geocoding`.
class GeolocatorLocationService implements LocationService {
  /// Creates a [GeolocatorLocationService] with optional test overrides so all
  /// permission outcomes (allow-once, while-in-use, denied, deniedForever, timeout)
  /// can be verified deterministically without native device channels.
  GeolocatorLocationService({
    Future<bool> Function()? isLocationServiceEnabled,
    Future<LocationPermission> Function()? checkPermission,
    Future<LocationPermission> Function()? requestPermission,
    Future<Position> Function()? getCurrentPosition,
    Future<Position?> Function()? getLastKnownPosition,
    Future<List<Placemark>> Function(double latitude, double longitude)?
        placemarkFromCoordinatesFn,
    Future<bool> Function()? openLocationSettingsFn,
    Future<bool> Function()? openAppSettingsFn,
  })  : _isLocationServiceEnabled =
            isLocationServiceEnabled ?? Geolocator.isLocationServiceEnabled,
        _checkPermission = checkPermission ?? Geolocator.checkPermission,
        _requestPermission = requestPermission ?? Geolocator.requestPermission,
        _getCurrentPosition = getCurrentPosition ??
            (() => Geolocator.getCurrentPosition(
                  locationSettings: const LocationSettings(
                    accuracy: LocationAccuracy.low,
                    timeLimit: Duration(seconds: 6),
                  ),
                )),
        _getLastKnownPosition =
            getLastKnownPosition ?? Geolocator.getLastKnownPosition,
        _placemarkFromCoordinates = placemarkFromCoordinatesFn ??
            ((double lat, double lon) =>
                Geocoding().placemarkFromCoordinates(lat, lon)),
        _openLocationSettings =
            openLocationSettingsFn ?? Geolocator.openLocationSettings,
        _openAppSettings = openAppSettingsFn ?? Geolocator.openAppSettings;

  final Future<bool> Function() _isLocationServiceEnabled;
  final Future<LocationPermission> Function() _checkPermission;
  final Future<LocationPermission> Function() _requestPermission;
  final Future<Position> Function() _getCurrentPosition;
  final Future<Position?> Function() _getLastKnownPosition;
  final Future<List<Placemark>> Function(double latitude, double longitude)
      _placemarkFromCoordinates;
  final Future<bool> Function() _openLocationSettings;
  final Future<bool> Function() _openAppSettings;

  @override
  Future<LocationPermissionOutcome> ensureLocationAccess({
    bool requestPermissionIfNeeded = true,
  }) async {
    try {
      // Check/request app permission BEFORE checking the system GPS toggle so
      // OSes like Android still show the runtime permission prompt even when
      // device Location is currently turned off.
      LocationPermission permission = await _checkPermission();
      if (permission == LocationPermission.deniedForever) {
        return LocationPermissionOutcome.deniedForever;
      }

      if (permission == LocationPermission.denied) {
        if (!requestPermissionIfNeeded) {
          return LocationPermissionOutcome.denied;
        }
        permission = await _requestPermission();
        if (permission == LocationPermission.denied) {
          return LocationPermissionOutcome.denied;
        }
        if (permission == LocationPermission.deniedForever) {
          return LocationPermissionOutcome.deniedForever;
        }
      }

      final bool serviceEnabled = await _isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationPermissionOutcome.serviceDisabled;
      }

      return LocationPermissionOutcome.granted;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[LocationService] Permission check fallback: $error');
      }
      return LocationPermissionOutcome.unavailable;
    }
  }

  @override
  Future<ResolvedLocation> fetchDeviceCityAndCountry() async {
    try {
      // Both `whileInUse` (including "Only this time" / "Allow Once") and
      // `always` grant city-level coordinates for the current session.
      Position? position;
      try {
        position = await _getCurrentPosition();
      } on TimeoutException {
        position = await _getLastKnownPosition();
      }
      if (position == null) {
        return ResolvedLocation.defaultFallback(
          LocationPermissionOutcome.unavailable,
        );
      }
      final List<Placemark> placemarks = await _placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      ).timeout(const Duration(seconds: 5));

      if (placemarks.isEmpty) {
        return ResolvedLocation.defaultFallback(
          LocationPermissionOutcome.unavailable,
        );
      }

      final Placemark first = placemarks.first;
      final String city = _pickNonEmpty(<String?>[
        first.locality,
        first.subAdministrativeArea,
        first.administrativeArea,
      ]);
      final String country = _pickNonEmpty(<String?>[first.country]);

      if (city.isEmpty || country.isEmpty) {
        return ResolvedLocation.defaultFallback(
          LocationPermissionOutcome.unavailable,
        );
      }

      return ResolvedLocation(
        city: city,
        country: country,
        latitude: position.latitude,
        longitude: position.longitude,
        isFromDevice: true,
        outcome: LocationPermissionOutcome.granted,
      );
    } catch (error) {
      if (kDebugMode) {
        debugPrint(
            '[LocationService] Falling back to default location: $error');
      }
      return ResolvedLocation.defaultFallback(
        LocationPermissionOutcome.unavailable,
      );
    }
  }

  @override
  Future<ResolvedLocation> resolveCityAndCountry({
    bool requestPermissionIfNeeded = true,
  }) async {
    final LocationPermissionOutcome access = await ensureLocationAccess(
      requestPermissionIfNeeded: requestPermissionIfNeeded,
    );
    if (access != LocationPermissionOutcome.granted) {
      return ResolvedLocation.defaultFallback(access);
    }
    return fetchDeviceCityAndCountry();
  }

  @override
  Future<bool> openLocationSettings() => _openLocationSettings();

  @override
  Future<bool> openAppPermissionSettings() => _openAppSettings();

  static String _pickNonEmpty(List<String?> candidates) {
    for (final String? raw in candidates) {
      final String trimmed = raw?.trim() ?? '';
      if (trimmed.isNotEmpty) return trimmed;
    }
    return '';
  }
}
