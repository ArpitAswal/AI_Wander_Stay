import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Resolves the device's country for the default Booking.com search query.
///
/// The app uses this service only after showing a rationale to the user.
/// If location access is unavailable, callers can fall back to a safe default
/// search string instead of failing the Home flow.
class DeviceLocationService {
  final Geocoding _geocoding = Geocoding();

  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  Future<bool> openAppSettings() async {
    return await Geolocator.openAppSettings();
  }

  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Returns a country name inferred from the device's current location.
  /// Fetches the current location of the device safely.
  Future<(String?, bool)> getCurrentLocation() async {
    LocationPermission permission;

    // 1. Check current permission status FIRST
    permission = await checkPermission();

    // 2. If it's the user's first time, request permission directly from the OS.
    // No custom dialogs to interrupt them.
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      // If they deny it on this OS prompt, exit.
      if (permission == LocationPermission.denied) {
        return (null, true);
      }
    }

    // 3. If they denied it previously but clicked your feature button AGAIN,
    // ONLY THEN show a custom explanation dialog because they need convincing.
    if (permission == LocationPermission.deniedForever) {
      return (null, false);
    }

    // 4. Success: Permissions granted, fetch the exact position.
    // Wrap in try-catch to allow Geolocator to trigger the native Android Location Settings dialog.
    // If location services are disabled, timed out, or user cancels, it falls back gracefully.
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      // 5. Resolve the country name from the position
      final placemarks = await _geocoding.placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) {
        return (null, true);
      }

      // 6. Get the first placemark and return the country name
      final country = placemarks.first.country?.trim();
      if (country == null || country.isEmpty) {
        return (null, true);
      }

      return (country, true);
    } catch (e) {
      // Catch LocationServiceDisabledException or any other error (timeout, geocoding)
      return (null, true);
    }
  }
}
