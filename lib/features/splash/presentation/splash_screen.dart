import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/constants/app_assets.dart';
import 'package:wander_stay/core/routing/app_routes/route_config.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // 1. Remove the native splash screen now that Flutter has drawn our full UI
    FlutterNativeSplash.remove();

    // 2. Simulate or execute real startup tasks (e.g., Firebase, API configuration, auth checks)
    await Future.delayed(const Duration(seconds: 2));

    // 3. Navigate to the Onboarding screen for first-time users.
    // TODO(later): Read the "onboarding-seen" flag from SharedPreferences here
    // and skip to homeRoute if the user has already completed onboarding.
    // For now, onboarding is always shown (flag logic is out of scope per plan.md).
    if (mounted) {
      context.go(onboardingRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // This renders splash_img_2.png perfectly across any device size
          Positioned.fill(
            child: Image.asset(
              AppAssets.SPLASH_IMAGE,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
            ),
          ),
        ],
      ),
    );
  }
}
