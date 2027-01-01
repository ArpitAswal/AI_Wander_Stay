import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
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

  bool _biometricHardwareAvailable = false;
  bool _biometricEnabled = false;
  bool _isBiometricBusy = false;
  String? _loadedBiometricUid;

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
          context.showWarning(l10n.biometricCancelledNotice);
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
    AppLocalizations l10n,
  ) async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController controller = TextEditingController();
    final String? confirmed = await showDialog<String>(
      context: dialogHostContext,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.biometricPasswordDialogTitle),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(l10n.biometricPasswordDialogBody),
                const SizedBox(height: AppConstants.sectionSpacing),
                AppTextField(
                  controller: controller,
                  labelText: l10n.passwordLabel,
                  hintText: l10n.passwordHint,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: (String? value) => AppValidators.password(
                    value,
                    l10n,
                    requirePolicy: false,
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(controller.text);
                }
              },
              child: Text(l10n.logIn),
            ),
          ],
        );
      },
    );
    controller.dispose();
    return confirmed;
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

  // Future Delete Account flow (Hard Logout):
  // Call this when implementing permanent account deletion so all saved
  // biometric credentials and remembered keys are wiped from SecureStorageService:
  // await context.read<SessionCubit>().hardSignOutForAccountDeletion();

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
    if ((isAuthenticated ? user.uid : null) != _loadedBiometricUid) {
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
                              preferencesSection,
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
                    const SizedBox(height: AppConstants.pagePadding),
                    tripsSection,
                    const SizedBox(height: AppConstants.pagePadding),
                    checkinDetailsSection,
                    const SizedBox(height: AppConstants.pagePadding),
                    cartSection,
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
