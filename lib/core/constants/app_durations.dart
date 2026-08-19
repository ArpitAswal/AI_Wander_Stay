/// Centralized namespace for all animation and transition durations in WanderStay.
/// 
/// Consolidating durations here enforces consistent pacing across the UI
/// and aligns with the design guidelines defined in agents.md.
class AppDurations {
  /// Private constructor to prevent instantiation.
  AppDurations._();

  /// Pacing duration for fade transition animations when switching branches
  /// in the primary bottom navigation navigation shell.
  static const Duration navFade = Duration(milliseconds: 500);
}
