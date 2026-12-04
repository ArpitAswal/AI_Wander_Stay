import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';

/// Flutter splash screen displayed immediately after the native launch screen.
///
/// Shows [AppAssets.splashImage] for [AppConstants.splashDurationSeconds]
/// before routing to [AppRoutes.onboarding] (first launch) or
/// [AppRoutes.explore] (returning guest).
class SplashScreen extends StatefulWidget {
  /// Creates the [SplashScreen].
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(
      const Duration(seconds: AppConstants.splashDurationSeconds),
      _navigateNext,
    );
  }

  void _navigateNext() {
    if (!mounted) return;
    final bool onboardingCompleted =
        Injection.getIt<PreferencesService>().isOnboardingCompleted;
    context.go(onboardingCompleted ? AppRoutes.explore : AppRoutes.onboarding);
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Image.asset(
          AppAssets.splashImage,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
