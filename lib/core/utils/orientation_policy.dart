import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:wanderstay/core/constants/app_constants.dart';

/// App-wide device orientation policy.
///
/// Locks phones (`shortestSide < AppConstants.compactBreakpoint`) to
/// [DeviceOrientation.portraitUp] while allowing tablets and unfolded foldables
/// (`shortestSide >= 600dp`) to use both Portrait and Landscape orientations.
///
/// Invoked once on startup (`main.dart`) and re-evaluated on `didChangeMetrics`
/// (`WanderStayApp`) so foldables or resizable windows adapt dynamically.
abstract final class OrientationPolicy {
  static bool? _lastIsPhone;

  /// Evaluates current display metrics from [widgetsBinding] and updates
  /// [SystemChrome.setPreferredOrientations] only when the device class changes.
  static Future<void> apply(WidgetsBinding widgetsBinding) async {
    final ui.FlutterView? view =
        widgetsBinding.platformDispatcher.implicitView ??
            widgetsBinding.platformDispatcher.views.firstOrNull;
    if (view == null || view.devicePixelRatio == 0) return;

    final double shortestSide =
        view.physicalSize.shortestSide / view.devicePixelRatio;
    final bool isPhone = shortestSide < AppConstants.compactBreakpoint;

    if (_lastIsPhone == isPhone) return;
    _lastIsPhone = isPhone;

    await SystemChrome.setPreferredOrientations(
      isPhone
          ? const <DeviceOrientation>[DeviceOrientation.portraitUp]
          : const <DeviceOrientation>[
              DeviceOrientation.portraitUp,
              DeviceOrientation.portraitDown,
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
            ],
    );
  }

  /// Resets cached device-class tracking (intended for unit tests).
  @visibleForTesting
  static void resetForTest() => _lastIsPhone = null;
}
