import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/router/app_routes.dart';

/// Parsed deep-link context for `/explore/listing/:id`.
final class StayDeepLinkParams {
  /// Creates [StayDeepLinkParams].
  const StayDeepLinkParams({
    required this.stayId,
    this.arrivalDate,
    this.departureDate,
    this.adults = 1,
    this.roomQty = 1,
    this.category,
  });

  /// Booking.com `hotel_id`.
  final String stayId;

  /// Optional check-in date parsed from `?arrival=YYYY-MM-DD`.
  final DateTime? arrivalDate;

  /// Optional check-out date parsed from `?departure=YYYY-MM-DD`.
  final DateTime? departureDate;

  /// Adult guest count parsed from `?adults=` (`>= 1`).
  final int adults;

  /// Room count parsed from `?rooms=` (`>= 1`).
  final int roomQty;

  /// Optional stay category parsed from `?category=`.
  final StayCategory? category;
}

/// Centralized builder and normalizer for WanderStay shareable HTTPS App Links
/// / Universal Links and custom-scheme fallback URIs.
abstract final class AppDeepLink {
  /// Firebase Hosting web origin verified by Android App Links & iOS Universal Links.
  static const String webHost = 'moderate-firebase-projects.web.app';

  /// Base HTTPS URL shared via the OS share sheet.
  static const String webOrigin = 'https://$webHost';

  /// Custom URL scheme used as a fallback handoff from the web landing page
  /// and for local simulator/emulator deep-link testing.
  static const String customScheme = 'wanderstay';

  /// Host segment for `wanderstay://open/...` links.
  static const String customOpenHost = 'open';

  /// Query parameter key for check-in date (`YYYY-MM-DD`).
  static const String arrivalQueryParam = 'arrival';

  /// Query parameter key for check-out date (`YYYY-MM-DD`).
  static const String departureQueryParam = 'departure';

  /// Query parameter key for adult count.
  static const String adultsQueryParam = 'adults';

  /// Query parameter key for room quantity.
  static const String roomsQueryParam = 'rooms';

  /// Query parameter key for active property category filter (`StayCategory.name`).
  static const String categoryQueryParam = 'category';

  /// Builds the canonical shareable HTTPS link for a stay detail screen.
  static Uri buildStayShareUri({
    required String stayId,
    DateTime? arrivalDate,
    DateTime? departureDate,
    int adults = 1,
    int roomQty = 1,
    StayCategory? category,
  }) {
    final String cleanId = Uri.encodeComponent(stayId.trim());
    final Map<String, String> query = <String, String>{};

    if (arrivalDate != null) {
      query[arrivalQueryParam] = _formatIsoDate(arrivalDate);
    }
    if (departureDate != null) {
      query[departureQueryParam] = _formatIsoDate(departureDate);
    }
    if (adults > 1) {
      query[adultsQueryParam] = '$adults';
    }
    if (roomQty > 1) {
      query[roomsQueryParam] = '$roomQty';
    }
    if (category != null && category != StayCategory.all) {
      query[categoryQueryParam] = category.name;
    }

    return Uri(
      scheme: 'https',
      host: webHost,
      path: '/explore/listing/$cleanId',
      queryParameters: query.isEmpty ? null : query,
    );
  }

  /// Normalizes incoming HTTPS App Links / Universal Links and custom-scheme
  /// URIs (`wanderstay://open/explore/listing/...` or
  /// `wanderstay://explore/listing/...`) into an internal `GoRouter` URI.
  static Uri normalizeIncomingUri(Uri uri) {
    if (uri.scheme == 'https' || uri.scheme == 'http') {
      return Uri(
        path: uri.path.isEmpty ? AppRoutes.root : uri.path,
        queryParameters:
            uri.queryParameters.isEmpty ? null : uri.queryParameters,
      );
    }

    if (uri.scheme == customScheme) {
      final String path;
      if (uri.host == customOpenHost || uri.host == webHost) {
        path = uri.path.isEmpty ? AppRoutes.root : uri.path;
      } else if (uri.host.isNotEmpty) {
        path = '/${uri.host}${uri.path}';
      } else {
        path = uri.path.isEmpty ? AppRoutes.root : uri.path;
      }
      return Uri(
        path: path,
        queryParameters:
            uri.queryParameters.isEmpty ? null : uri.queryParameters,
      );
    }

    return uri;
  }

  /// Extracts [StayDeepLinkParams] when [uri] targets `/explore/listing/:id`;
  /// returns `null` otherwise.
  static StayDeepLinkParams? parseStayUri(Uri uri) {
    final Uri normalized = normalizeIncomingUri(uri);
    final List<String> segments = normalized.pathSegments;
    if (segments.length != 3 ||
        segments[0] != 'explore' ||
        segments[1] != 'listing' ||
        segments[2].trim().isEmpty) {
      return null;
    }

    final Map<String, String> qp = normalized.queryParameters;
    final DateTime? arrival = _parseIsoDate(qp[arrivalQueryParam]);
    final DateTime? departure = _parseIsoDate(qp[departureQueryParam]);
    final int adults =
        (int.tryParse(qp[adultsQueryParam] ?? '') ?? 1).clamp(1, 16);
    final int rooms =
        (int.tryParse(qp[roomsQueryParam] ?? '') ?? 1).clamp(1, 8);
    final StayCategory? category = _parseCategory(qp[categoryQueryParam]);

    return StayDeepLinkParams(
      stayId: Uri.decodeComponent(segments[2].trim()),
      arrivalDate: arrival,
      departureDate: departure,
      adults: adults,
      roomQty: rooms,
      category: category,
    );
  }

  static String _formatIsoDate(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? _parseIsoDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final DateTime? parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  static StayCategory? _parseCategory(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final String needle = raw.trim().toLowerCase();
    for (final StayCategory value in StayCategory.values) {
      if (value.name.toLowerCase() == needle) return value;
    }
    return null;
  }
}
