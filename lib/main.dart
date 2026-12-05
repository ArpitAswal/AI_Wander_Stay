import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:wanderstay/app.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/utils/orientation_policy.dart';

/// Application entry point.
///
/// Preserves the native splash screen while applying [OrientationPolicy] and
/// initializing core dependencies via [Injection.init], then removes the native
/// splash in `finally` so [WanderStayApp] renders cleanly.
Future<void> main() async {
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  try {
    await OrientationPolicy.apply(widgetsBinding);
    await Injection.init();
  } finally {
    FlutterNativeSplash.remove();
  }

  runApp(const WanderStayApp());
}
