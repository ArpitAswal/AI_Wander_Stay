import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:wanderstay/core/network/api_config.dart';
import 'package:wanderstay/core/services/location_service.dart';

void main() {
  Position fakePosition() => Position(
        longitude: 72.8777,
        latitude: 19.0760,
        timestamp: DateTime(2026, 12, 11),
        accuracy: 100,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );

  group('GeolocatorLocationService permission handling', () {
    test(
        'resolves city and country cleanly when permission is granted (whileInUse / allow once)',
        () async {
      final GeolocatorLocationService service = GeolocatorLocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.denied,
        requestPermission: () async => LocationPermission.whileInUse,
        getCurrentPosition: () async => fakePosition(),
        placemarkFromCoordinatesFn: (double lat, double lon) async =>
            <Placemark>[
          const Placemark(locality: 'Goa', country: 'India'),
        ],
      );

      final ResolvedLocation loc = await service.resolveCityAndCountry();
      expect(loc.isFromDevice, isTrue);
      expect(loc.outcome, LocationPermissionOutcome.granted);
      expect(loc.city, 'Goa');
      expect(loc.country, 'India');
    });

    test(
        'falls back to India / Mumbai cleanly on denied, deniedForever, and serviceDisabled',
        () async {
      final GeolocatorLocationService deniedService = GeolocatorLocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.denied,
        requestPermission: () async => LocationPermission.denied,
      );
      final ResolvedLocation denied =
          await deniedService.resolveCityAndCountry();
      expect(denied.isFromDevice, isFalse);
      expect(denied.outcome, LocationPermissionOutcome.denied);
      expect(denied.country, ApiConfig.defaultCountry);
      expect(denied.city, ApiConfig.defaultCity);

      final GeolocatorLocationService foreverService =
          GeolocatorLocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.deniedForever,
      );
      final ResolvedLocation forever =
          await foreverService.resolveCityAndCountry();
      expect(forever.isFromDevice, isFalse);
      expect(forever.outcome, LocationPermissionOutcome.deniedForever);
      expect(forever.city, 'Mumbai');

      final GeolocatorLocationService disabledService =
          GeolocatorLocationService(
        isLocationServiceEnabled: () async => false,
        checkPermission: () async => LocationPermission.whileInUse,
      );
      final ResolvedLocation disabled =
          await disabledService.resolveCityAndCountry();
      expect(disabled.outcome, LocationPermissionOutcome.serviceDisabled);
      expect(disabled.country, 'India');
    });

    test(
        'asks OS permission BEFORE checking GPS toggle so permission dialog still appears when GPS is off',
        () async {
      bool requestedPermission = false;
      final GeolocatorLocationService service = GeolocatorLocationService(
        isLocationServiceEnabled: () async => false,
        checkPermission: () async => LocationPermission.denied,
        requestPermission: () async {
          requestedPermission = true;
          return LocationPermission.whileInUse;
        },
      );

      final ResolvedLocation loc = await service.resolveCityAndCountry();
      expect(requestedPermission, isTrue);
      expect(loc.outcome, LocationPermissionOutcome.serviceDisabled);
      expect(loc.isFromDevice, isFalse);
    });

    test('falls back cleanly when GPS or geocoding times out', () async {
      final GeolocatorLocationService timeoutService =
          GeolocatorLocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.whileInUse,
        getCurrentPosition: () async => throw TimeoutException('GPS timeout'),
      );

      final ResolvedLocation loc = await timeoutService.resolveCityAndCountry();
      expect(loc.isFromDevice, isFalse);
      expect(loc.outcome, LocationPermissionOutcome.unavailable);
      expect(loc.city, 'Mumbai');
      expect(loc.country, 'India');
    });

    test(
        'ensureLocationAccess gates GPS fetch until permission allowed and service enabled',
        () async {
      bool fetchedCoords = false;
      final GeolocatorLocationService deniedService = GeolocatorLocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.denied,
        requestPermission: () async => LocationPermission.denied,
        getCurrentPosition: () async {
          fetchedCoords = true;
          return fakePosition();
        },
      );

      expect(
        await deniedService.ensureLocationAccess(),
        LocationPermissionOutcome.denied,
      );
      expect(fetchedCoords, isFalse);

      final GeolocatorLocationService grantedService =
          GeolocatorLocationService(
        isLocationServiceEnabled: () async => true,
        checkPermission: () async => LocationPermission.whileInUse,
        getCurrentPosition: () async {
          fetchedCoords = true;
          return fakePosition();
        },
        placemarkFromCoordinatesFn: (double lat, double lon) async =>
            <Placemark>[
          const Placemark(locality: 'Goa', country: 'India'),
        ],
      );

      expect(
        await grantedService.ensureLocationAccess(),
        LocationPermissionOutcome.granted,
      );
      expect(fetchedCoords, isFalse);

      final ResolvedLocation resolved =
          await grantedService.fetchDeviceCityAndCountry();
      expect(fetchedCoords, isTrue);
      expect(resolved.isFromDevice, isTrue);
      expect(resolved.city, 'Goa');
    });
  });
}
