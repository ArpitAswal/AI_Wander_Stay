import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/enums/navigation_enums.dart';
import 'package:wanderstay/core/enums/profile_enums.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/core/settings/app_settings_cubit.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/core/shared_widgets/app_confirm_dialog.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:wanderstay/features/booking/presentation/viewmodels/trips_cubit.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';
import 'package:wanderstay/features/profile/presentation/viewmodels/user_profile_cubit.dart';
import 'package:wanderstay/features/profile/presentation/viewmodels/user_profile_state.dart';
import 'package:wanderstay/features/profile/presentation/widgets/profile_identity_card.dart';
import 'package:wanderstay/features/profile/presentation/widgets/profile_legal_card.dart';
import 'package:wanderstay/features/profile/presentation/widgets/profile_preferences_card.dart';

/// Adaptive account & device-preferences tab hosted inside `AppShell`.
///
/// Supports Guest, Signed-in Unverified, and Signed-in Verified states alongside
/// device-level Material 3 theme and English/Hindi language selectors across
/// compact single-column phones, centered portrait tablets, and two-column wide
/// landscape tablets.
class ProfileScreen extends StatelessWidget {
  /// Creates the [ProfileScreen].
  const ProfileScreen({
    this.packageInfoLoader,
    super.key,
  });

  /// Optional [PackageInfo] loader override for widget testing.
  final Future<PackageInfo> Function()? packageInfoLoader;

  static const double _singleColumnMaxWidth = 520.0;
  static const double _twoColumnMaxWidth = 960.0;

  void _onGuestLogInTap(BuildContext context) {
    context.appNavigator.push<void>(
      AppRouteNames.auth,
      queryParameters: const <String, dynamic>{
        AppRoutes.fromQueryParam: AppRoutes.profile,
      },
    );
  }

  void _onVerifyTap(BuildContext context) {
    context.appNavigator.push<void>(
      AppRouteNames.verifyEmail,
      queryParameters: const <String, dynamic>{
        AppRoutes.fromQueryParam: AppRoutes.profile,
      },
    );
  }

  void _openLegal(BuildContext context, LegalDocument document) {
    context.appNavigator.push<void>(
      AppRouteNames.legal,
      pathParameters: <String, String>{'document': document.routeParam},
      transition: const AppSlideTransition(AppSlideDirection.fromBottom),
    );
  }

  void _openLanguageSheet(BuildContext context, Locale? currentLocale) {
    final AppSettingsCubit settingsCubit = context.read<AppSettingsCubit>();
    ProfileLanguageBottomSheet.show(
      context,
      selectedLocale: currentLocale,
      onLocaleSelected: settingsCubit.setLocale,
    );
  }

  Future<void> _onSignOutTap(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final SessionCubit sessionCubit = context.read<SessionCubit>();
    if (sessionCubit.state.isSigningOut) return;

    final bool confirmed = await AppConfirmDialog.show(
      context,
      routeName: AppRouteNames.signOutConfirmDialog,
      title: l10n.signOutDialogTitle,
      message: l10n.signOutDialogBody,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.signOut,
    );

    if (!confirmed || !context.mounted) return;

    try {
      await sessionCubit.signOut();
      if (!context.mounted) return;
      context.showSuccessToast(l10n.signOutSuccessToast);
      context.appNavigator.go(
        AppRouteNames.explore,
        transition: const AppFadeTransition(),
      );
    } catch (_) {
      if (!context.mounted) return;
      context.showError(l10n.signOutFailed);
    }
  }

  void _openCart(BuildContext context) {
    context.appNavigator.push<void>(AppRouteNames.cart);
  }

  void _openTrips(BuildContext context) {
    context.appNavigator.push<void>(AppRouteNames.trips);
  }

  Widget _buildTripsEntry(
    BuildContext context,
    AppLocalizations l10n,
    AuthTier tier,
    AuthUser? user,
  ) {
    final ColorScheme scheme = context.colorScheme;
    final bool isGuest = tier == AuthTier.guest || user == null;

    int tripCount = 0;
    try {
      tripCount = context.watch<TripsCubit>().state.tripCount;
    } on ProviderNotFoundException {
      tripCount = 0;
    }

    final String subtitle = isGuest
        ? l10n.tripsProfileGuestSubtitle
        : l10n.tripsProfileCountSubtitle(tripCount);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.luggage_outlined),
        title: Text(l10n.tripsTitle),
        subtitle: Text(subtitle),
        trailing: Icon(
          Icons.chevron_right,
          color: scheme.onSurfaceVariant,
        ),
        onTap: () => _openTrips(context),
      ),
    );
  }

  void _openCheckinDetails(BuildContext context) {
    context.appNavigator.push<void>(AppRouteNames.checkinProfiles);
  }

  Widget _buildCheckinDetailsEntry(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final ColorScheme scheme = context.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.badge_outlined),
        title: Text(l10n.checkinDetailsTitle),
        subtitle: Text(l10n.checkinDetailsProfileSubtitle),
        trailing: Icon(
          Icons.chevron_right,
          color: scheme.onSurfaceVariant,
        ),
        onTap: () => _openCheckinDetails(context),
      ),
    );
  }

  Widget _buildCartEntry(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final ColorScheme scheme = context.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.shopping_cart_outlined),
        title: Text(l10n.cartTitle),
        subtitle: Text(l10n.cartProfileSubtitleEmpty),
        trailing: Icon(
          Icons.chevron_right,
          color: scheme.onSurfaceVariant,
        ),
        onTap: () => _openCart(context),
      ),
    );
  }

  Widget _buildIdentitySection(
    BuildContext context,
    AppLocalizations l10n,
    AuthTier tier,
    AuthUser? user,
  ) {
    if (tier == AuthTier.guest || user == null) {
      return ProfileGuestCard(
        l10n: l10n,
        onLogInTap: () => _onGuestLogInTap(context),
      );
    }

    UserProfileState? profileState;
    try {
      profileState = context.watch<UserProfileCubit>().state;
    } on ProviderNotFoundException {
      // Allow isolated widget tests without UserProfileCubit mounted to render
      // cleanly from SessionCubit's AuthUser fallback.
      profileState = null;
    }

    final UserProfile? syncedProfile = profileState?.profile;
    final UserProfile effectiveProfile =
        (syncedProfile != null && syncedProfile.uid == user.uid)
            ? syncedProfile
            : UserProfile.fromAuthUser(user);
    final ProfileSyncErrorKey? syncErrorKey = profileState?.syncErrorKey;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ProfileUserCard(
          profile: effectiveProfile,
          isVerified: tier == AuthTier.verified,
          l10n: l10n,
        ),
        if (syncErrorKey != null) ...<Widget>[
          const SizedBox(height: AppConstants.itemSpacing * 1.5),
          AuthErrorBanner(
            message:
                AppLocalization.resolveProfileSyncError(l10n, syncErrorKey),
            actionLabel: profileState!.isSyncRetryable
                ? l10n.retry
                : (profileState.isSupportActionable
                    ? l10n.contactSupport
                    : null),
            onAction: profileState.isSyncing
                ? null
                : (profileState.isSyncRetryable
                    ? () => context.read<UserProfileCubit>().refresh()
                    : (profileState.isSupportActionable
                        ? () => context.showError(
                              AppLocalization.resolveProfileSyncError(
                                l10n,
                                syncErrorKey,
                              ),
                            )
                        : null)),
          ),
        ],
        if (tier == AuthTier.unverified) ...<Widget>[
          const SizedBox(height: AppConstants.itemSpacing * 1.5),
          ProfileVerifyBanner(
            l10n: l10n,
            onVerifyTap: () => _onVerifyTap(context),
          ),
        ],
      ],
    );
  }

  Widget _buildSignOutButton(
    BuildContext context,
    AppLocalizations l10n,
    bool isSigningOut,
  ) {
    return context.themedOutlinedButton(
      onPressed: isSigningOut ? null : () => _onSignOutTap(context, l10n),
      label: l10n.signOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthTier tier = context.select(
      (SessionCubit cubit) => cubit.state.tier,
    );
    final AuthUser? user = context.select(
      (SessionCubit cubit) => cubit.state.user,
    );
    final bool isSigningOut = context.select(
      (SessionCubit cubit) => cubit.state.isSigningOut,
    );
    final ThemeMode themeMode = context.select(
      (AppSettingsCubit cubit) => cubit.state.themeMode,
    );
    final Locale? locale = context.select(
      (AppSettingsCubit cubit) => cubit.state.locale,
    );

    final AppLocalizations l10n = AppLocalization.of(context);
    final bool isAuthenticated = tier != AuthTier.guest && user != null;
    final bool isCompact = context.isCompact;
    final bool useTwoColumn = context.usesMasterDetail && context.isLandscape;

    final Widget identitySection =
        _buildIdentitySection(context, l10n, tier, user);
    final Widget tripsSection = _buildTripsEntry(context, l10n, tier, user);
    final Widget checkinDetailsSection =
        _buildCheckinDetailsEntry(context, l10n);
    final Widget cartSection = _buildCartEntry(context, l10n);
    final Widget preferencesSection = ProfilePreferencesCard(
      l10n: l10n,
      themeMode: themeMode,
      locale: locale,
      onThemeModeChanged: context.read<AppSettingsCubit>().setThemeMode,
      onLanguageTap: () => _openLanguageSheet(context, locale),
    );
    final Widget legalSection = ProfileLegalCard(
      l10n: l10n,
      onOpenLegal: (LegalDocument doc) => _openLegal(context, doc),
    );
    final Widget versionFooter = ProfileVersionFooter(
      packageInfoLoader: packageInfoLoader,
    );

    final double horizontalPadding =
        isCompact ? AppConstants.pagePadding : AppConstants.pagePadding * 1.5;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: AppConstants.pagePadding,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth:
                    useTwoColumn ? _twoColumnMaxWidth : _singleColumnMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.profileTitle,
                    style: (isCompact
                            ? context.textTheme.headlineSmall
                            : context.textTheme.headlineMedium)
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppConstants.sectionSpacing * 1.25),
                  if (useTwoColumn)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              identitySection,
                              if (isAuthenticated) ...<Widget>[
                                const SizedBox(
                                  height: AppConstants.pagePadding,
                                ),
                                _buildSignOutButton(
                                  context,
                                  l10n,
                                  isSigningOut,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: AppConstants.pagePadding),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              tripsSection,
                              const SizedBox(
                                height: AppConstants.pagePadding,
                              ),
                              checkinDetailsSection,
                              const SizedBox(
                                height: AppConstants.pagePadding,
                              ),
                              cartSection,
                              const SizedBox(
                                height: AppConstants.pagePadding,
                              ),
                              preferencesSection,
                              const SizedBox(
                                height: AppConstants.pagePadding,
                              ),
                              legalSection,
                              const SizedBox(
                                height: AppConstants.sectionSpacing,
                              ),
                              versionFooter,
                            ],
                          ),
                        ),
                      ],
                    )
                  else ...<Widget>[
                    identitySection,
                    const SizedBox(height: AppConstants.pagePadding),
                    tripsSection,
                    const SizedBox(height: AppConstants.pagePadding),
                    checkinDetailsSection,
                    const SizedBox(height: AppConstants.pagePadding),
                    cartSection,
                    const SizedBox(height: AppConstants.pagePadding),
                    preferencesSection,
                    const SizedBox(height: AppConstants.pagePadding),
                    legalSection,
                    const SizedBox(height: AppConstants.sectionSpacing),
                    versionFooter,
                    if (isAuthenticated) ...<Widget>[
                      const SizedBox(height: AppConstants.sectionSpacing),
                      _buildSignOutButton(context, l10n, isSigningOut),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
