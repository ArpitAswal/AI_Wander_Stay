class AppConstants {
  // Prevents this utility class from being accidentally instantiated.
  AppConstants._();

  /// Minimum password length used by auth validation.
  static const int maxPasswordLength = 6;

  /// Legacy alias kept so older validation code continues to compile.
  static const int MaxPasswordLength = maxPasswordLength;

  /// Fallback default location when device location cannot be resolved.
  static const String fallbackCountry = 'United States Country';
}
