import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/profile_enums.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/settings/app_settings_cubit.dart';
import 'package:wanderstay/core/settings/app_settings_state.dart';
import 'package:wanderstay/core/theme/app_theme.dart';
import 'package:wanderstay/core/utils/orientation_policy.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/booking/presentation/viewmodels/trips_cubit.dart';
import 'package:wanderstay/features/cart/presentation/viewmodels/cart_cubit.dart';
import 'package:wanderstay/features/checkin_profile/presentation/viewmodels/checkin_profile_cubit.dart';
import 'package:wanderstay/features/profile/presentation/viewmodels/user_profile_cubit.dart';
import 'package:wanderstay/features/profile/presentation/viewmodels/user_profile_state.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';

/// Root WanderStay application widget providing app-wide [SessionCubit],
/// [AppSettingsCubit], Material 3 themes, English/Hindi localization delegates,
/// declarative [GoRouter], and live [OrientationPolicy] updates on display
/// metric changes.
class WanderStayApp extends StatefulWidget {
  /// Creates the root [WanderStayApp] widget.
  ///
  /// Optional [router], [scaffoldMessengerKey], [sessionCubit], and
  /// [appSettingsCubit] parameters allow widget tests to inject isolated
  /// instances without relying on `get_it`.
  const WanderStayApp({
    this.router,
    this.scaffoldMessengerKey,
    this.sessionCubit,
    this.appSettingsCubit,
    this.userProfileCubit,
    this.savedStaysCubit,
    this.cartCubit,
    this.checkinProfileCubit,
    this.tripsCubit,
    super.key,
  });

  /// Optional router override for testing; defaults to `Injection.getIt<GoRouter>()`.
  final GoRouter? router;

  /// Optional messenger key override for testing; defaults to `Injection.getIt`.
  final GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey;

  /// Optional session cubit override for testing; defaults to `Injection.getIt`.
  final SessionCubit? sessionCubit;

  /// Optional settings cubit override for testing; defaults to `Injection.getIt`.
  final AppSettingsCubit? appSettingsCubit;

  /// Optional synced profile cubit override for testing; defaults to `Injection.getIt`
  /// when registered.
  final UserProfileCubit? userProfileCubit;

  /// Optional app-wide saved-stays cubit override for testing; defaults to
  /// `Injection.getIt` when registered.
  final SavedStaysCubit? savedStaysCubit;

  /// Optional app-wide cart cubit override for testing; defaults to
  /// `Injection.getIt` when registered.
  final CartCubit? cartCubit;

  /// Optional app-wide check-in profiles cubit override for testing; defaults to
  /// `Injection.getIt` when registered.
  final CheckinProfileCubit? checkinProfileCubit;

  /// Optional app-wide trips cubit override for testing; defaults to
  /// `Injection.getIt` when registered.
  final TripsCubit? tripsCubit;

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
    final AppSettingsCubit appSettingsCubit =
        widget.appSettingsCubit ?? Injection.getIt<AppSettingsCubit>();
    final UserProfileCubit? userProfileCubit = widget.userProfileCubit ??
        (Injection.getIt.isRegistered<UserProfileCubit>()
            ? Injection.getIt<UserProfileCubit>()
            : null);
    final SavedStaysCubit? savedStaysCubit = widget.savedStaysCubit ??
        (Injection.getIt.isRegistered<SavedStaysCubit>()
            ? Injection.getIt<SavedStaysCubit>()
            : null);
    final CartCubit? cartCubit = widget.cartCubit ??
        (Injection.getIt.isRegistered<CartCubit>()
            ? Injection.getIt<CartCubit>()
            : null);
    final CheckinProfileCubit? checkinProfileCubit =
        widget.checkinProfileCubit ??
            (Injection.getIt.isRegistered<CheckinProfileCubit>()
                ? Injection.getIt<CheckinProfileCubit>()
                : null);
    final TripsCubit? tripsCubit = widget.tripsCubit ??
        (Injection.getIt.isRegistered<TripsCubit>()
            ? Injection.getIt<TripsCubit>()
            : null);

    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<SessionCubit>.value(value: sessionCubit),
        BlocProvider<AppSettingsCubit>.value(value: appSettingsCubit),
        if (userProfileCubit != null)
          BlocProvider<UserProfileCubit>.value(value: userProfileCubit),
        if (savedStaysCubit != null)
          BlocProvider<SavedStaysCubit>.value(value: savedStaysCubit),
        if (cartCubit != null) BlocProvider<CartCubit>.value(value: cartCubit),
        if (checkinProfileCubit != null)
          BlocProvider<CheckinProfileCubit>.value(value: checkinProfileCubit),
        if (tripsCubit != null)
          BlocProvider<TripsCubit>.value(value: tripsCubit),
      ],
      child: BlocSelector<AppSettingsCubit, AppSettingsState,
          ({ThemeMode themeMode, Locale? locale})>(
        selector: (AppSettingsState state) => (
          themeMode: state.themeMode,
          locale: state.locale,
        ),
        builder: (
          BuildContext context,
          ({ThemeMode themeMode, Locale? locale}) settings,
        ) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'WanderStay',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            locale: settings.locale,
            localizationsDelegates: AppLocalization.localizationsDelegates,
            supportedLocales: AppLocalization.supportedLocales,
            scaffoldMessengerKey: widget.scaffoldMessengerKey ??
                Injection.getIt<GlobalKey<ScaffoldMessengerState>>(),
            routerConfig: widget.router ?? Injection.getIt<GoRouter>(),
            builder: (BuildContext context, Widget? child) {
              final Widget content = child ?? const SizedBox.shrink();
              final Widget guardedContent = userProfileCubit == null
                  ? content
                  : BlocListener<UserProfileCubit, UserProfileState>(
                      listenWhen: (
                        UserProfileState previous,
                        UserProfileState current,
                      ) =>
                          previous.syncErrorSequence !=
                              current.syncErrorSequence &&
                          current.syncErrorKey != null,
                      listener: (
                        BuildContext listenerContext,
                        UserProfileState state,
                      ) {
                        final ProfileSyncErrorKey key = state.syncErrorKey!;
                        final AppLocalizations l10n =
                            AppLocalization.of(listenerContext);
                        final String message =
                            AppLocalization.resolveProfileSyncError(l10n, key);
                        if (key == ProfileSyncErrorKey.offlineFallback) {
                          MessageUtils.showWarningToast(
                            listenerContext,
                            message,
                          );
                        } else {
                          MessageUtils.showErrorToast(
                            listenerContext,
                            message,
                          );
                        }
                      },
                      child: content,
                    );

              // Ensure routes without an AppBar (Explore, Search, Onboarding)
              // inherit high-contrast status-bar icon brightness matching the
              // active Material theme instead of stale system/launch defaults.
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value:
                    AppTheme.systemOverlayStyle(Theme.of(context).brightness),
                child: guardedContent,
              );
            },
          );
        },
      ),
    );
  }
}
