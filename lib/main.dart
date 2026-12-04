import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:wanderstay/app.dart';
import 'package:wanderstay/core/di/injection.dart';

/// Application entry point.
///
/// Preserves the native splash screen while [Injection.init] initializes core
/// dependencies, then removes it in `finally` so [WanderStayApp] (and
/// `SplashScreen`) renders cleanly even if initialization fails.
Future<void> main() async {
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  try {
    await Injection.init();
  } finally {
    FlutterNativeSplash.remove();
  }

  runApp(const WanderStayApp());
}
