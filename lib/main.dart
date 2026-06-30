import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'core/localization/localization_state.dart';
import 'core/routing/app_routes/route_config.dart';

//If you would like the splash screen to remain while your app initializes, you can use the preserve() and remove() methods together. Pass the preserve() method the value returned from WidgetsFlutterBinding.ensureInitialized() to keep the splash on screen. Later, when your app has initialized, make a call to remove() to remove the splash screen.
void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  // Package structural initialization requirement from flutter_localization engine
  await FlutterLocalization.instance.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    // Configure the system status bar overlay BEFORE building the widget tree.
    // This makes the status bar transparent with dark (visible) icons.
    // Note: In newer Flutter versions, prefer using AppBar.systemOverlayStyle
    // at the screen level for more precise control.
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent, // Transparent status bar.
        statusBarIconBrightness:
            Brightness.dark, // Dark icons on light backgrounds.
      ),
    );

    return MultiBlocProvider(
      providers: [BlocProvider(create: (context) => LocalizationCubit())],
      child: BlocBuilder<LocalizationCubit, LocalizationState>(
        builder: (context, state) {
          final cubit = context.read<LocalizationCubit>();
          return MaterialApp.router(
            // ── Theme ────────────────────────────────────────────────
            // ThemeData configures the global visual theme.
            debugShowCheckedModeBanner: false,
            locale: state.currentLocale,
            supportedLocales: cubit.supportedLocales,
            localizationsDelegates: cubit.delegates,
            theme: ThemeData(
              fontFamily: 'Jakarta', // Use Jakarta for a clean, modern look.
            ),
            // ── Router Configuration ──────────────────────────────────
            // THIS IS THE KEY INTEGRATION POINT.
            // Pass the GoRouter instance here. GoRouter handles everything:
            //   - URL parsing (web + deep links)
            //   - Navigation stack management
            //   - Building the correct widget for each route
            routerConfig: router,
          );
        },
      ),
    );
  }
}
