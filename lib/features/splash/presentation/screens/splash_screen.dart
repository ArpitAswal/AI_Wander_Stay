import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:go_router/go_router.dart';
import 'package:wander_stay/core/constants/app_assets.dart';
import 'package:wander_stay/features/splash/presentation/bloc/splash_state.dart';

import '../../../../core/routing/app_routes/route_config.dart';
import '../bloc/splash_bloc.dart';
import '../bloc/splash_event.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Drop the native splash screen to reveal the Flutter splash screen
    // We delay it slightly to ensure the first Flutter frame has painted
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
      // Re-trigger the splash logic. If the user was redirected here from a 404
      // or other fallback, this ensures the Bloc emits a fresh state transition,
      // guaranteeing the BlocListener fires and navigates to the correct screen.
      context.read<SplashBloc>().add(SplashInitiated());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashBloc, SplashState>(
      listener: (context, state) {
        if (state is SplashNeedsOnboarding) {
          context.go(onboardingRoute);
        } else if (state is SplashUnauthenticated) {
          context.go(signInRoute);
        } else if (state is SplashAuthenticated) {
          context.go(homeRoute);
        } else if (state is SplashEmailVerificationRequired) {
          context.go(verifyEmailRoute);
        }
      },
      child: Scaffold(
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
      ),
    );
  }
}
