import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/core/utils/orientation_policy.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';

/// Root WanderStay application widget providing app-wide [SessionCubit],
/// Material 3 themes, English/Hindi localization delegates, declarative
/// [GoRouter], and live [OrientationPolicy] updates on display metric changes.
class WanderStayApp extends StatefulWidget {
  /// Creates the root [WanderStayApp] widget.
  ///
  /// Optional [router], [scaffoldMessengerKey], and [sessionCubit] parameters
  /// allow widget tests to inject isolated instances without relying on `get_it`.
  const WanderStayApp({
    this.router,
    this.scaffoldMessengerKey,
    this.sessionCubit,
    super.key,
  });

  /// Optional router override for testing; defaults to `Injection.getIt<GoRouter>()`.
  final GoRouter? router;

  /// Optional messenger key override for testing; defaults to `Injection.getIt`.
  final GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey;

  /// Optional session cubit override for testing; defaults to `Injection.getIt`.
  final SessionCubit? sessionCubit;

  @override
  State<WanderStayApp> createState() => _WanderStayAppState();
}

class _WanderStayAppState extends State<WanderStayApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    OrientationPolicy.apply(WidgetsBinding.instance);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SessionCubit sessionCubit =
        widget.sessionCubit ?? Injection.getIt<SessionCubit>();

    return BlocProvider<SessionCubit>.value(
      value: sessionCubit,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'WanderStay',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        localizationsDelegates: AppLocalization.localizationsDelegates,
        supportedLocales: AppLocalization.supportedLocales,
        scaffoldMessengerKey: widget.scaffoldMessengerKey ??
            Injection.getIt<GlobalKey<ScaffoldMessengerState>>(),
        routerConfig: widget.router ?? Injection.getIt<GoRouter>(),
      ),
    );
  }
}
