import 'package:wanderstay/core/router/app_deep_link.dart';
import 'package:wanderstay/core/router/app_routes.dart';

/// Coordinates cold-start deep-link URIs arriving while `SplashScreen` is still
/// visible so `GoRouter` preserves the target path + query parameters instead
/// of overwriting them with `/`.
class DeepLinkCoordinator {
  bool _splashCompleted = false;
  Uri? _pendingUri;

  /// Whether the initial `SplashScreen` handoff has completed.
  bool get isSplashCompleted => _splashCompleted;

  /// Normalized pending deep-link URI waiting for splash completion, if any.
  Uri? get pendingUri => _pendingUri;

  /// Captures [uri] when it arrives before splash completes and points to a
  /// known internal route (ignoring `/` and `/splash`).
  void captureIfPending(Uri uri) {
    if (_splashCompleted) return;
    final Uri normalized = AppDeepLink.normalizeIncomingUri(uri);
    final String path = normalized.path;
    if (path.isEmpty || path == AppRoutes.root || path == AppRoutes.splash) {
      return;
    }
    if (AppRoutes.validateRedirectTarget(normalized.toString()) != null) {
      _pendingUri = normalized;
    }
  }

  /// Marks splash initialization complete so subsequent warm deep links route
  /// immediately without deferral.
  void markSplashCompleted() {
    _splashCompleted = true;
  }

  /// Returns and clears any buffered cold-start deep-link URI.
  Uri? consumePendingUri() {
    final Uri? pending = _pendingUri;
    _pendingUri = null;
    return pending;
  }
}
