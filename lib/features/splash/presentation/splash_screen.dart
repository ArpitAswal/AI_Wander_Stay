import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:go_router/go_router.dart';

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

    // 3. Navigate to your Home or Login View
    if (mounted) {
      context.push('/home');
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
              'assets/app_images/splash_img.png',
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
            ),
          ),
        ],
      ),
    );
  }
}