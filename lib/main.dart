import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:wanderstay/app.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/utils/orientation_policy.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/firebase_options.dart';

/// Application entry point.
///
/// Preserves the native splash screen while applying [OrientationPolicy],
/// initializing Firebase, registering dependencies via [Injection.init], and
/// resolving the initial [SessionCubit] auth state (plus fresh-install Keychain
/// reconciliation), then removes the native splash in `finally`.
Future<void> main() async {
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  }

  try {
    await OrientationPolicy.apply(widgetsBinding);
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await Injection.init();
    await Injection.getIt<SessionCubit>().bootstrap();
  } finally {
    if (!kIsWeb) {
      FlutterNativeSplash.remove();
    }
  }

  runApp(const WanderStayApp());
}
