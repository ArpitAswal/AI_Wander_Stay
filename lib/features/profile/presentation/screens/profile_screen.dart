import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/enums/navigation_enums.dart';
import 'package:wanderstay/core/enums/profile_enums.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/core/services/biometric_auth_service.dart';
import 'package:wanderstay/core/settings/app_settings_cubit.dart';
import 'package:wanderstay/core/shared_widgets/app_confirm_dialog.dart';
import 'package:wanderstay/core/shared_widgets/app_text_field.dart';
import 'package:wanderstay/core/storage/biometric_credential_store.dart';
import 'package:wanderstay/core/storage/preferences_service.dart';
import 'package:wanderstay/core/storage/secure_storage_service.dart';
import 'package:wanderstay/core/utils/app_validators.dart';
import 'package:wanderstay/core/utils/loading_overlay.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_in_params.dart';
import 'package:wanderstay/features/auth/domain/failures/auth_exception.dart';
import 'package:wanderstay/features/auth/domain/repositories/auth_repository.dart';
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
/// device-level Material 3 theme, English/Hindi language selectors, and
/// Biometric Sign-In preference across compact phones and wide tablets.
class ProfileScreen extends StatefulWidget {
  /// Creates the [ProfileScreen].
  const ProfileScreen({
    this.packageInfoLoader,
    this.biometricAuthService,
    this.biometricCredentialStore,
    super.key,
  });

  /// Optional [PackageInfo] loader override for widget testing.
  final Future<PackageInfo> Function()? packageInfoLoader;

  /// Optional biometric hardware service override for widget testing.
  final BiometricAuthService? biometricAuthService;

  /// Optional biometric credential store override for widget testing.
  final BiometricCredentialStore? biometricCredentialStore;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const double _singleColumnMaxWidth = 520.0;
  static const double _twoColumnMaxWidth = 960.0;

  final ScrollController _scrollController = ScrollController();
  bool _biometricHardwareAvailable = false;
  bool _biometricEnabled = false;
  bool _isBiometricBusy = false;
  String? _loadedBiometricUid;
  String? _lastObservedUid;

  @override
  void dispose() {
    LoadingOverlay.hide();
    _scrollController.dispose();
    super.dispose();
  }

  BiometricAuthService? get _biometricService =>
      widget.biometricAuthService ??
      (Injection.getIt.isRegistered<BiometricAuthService>()
          ? Injection.getIt<BiometricAuthService>()
          : null);

  BiometricCredentialStore? get _biometricStore =>
      widget.biometricCredentialStore ??
      (Injection.getIt.isRegistered<BiometricCredentialStore>()
          ? Injection.getIt<BiometricCredentialStore>()
          : null);

  Future<void> _syncBiometricState(AuthUser? user) async {
    final String? uid = user?.uid;
    final BiometricAuthService? service = _biometricService;
    final BiometricCredentialStore? store = _biometricStore;
    if (uid == null || uid.isEmpty || service == null || store == null) {
      if (_biometricHardwareAvailable || _biometricEnabled) {
        if (!mounted) return;
        setState(() {
          _biometricHardwareAvailable = false;
          _biometricEnabled = false;
          _loadedBiometricUid = null;
        });
      }
      return;
    }
    if (_loadedBiometricUid == uid) return;
    _loadedBiometricUid = uid;

    final BiometricAvailability availability = await service.canAuthenticate();
    final bool enabled = await store.isEnabledForUser(uid);
    if (!mounted) return;
    setState(() {
      _biometricHardwareAvailable =
          availability != BiometricAvailability.unavailable;
      _biometricEnabled = enabled;
    });
  }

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

  Future<void> _onBiometricChanged(
    AppLocalizations l10n,
    AuthUser user,
    bool enable,
  ) async {
    final BiometricAuthService? service = _biometricService;
    final BiometricCredentialStore? store = _biometricStore;
    if (service == null || store == null || _isBiometricBusy) return;

    setState(() => _isBiometricBusy = true);
    try {
      if (!enable) {
        await store.clearAll();
        if (!mounted) return;
        setState(() => _biometricEnabled = false);
        context.showSuccessToast(l10n.biometricDisabledToast);
        return;
      }

      final BiometricAvailability availability =
          await service.canAuthenticate();
      if (!mounted) return;
      if (availability == BiometricAvailability.notEnrolled) {
        context.showWarning(l10n.biometricNotEnrolledError);
        return;
      }
      if (availability == BiometricAvailability.lockedOut) {
        context.showError(l10n.biometricLockedOutError);
        return;
      }
      if (availability != BiometricAvailability.available) {
        context.showError(l10n.biometricUnavailableError);
        return;
      }

      final bool isGooglePrimary =
          user.providers.contains(AuthProviderType.google) &&
              !user.providers.contains(AuthProviderType.password);

      final BiometricAuthProvider provider = isGooglePrimary
          ? BiometricAuthProvider.google
          : BiometricAuthProvider.email;

      String? password;
      if (provider == BiometricAuthProvider.email) {
        password = await _resolveEmailPasswordForBiometricSetup(l10n, user);
        if (!mounted || password == null) return;
      }

      final BiometricAuthResult result = await service.authenticate(
        title: l10n.biometricPromptTitle,
        subtitle: l10n.biometricPromptEnableSubtitle,
        negativeButtonText: l10n.cancel,
      );
      if (!mounted) return;

      switch (result.status) {
        case BiometricPromptStatus.success:
          await store.enableForUser(
            user: user,
            provider: provider,
            password: password,
          );
          if (!mounted) return;
          setState(() => _biometricEnabled = true);
          context.showSuccessToast(l10n.biometricEnabledToast);
        case BiometricPromptStatus.cancelled:
          break;
        case BiometricPromptStatus.notEnrolled:
          context.showWarning(l10n.biometricNotEnrolledError);
        case BiometricPromptStatus.lockedOut:
          context.showError(l10n.biometricLockedOutError);
        case BiometricPromptStatus.unavailable:
          context.showError(l10n.biometricUnavailableError);
        case BiometricPromptStatus.failed:
        case BiometricPromptStatus.error:
          context.showError(l10n.biometricFailedError);
      }
    } finally {
      if (mounted) {
        setState(() => _isBiometricBusy = false);
      }
    }
  }

  Future<String?> _resolveEmailPasswordForBiometricSetup(
    AppLocalizations l10n,
    AuthUser user,
  ) async {
    final SessionCubit sessionCubit = context.read<SessionCubit>();
    final String? cached = sessionCubit.sessionEmailPassword;
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    if (Injection.getIt.isRegistered<PreferencesService>() &&
        Injection.getIt.isRegistered<SecureStorageService>()) {
      final PreferencesService prefs = Injection.getIt<PreferencesService>();
      final SecureStorageService secure =
          Injection.getIt<SecureStorageService>();
      final String? rememberedEmail = prefs.rememberedEmail;
      if (prefs.rememberMe &&
          rememberedEmail != null &&
          rememberedEmail.trim().toLowerCase() ==
              user.email.trim().toLowerCase()) {
        final String? stored = await secure.readRememberedPassword();
        if (stored != null && stored.isNotEmpty) {
          return stored;
        }
      }
    }

    if (!mounted) return null;
    final String? entered = await _promptPasswordConfirmation(context, l10n);
    if (entered == null || entered.isEmpty) return null;

    if (!Injection.getIt.isRegistered<AuthRepository>()) {
      return entered;
    }
    try {
      await Injection.getIt<AuthRepository>().signInWithEmail(
        SignInParams(email: user.email, password: entered),
      );
      sessionCubit.cacheSessionEmailPassword(entered);
      return entered;
    } on InvalidCredentialsAuthException {
      if (mounted) {
        context.showError(l10n.biometricPasswordIncorrectError);
      }
      return null;
    } on AuthException {
      if (mounted) {
        context.showError(l10n.biometricFailedError);
      }
      return null;
    }
  }

  Future<String?> _promptPasswordConfirmation(
    BuildContext dialogHostContext,
    AppLocalizations l10n, {
    String? title,
    String? body,
    String? confirmLabel,
  }) {
    return showDialog<String>(
      context: dialogHostContext,
      builder: (_) => _PasswordConfirmDialog(
        l10n: l10n,
        title: title ?? l10n.biometricPasswordDialogTitle,
        body: body ?? l10n.biometricPasswordDialogBody,
        confirmLabel: confirmLabel ?? l10n.logIn,
      ),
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
      // Soft Logout: retains opted-in Biometric Sign-In credentials.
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

  Future<void> _onDeleteAccountTap(
    BuildContext context,
    AppLocalizations l10n,
    AuthUser user,
  ) async {
    final SessionCubit sessionCubit = context.read<SessionCubit>();
    if (sessionCubit.state.isSigningOut) return;

    final ColorScheme scheme = context.colorScheme;
    final bool confirmed = await AppConfirmDialog.show(
      context,
      routeName: AppRouteNames.deleteAccountConfirmDialog,
      icon: Image.asset(
        AppAssets.deleteAccountIcon,
        width: 36,
        height: 36,
        fit: BoxFit.contain,
      ),
      title: l10n.deleteAccountDialogTitle,
      message: l10n.deleteAccountDialogBody,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.deleteAccountConfirm,
      confirmBackgroundColor: scheme.error,
      confirmForegroundColor: scheme.onError,
    );
    if (!confirmed || !context.mounted) return;

    final OverlayState overlay = Overlay.of(context, rootOverlay: true);
    final String deletedToast = l10n.deleteAccountSuccessToast;

    context.showLoading(message: l10n.deletingAccountOverlay);
    try {
      await sessionCubit.deleteCurrentAccount();
    } on RequiresRecentLoginAuthException {
      if (!context.mounted) return;
      context.hideLoading();
      final bool isGooglePrimary =
          user.providers.contains(AuthProviderType.google) &&
              !user.providers.contains(AuthProviderType.password);

      if (isGooglePrimary) {
        final bool reauthOk = await AppConfirmDialog.show(
          context,
          routeName: AppRouteNames.reauthConfirmDialog,
          title: l10n.reauthRequiredTitle,
          message: l10n.reauthGoogleBody,
          cancelLabel: l10n.cancel,
          confirmLabel: l10n.continueWithGoogle,
        );
        if (!reauthOk || !context.mounted) return;
        context.showLoading(message: l10n.deletingAccountOverlay);
        try {
          await Injection.getIt<AuthRepository>().reauthenticateWithGoogle();
          await sessionCubit.deleteCurrentAccount();
        } on CancelledAuthException {
          if (context.mounted) context.hideLoading();
          return;
        } catch (_) {
          if (!context.mounted) return;
          context.hideLoading();
          context.showError(l10n.deleteAccountFailed);
          return;
        }
      } else {
        final String? password = await _promptPasswordConfirmation(
          context,
          l10n,
          title: l10n.reauthRequiredTitle,
          body: l10n.reauthPasswordBody,
          confirmLabel: l10n.deleteAccountConfirm,
        );
        if (password == null || password.isEmpty || !context.mounted) return;
        context.showLoading(message: l10n.deletingAccountOverlay);
        try {
          await sessionCubit.deleteCurrentAccount(reauthPassword: password);
        } on InvalidCredentialsAuthException {
          if (!context.mounted) return;
          context.hideLoading();
          context.showError(l10n.biometricPasswordIncorrectError);
          return;
        } catch (_) {
          if (!context.mounted) return;
          context.hideLoading();
          context.showError(l10n.deleteAccountFailed);
          return;
        }
      }
    } catch (_) {
      if (!context.mounted) return;
      context.hideLoading();
      context.showError(l10n.deleteAccountFailed);
      return;
    }

    if (context.mounted) {
      context.hideLoading();
      if (overlay.mounted) {
        MessageUtils.showSuccessToastWithOverlay(overlay, deletedToast);
      }
      context.appNavigator.go(
        AppRouteNames.explore,
        transition: const AppFadeTransition(),
      );
    } else {
      LoadingOverlay.hide();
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

  Widget _buildAccountActions(
    BuildContext context,
    AppLocalizations l10n,
    AuthUser user,
    bool isSigningOut,
  ) {
    final ColorScheme scheme = context.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        context.themedOutlinedButton(
          onPressed: isSigningOut ? null : () => _onSignOutTap(context, l10n),
          label: l10n.signOut,
        ),
        const SizedBox(height: AppConstants.itemSpacing),
        context.themedTextButton(
          onPressed: isSigningOut
              ? null
              : () => _onDeleteAccountTap(context, l10n, user),
          label: l10n.deleteAccount,
          foregroundColor: scheme.error,
        ),
      ],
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
    final String? activeUid = isAuthenticated ? user.uid : null;
    if (activeUid != _lastObservedUid) {
      _lastObservedUid = activeUid;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _scrollController.hasClients &&
            _scrollController.offset > 0) {
          _scrollController.jumpTo(0);
        }
      });
    }
    if (activeUid != _loadedBiometricUid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncBiometricState(isAuthenticated ? user : null);
      });
    }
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
      showBiometricToggle: isAuthenticated && _biometricHardwareAvailable,
      biometricEnabled: _biometricEnabled,
      isBiometricBusy: _isBiometricBusy,
      onBiometricChanged: isAuthenticated
          ? (bool enable) => _onBiometricChanged(l10n, user, enable)
          : null,
    );
    final Widget legalSection = ProfileLegalCard(
      l10n: l10n,
      onOpenLegal: (LegalDocument doc) => _openLegal(context, doc),
    );
    final Widget versionFooter = ProfileVersionFooter(
      packageInfoLoader: widget.packageInfoLoader,
    );

    final double horizontalPadding =
        isCompact ? AppConstants.pagePadding : AppConstants.pagePadding * 1.5;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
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
                                _buildAccountActions(
                                  context,
                                  l10n,
                                  user,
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
                              preferencesSection,
                              if (isAuthenticated) ...<Widget>[
                                const SizedBox(
                                  height: AppConstants.pagePadding,
                                ),
                                tripsSection,
                                const SizedBox(
                                  height: AppConstants.pagePadding,
                                ),
                                checkinDetailsSection,
                                const SizedBox(
                                  height: AppConstants.pagePadding,
                                ),
                                cartSection,
                              ],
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
                    preferencesSection,
                    if (isAuthenticated) ...<Widget>[
                      const SizedBox(height: AppConstants.pagePadding),
                      tripsSection,
                      const SizedBox(height: AppConstants.pagePadding),
                      checkinDetailsSection,
                      const SizedBox(height: AppConstants.pagePadding),
                      cartSection,
                    ],
                    const SizedBox(height: AppConstants.pagePadding),
                    legalSection,
                    const SizedBox(height: AppConstants.sectionSpacing),
                    versionFooter,
                    if (isAuthenticated) ...<Widget>[
                      const SizedBox(height: AppConstants.sectionSpacing),
                      _buildAccountActions(context, l10n, user, isSigningOut),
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

class _PasswordConfirmDialog extends StatefulWidget {
  const _PasswordConfirmDialog({
    required this.l10n,
    required this.title,
    required this.body,
    required this.confirmLabel,
  });

  final AppLocalizations l10n;
  final String title;
  final String body;
  final String confirmLabel;

  @override
  State<_PasswordConfirmDialog> createState() => _PasswordConfirmDialogState();
}

class _PasswordConfirmDialogState extends State<_PasswordConfirmDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(widget.body),
            const SizedBox(height: AppConstants.sectionSpacing),
            AppTextField(
              controller: _controller,
              labelText: widget.l10n.passwordLabel,
              hintText: widget.l10n.passwordHint,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: (String? value) => AppValidators.password(
                value,
                widget.l10n,
                requirePolicy: false,
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(_controller.text);
            }
          },
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
