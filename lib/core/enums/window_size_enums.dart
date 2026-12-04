/// Material 3 horizontal window size classes from
/// https://m3.material.io/foundations/layout/applying-layout/window-size-classes.
///
/// Used by adaptive layouts (`AppShell`, home grids, master-detail views) via
/// `context.windowWidthClass` in `lib/core/extensions/app_extensions.dart` to
/// choose navigation chrome and pane counts.
enum WindowSizeClass {
  /// Width `< 600` — standard mobile portrait or narrow split view.
  compact,

  /// Width `600..839` — large foldables, small tablets in portrait.
  medium,

  /// Width `840..1199` — tablets in landscape or small desktop windows.
  expanded,

  /// Width `1200..1599` — desktop and large landscape tablets.
  large,

  /// Width `>= 1600` — ultra-wide desktop monitors.
  extraLarge,
}

/// Material 3 vertical window height classes used alongside [WindowSizeClass]
/// to adjust header density and vertical padding on short or tall viewports.
enum WindowHeightClass {
  /// Height `< 480` — phone landscape.
  compact,

  /// Height `480..899` — portrait phone and standard tablets.
  medium,

  /// Height `>= 900` — tall tablets and desktop displays.
  expanded,
}
