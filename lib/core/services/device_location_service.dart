import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Resolves the device's country for the default Booking.com search query.
///
/// The app uses this service only after showing a rationale to the user.
/// If location access is unavailable, callers can fall back to a safe default
/// search string instead of failing the Home flow.
class DeviceLocationService {
  final Geocoding _geocoding = Geocoding();

  /// Returns a country name inferred from the device's current location.
  /// Fetches the current location of the device safely.
  Future<String?> getCurrentLocation() async {
    LocationPermission permission;

    // 1. Check current permission status FIRST
    permission = await Geolocator.checkPermission();

    // 2. If it's the user's first time, request permission directly from the OS.
    // No custom dialogs to interrupt them.
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      // If they deny it on this OS prompt, exit.
      if (permission == LocationPermission.denied) return null;
    }

    // 3. If they denied it previously but clicked your feature button AGAIN,
    // ONLY THEN show a custom explanation dialog because they need convincing.
    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    // 4. Now that permissions are granted, let's verify if the hardware GPS is on.
    // (On iOS/Android, the OS prompt from step 2 likely already forced them to turn it on).
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Silently fallback if the GPS is turned off, as this is just a default fetcher.
      // We should not forcibly boot the user to settings without a custom UI explanation.
      return null;
    }

    // 5. Success: Permissions granted, fetch the exact position
    // Use LocationAccuracy.high for tracking/navigation, or low/medium to save battery.
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
      timeLimit: Duration(seconds: 15),
    );

    // 6. Resolve the country name from the position
    final placemarks = await _geocoding.placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isEmpty) {
      return null;
    }

    // 7. Get the first placemark and return the country name
    final country = placemarks.first.country?.trim();
    if (country == null || country.isEmpty) {
      return null;
    }

    return country;
  }
}
