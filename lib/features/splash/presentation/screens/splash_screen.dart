import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';

/// Flutter splash screen displayed immediately after the native launch screen.
///
/// Shows [AppAssets.splashImage] for [AppConstants.splashDurationSeconds]
/// before routing to [AppRouteNames.root] (`/`), where `AppRouteGuard` Rule 1
/// decides between [AppRoutes.onboarding] and [AppRoutes.explore].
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
    context.appNavigator.go(
      AppRouteNames.root,
      transition: const AppFadeTransition(),
    );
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
