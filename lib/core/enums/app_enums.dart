/// Represents the authentication providers supported by the application.
enum AuthProvider {
  /// Standard authentication using email address and password credentials.
  email,

  /// Third-party OAuth authentication via Google Sign-In.
  google,

  /// Third-party OAuth authentication via Apple Sign-In.
  apple;

  /// Parses a raw string representation of a provider back into its corresponding [AuthProvider] enum.
  /// 
  /// Falls back securely to [AuthProvider.email] if the string does not match any known enum names
  /// to prevent unexpected application crashes.
  static AuthProvider fromString(String value) {
    return AuthProvider.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AuthProvider.email,
    );
  }
}

/// Defines the source type of an image to be displayed by the application.
/// 
/// Used by custom image view widgets to determine how the image data should be resolved.
enum AppImageSource {
  /// The image is loaded from local flutter bundle assets.
  asset,

  /// The image is downloaded dynamically over the network via an HTTPS URL.
  network,

  /// The image is read from the local file system using a file path.
  file,

  /// The image is rendered directly from a binary byte array in memory.
  memory,
}

/// Represents the types of transition animations supported when switching screens/tabs.
enum AppTransitionType {
  /// A clean cross-fade visual transition.
  fade,

  /// Slides the transitioning tab contents in from the right edge to the center.
  slideRightToLeft,

  /// Slides the transitioning tab contents in from the left edge to the center.
  slideLeftToRight,

  /// Slides the transitioning tab contents in from the bottom edge to the center.
  slideBottomToTop;
}
