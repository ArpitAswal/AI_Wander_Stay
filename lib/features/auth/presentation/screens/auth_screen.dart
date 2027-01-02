import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/enums/navigation_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/core/storage/biometric_credential_store.dart';
import 'package:wanderstay/core/utils/loading_overlay.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_state.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_brand_header.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_gate_card.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_glass_card.dart';

/// Adaptive Material 3 glassmorphic authentication gate.
///
/// Serves as the decision hub between Google Sign-In (`SocialAuthCubit`),
/// email login ([AppRouteNames.signIn]), account registration
/// ([AppRouteNames.signUp]), legal terms, and guest browsing
/// ([AppRouteNames.explore] or popping when pushed modally).
class AuthScreen extends StatelessWidget {
  /// Creates the [AuthScreen].
  const AuthScreen({this.redirectFrom, super.key});

  /// Optional validated destination preserved when opening sign-in or sign-up.
  final String? redirectFrom;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SocialAuthCubit>(
      create: (_) => Injection.getIt<SocialAuthCubit>(),
      child: _AuthView(redirectFrom: redirectFrom),
    );
  }
}

class _AuthView extends StatefulWidget {
  const _AuthView({this.redirectFrom});

  final String? redirectFrom;

  @override
  State<_AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<_AuthView> {
  static const double _cardMaxWidth = 440.0;
  static const double _tabletCardMaxWidth = 380.0;
  static const double _tabletPortraitMaxWidth = 520.0;
  static const double _wideContainerMaxWidth = 920.0;
  static const double _landscapeCopyMaxWidth = 400.0;
  static const int _brandPaneFlex = 1;
  static const int _cardPaneFlex = 1;

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;
  SignInCubit? _biometricSignInCubit;
  SavedBiometricAccount? _savedBiometricAccount;
  bool _isBiometricBusy = false;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => _openLegal(LegalDocument.terms);
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => _openLegal(LegalDocument.privacy);
    if (Injection.getIt.isRegistered<SignInCubit>()) {
      _biometricSignInCubit = Injection.getIt<SignInCubit>();
      _loadSavedBiometricAccount();
    }
  }

  Future<void> _loadSavedBiometricAccount() async {
    final SavedBiometricAccount? saved =
        await _biometricSignInCubit?.loadQuickBiometricAccount();
    if (!mounted || saved == null) return;
    setState(() => _savedBiometricAccount = saved);
  }

  @override
  void dispose() {
    LoadingOverlay.hide();
    _biometricSignInCubit?.close();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  Map<String, dynamic> get _fromQuery =>
      (widget.redirectFrom != null && widget.redirectFrom!.isNotEmpty)
          ? <String, dynamic>{AppRoutes.fromQueryParam: widget.redirectFrom}
          : const <String, dynamic>{};

  void _continueWithEmail({String? prefillEmail}) {
    context.appNavigator.push<void>(
      AppRouteNames.signIn,
      payload: prefillEmail,
      queryParameters: _fromQuery,
    );
  }

  void _createAccount() {
    context.appNavigator.push<void>(
      AppRouteNames.signUp,
      queryParameters: _fromQuery,
    );
  }

  void _openLegal(LegalDocument document) {
    context.appNavigator.push<void>(
      AppRouteNames.legal,
      pathParameters: <String, String>{'document': document.routeParam},
      transition: const AppSlideTransition(AppSlideDirection.fromBottom),
    );
  }

  void _continueAsGuest() {
    if (context.appNavigator.canPop) {
      context.appNavigator.pop();
    } else {
      context.appNavigator.go(
        AppRouteNames.explore,
        transition: const AppFadeTransition(),
      );
    }
  }

  Future<void> _onGoogleTap(AppLocalizations l10n) async {
    final OverlayState overlay = Overlay.of(context);
    final String successMessage = l10n.googleSignInSuccessToast;
    final bool ok = await context.read<SocialAuthCubit>().signInWithGoogle();
    if (ok && overlay.mounted) {
      MessageUtils.showSuccessToastWithOverlay(overlay, successMessage);
    }
  }

  Future<void> _onBiometricTap(AppLocalizations l10n) async {
    final SignInCubit? cubit = _biometricSignInCubit;
    final SavedBiometricAccount? saved = _savedBiometricAccount;
    if (cubit == null || saved == null || _isBiometricBusy) return;

    setState(() => _isBiometricBusy = true);
    context.showLoading(
      message: saved.provider == BiometricAuthProvider.google
          ? l10n.googleSignInLoading
          : l10n.loggingIn,
    );
    final OverlayState overlay = Overlay.of(context);
    final String successMessage = saved.provider == BiometricAuthProvider.google
        ? l10n.googleSignInSuccessToast
        : l10n.loginSuccessToast;

    try {
      final BiometricSignInOutcome outcome = await cubit.signInWithBiometrics(
        promptTitle: l10n.biometricPromptTitle,
        promptSubtitle: l10n.biometricPromptSignInSubtitle(saved.label),
        cancelLabel: l10n.cancel,
      );
      if (!mounted) return;
      context.hideLoading();
      switch (outcome) {
        case BiometricSignInOutcome.success:
          if (overlay.mounted) {
            MessageUtils.showSuccessToastWithOverlay(overlay, successMessage);
          }
        case BiometricSignInOutcome.cancelled:
          break;
        case BiometricSignInOutcome.lockedOut:
          context.showError(l10n.biometricLockedOutError);
        case BiometricSignInOutcome.unavailable:
          context.showError(l10n.biometricUnavailableError);
        case BiometricSignInOutcome.failed:
          if (cubit.state.savedBiometricAccount == null) {
            setState(() => _savedBiometricAccount = null);
          }
          context.showError(l10n.biometricFailedError);
      }
    } finally {
      if (mounted) {
        context.hideLoading();
        setState(() => _isBiometricBusy = false);
      } else {
        LoadingOverlay.hide();
      }
    }
  }

  void _showDisabledSupportMessage(AppLocalizations l10n) {
    context.showError(
      l10n.disabledAccountSupportMessage(AppConstants.supportEmail),
    );
  }

  bool get _hasFrom =>
      widget.redirectFrom != null && widget.redirectFrom!.isNotEmpty;

  AuthGateCard _buildGateCardContent(
    AppLocalizations l10n,
    SocialAuthState socialState, {
    bool isTablet = false,
  }) {
    return AuthGateCard(
      l10n: l10n,
      socialState: socialState,
      showGuestButton: !_hasFrom,
      isTablet: isTablet,
      onGoogleTap: () => _onGoogleTap(l10n),
      onBiometricTap: () => _onBiometricTap(l10n),
      savedBiometricAccount: _savedBiometricAccount,
      isBiometricBusy: _isBiometricBusy,
      onContactSupport: () => _showDisabledSupportMessage(l10n),
      onEmailTap: () => _continueWithEmail(),
      onCreateAccountTap: _createAccount,
      onGuestTap: _continueAsGuest,
      termsRecognizer: _termsRecognizer,
      privacyRecognizer: _privacyRecognizer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final bool canDismiss = context.appNavigator.canPop || _hasFrom;

    return BlocConsumer<SocialAuthCubit, SocialAuthState>(
      listener: (BuildContext context, SocialAuthState state) {
        if (state.isBusy) {
          context.showLoading(message: l10n.googleSignInLoading);
        } else {
          context.hideLoading();
        }
        if (state.isAccountDisabled) {
          _showDisabledSupportMessage(l10n);
        }
        if (state.status == SocialAuthStatus.accountExists) {
          final String? pendingEmail = state.pendingEmail;
          context.read<SocialAuthCubit>().clearAccountExistsNavigation();
          _continueWithEmail(prefillEmail: pendingEmail);
        }
      },
      builder: (BuildContext context, SocialAuthState socialState) {
        // Tablet / wide landscape unified split frosted container.
        if (!context.isCompactLayout && context.isLandscape) {
          final ColorScheme scheme = context.colorScheme;
          final bool isDark = context.isDark;

          return Scaffold(
            body: AuthBackdrop(
              child: SafeArea(
                child: Stack(
                  children: <Widget>[
                    Center(
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: const EdgeInsets.all(
                            AppConstants.pagePadding * 1.5),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _wideContainerMaxWidth,
                          ),
                          child: AuthGlassCard(
                            padding: EdgeInsets.zero,
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Expanded(
                                    flex: _brandPaneFlex,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: <Color>[
                                            scheme.primaryContainer.withValues(
                                              alpha: isDark ? 0.28 : 0.24,
                                            ),
                                            scheme.tertiaryContainer.withValues(
                                              alpha: isDark ? 0.22 : 0.18,
                                            ),
                                          ],
                                        ),
                                        border: BorderDirectional(
                                          end: BorderSide(
                                            color: scheme.outlineVariant
                                                .withValues(alpha: 0.45),
                                            width:
                                                AppConstants.defaultBorderWidth,
                                          ),
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(
                                          AppConstants.pagePadding * 1.5,
                                        ),
                                        child: Align(
                                          alignment:
                                              AlignmentDirectional.centerStart,
                                          child: ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              maxWidth: _landscapeCopyMaxWidth,
                                            ),
                                            child: AuthBrandHeader(
                                              l10n: l10n,
                                              isWideLandscape: true,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: _cardPaneFlex,
                                    child: Padding(
                                      padding: const EdgeInsets.all(
                                        AppConstants.pagePadding * 1.5,
                                      ),
                                      child: Center(
                                        child: ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: _tabletCardMaxWidth,
                                          ),
                                          child: _buildGateCardContent(
                                            l10n,
                                            socialState,
                                            isTablet: true,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (canDismiss)
                      PositionedDirectional(
                        top: AppConstants.itemSpacing,
                        end: AppConstants.itemSpacing,
                        child: _DismissGateButton(
                          onPressed:
                              socialState.isBusy ? null : _continueAsGuest,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }

        // Tablet portrait: centered header + glass card + footer trust strip.
        if (!context.isCompactLayout && context.isPortrait) {
          return Scaffold(
            body: AuthBackdrop(
              child: SafeArea(
                child: Stack(
                  children: <Widget>[
                    Center(
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: const EdgeInsets.all(
                            AppConstants.pagePadding * 1.5),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _tabletPortraitMaxWidth,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              AuthBrandHeader(
                                l10n: l10n,
                                isTabletPortrait: true,
                              ),
                              const SizedBox(
                                height: AppConstants.pagePadding * 1.25,
                              ),
                              AuthGlassCard(
                                padding: const EdgeInsets.all(
                                  AppConstants.pagePadding * 1.5,
                                ),
                                child: _buildGateCardContent(
                                  l10n,
                                  socialState,
                                  isTablet: true,
                                ),
                              ),
                              const SizedBox(height: AppConstants.pagePadding),
                              AuthHighlightStrip(
                                l10n: l10n,
                                alignment: WrapAlignment.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (canDismiss)
                      PositionedDirectional(
                        top: AppConstants.itemSpacing,
                        end: AppConstants.itemSpacing,
                        child: _DismissGateButton(
                          onPressed:
                              socialState.isBusy ? null : _continueAsGuest,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }

        // Mobile portrait and short landscape single-column flow.
        final bool isShort = context.isShortViewport;
        final bool isCompactPhone = context.isCompact;

        return Scaffold(
          body: AuthBackdrop(
            child: SafeArea(
              child: Column(
                children: <Widget>[
                  if (canDismiss)
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppConstants.sectionSpacing,
                        AppConstants.itemSpacing / 2,
                        AppConstants.sectionSpacing,
                        0,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: _DismissGateButton(
                          onPressed:
                              socialState.isBusy ? null : _continueAsGuest,
                        ),
                      ),
                    ),
                  Expanded(
                    child: LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                        final double verticalMargin = isShort || isCompactPhone
                            ? AppConstants.itemSpacing * 2
                            : AppConstants.sectionSpacing * 2;

                        return SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          padding: EdgeInsets.symmetric(
                            horizontal: isShort
                                ? AppConstants.sectionSpacing
                                : AppConstants.pagePadding,
                            vertical: verticalMargin / 2,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight:
                                  (constraints.maxHeight - verticalMargin)
                                      .clamp(0.0, double.infinity),
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: _cardMaxWidth,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal:
                                            AppConstants.itemSpacing / 2,
                                      ),
                                      child: AuthBrandHeader(
                                        l10n: l10n,
                                        isCompactShort: isShort,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: AppConstants.pagePadding,
                                    ),
                                    AuthGlassCard(
                                      child: _buildGateCardContent(
                                        l10n,
                                        socialState,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DismissGateButton extends StatelessWidget {
  const _DismissGateButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    return IconButton(
      onPressed: onPressed,
      icon: const Icon(Icons.close),
      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
      constraints: const BoxConstraints(
        minWidth: AppConstants.minTapTargetSize,
        minHeight: AppConstants.minTapTargetSize,
      ),
      style: IconButton.styleFrom(
        backgroundColor: scheme.surfaceContainerLowest.withValues(alpha: 0.65),
        foregroundColor: scheme.onSurface,
      ),
    );
  }
}
