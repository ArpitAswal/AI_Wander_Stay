import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';

/// Queries Android (`MainActivity` PackageManager + `upi://pay` intent handlers)
/// and iOS (`AppDelegate` `UIApplication.canOpenURL`) via MethodChannel to
/// discover all UPI apps installed on the device.
class UpiAppDetectorService {
  /// Creates a [UpiAppDetectorService].
  const UpiAppDetectorService({
    MethodChannel? channel,
  }) : _channel = channel ?? _defaultChannel;

  static const MethodChannel _defaultChannel =
      MethodChannel('com.example.wander_stay/upi_apps');

  final MethodChannel _channel;

  /// Returns the deduplicated list of [InstalledUpiApp]s available on this
  /// device, or an empty list on Web / unsupported platforms / missing plugin channels.
  Future<List<InstalledUpiApp>> getInstalledUpiApps() async {
    if (kIsWeb) return const <InstalledUpiApp>[];
    try {
      final List<dynamic>? raw =
          await _channel.invokeListMethod<dynamic>('getInstalledUpiApps');
      if (raw == null || raw.isEmpty) return const <InstalledUpiApp>[];
      final List<InstalledUpiApp> apps = <InstalledUpiApp>[];
      final Set<String> seenIds = <String>{};
      for (final dynamic item in raw) {
        final InstalledUpiApp? parsed = InstalledUpiApp.fromPlatform(item);
        if (parsed != null && seenIds.add(parsed.id)) {
          apps.add(parsed);
        }
      }
      return List<InstalledUpiApp>.unmodifiable(apps);
    } on MissingPluginException {
      return const <InstalledUpiApp>[];
    } on PlatformException {
      return const <InstalledUpiApp>[];
    }
  }
}
