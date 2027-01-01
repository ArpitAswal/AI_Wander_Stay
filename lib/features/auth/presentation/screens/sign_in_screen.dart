import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/enums/navigation_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/extensions/app_glass_theme.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/router/transitions/app_transition.dart';
import 'package:wanderstay/core/storage/biometric_credential_store.dart';
import 'package:wanderstay/core/utils/app_validators.dart';
import 'package:wanderstay/core/utils/loading_overlay.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_in_params.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_state.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_state.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_brand_header.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_glass_card.dart';
import 'package:wanderstay/features/auth/presentation/widgets/sign_in_form_card.dart';

/// Email/password login screen aligned with WanderStay's Material 3
/// glassmorphism design across Mobile Portrait, Short Landscape, Tablet Portrait,
/// and Tablet Landscape layouts.
///
/// Navigation on successful authentication is driven automatically by
/// `SessionCubit` + `AppRouteGuard` (`/auth/sign-in` -> `from ?? /explore`).
class SignInScreen extends StatelessWidget {
  /// Creates the [SignInScreen].
  const SignInScreen({
    this.initialEmail,
    this.redirectFrom,
    super.key,
  });

  /// Optional email prefilled when redirected from `emailAlreadyInUse`.
  final String? initialEmail;

  /// Optional validated internal destination preserved across auth transitions.
  final String? redirectFrom;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<SignInCubit>(
          create: (_) => Injection.getIt<SignInCubit>(),
        ),
        BlocProvider<SocialAuthCubit>(
          create: (_) => Injection.getIt<SocialAuthCubit>(),
        ),
      ],
      child: _SignInView(
        initialEmail: initialEmail,
        redirectFrom: redirectFrom,
      ),
    );
  }
}

class _SignInView extends StatefulWidget {
  const _SignInView({
    this.initialEmail,
    this.redirectFrom,
  });

  final String? initialEmail;
  final String? redirectFrom;

  @override
  State<_SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<_SignInView> {
  static const double _mobileCardMaxWidth = 440.0;
  static const double _tabletPortraitMaxWidth = 520.0;
  static const double _tabletLandscapeFormMaxWidth = 460.0;
  static const int _landscapeHeroFlex = 5;
  static const int _landscapeFormFlex = 6;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  late final SignInCubit _signInCubit;
  bool _submittedOnce = false;

  @override
  void initState() {
    super.initState();
    _signInCubit = context.read<SignInCubit>();
    final String? prefilledEmail = widget.initialEmail;
    final bool hasInitialEmail =
        prefilledEmail != null && prefilledEmail.isNotEmpty;
    final String? pendingEmail = _signInCubit.state.pendingLinkEmail;
    final bool hasPendingEmail =
        pendingEmail != null && pendingEmail.isNotEmpty;

    _emailController = TextEditingController(
      text: hasInitialEmail
          ? prefilledEmail
          : (hasPendingEmail
              ? pendingEmail
              : (_signInCubit.initialRememberedEmail ?? '')),
    );

    if (!hasInitialEmail && !hasPendingEmail && _signInCubit.state.rememberMe) {
      _restoreRememberedPassword(_signInCubit);
    }
    _signInCubit.loadQuickBiometricAccount();
  }

  Future<void> _restoreRememberedPassword(SignInCubit cubit) async {
    final String? savedPassword = await cubit.loadRememberedPassword();
    if (!mounted ||
        savedPassword == null ||
        savedPassword.isEmpty ||
        _passwordController.text.isNotEmpty) {
      return;
    }
    _passwordController.text = savedPassword;
  }

  @override
  void dispose() {
    LoadingOverlay.hide();
    _signInCubit.cancelPendingLink();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _clearFieldFocus() {
    _emailFocus.unfocus();
    _passwordFocus.unfocus();
    context.unfocusKeyboard();
  }

  void _handleBack() {
    if (_signInCubit.state.isSubmitting ||
        context.read<SocialAuthCubit>().state.isBusy) {
      return;
    }
    _clearFieldFocus();
    if (context.appNavigator.canPop) {
      context.appNavigator.pop();
    } else {
      final String? from = widget.redirectFrom;
      context.appNavigator.go(
        AppRouteNames.auth,
        queryParameters: (from != null && from.isNotEmpty)
            ? <String, dynamic>{AppRoutes.fromQueryParam: from}
            : const <String, dynamic>{},
        transition: const AppFadeTransition(),
      );
    }
  }

  void _goToSignUp() {
    _clearFieldFocus();
    final String? from = widget.redirectFrom;
    context.appNavigator.pushReplacement<void>(
      AppRouteNames.signUp,
      transition: const AppFadeTransition(),
      queryParameters: (from != null && from.isNotEmpty)
          ? <String, dynamic>{AppRoutes.fromQueryParam: from}
          : const <String, dynamic>{},
    );
  }

  void _goToForgotPassword() {
    _clearFieldFocus();
    final String trimmedEmail = _emailController.text.trim();
    context.appNavigator.push<void>(
      AppRouteNames.forgotPassword,
      payload: trimmedEmail.isNotEmpty ? trimmedEmail : null,
      transition: const AppSlideTransition(AppSlideDirection.fromRight),
    );
  }

  void _showDisabledSupportMessage(AppLocalizations l10n) {
    context.showError(
      l10n.disabledAccountSupportMessage(AppConstants.supportEmail),
    );
  }

  Future<void> _onGoogleTap(AppLocalizations l10n) async {
    _clearFieldFocus();
    final OverlayState overlay = Overlay.of(context, rootOverlay: true);
    final String successMessage = l10n.googleSignInSuccessToast;
    final bool ok = await context.read<SocialAuthCubit>().signInWithGoogle();
    if (ok && overlay.mounted) {
      MessageUtils.showSuccessToastWithOverlay(overlay, successMessage);
    }
  }

  Future<void> _onBiometricTap(
    AppLocalizations l10n,
    SignInState state,
  ) async {
    final saved = state.savedBiometricAccount;
    if (saved == null) return;
    _clearFieldFocus();
    final OverlayState overlay = Overlay.of(context, rootOverlay: true);
    final String successMessage = saved.provider == BiometricAuthProvider.google
        ? l10n.googleSignInSuccessToast
        : l10n.loginSuccessToast;

    final BiometricSignInOutcome outcome =
        await _signInCubit.signInWithBiometrics(
      promptTitle: l10n.biometricPromptTitle,
      promptSubtitle: l10n.biometricPromptSignInSubtitle(saved.label),
      cancelLabel: l10n.cancel,
    );
    if (!mounted) return;
    switch (outcome) {
      case BiometricSignInOutcome.success:
        if (overlay.mounted) {
          MessageUtils.showSuccessToastWithOverlay(overlay, successMessage);
        }
      case BiometricSignInOutcome.cancelled:
        context.showWarning(l10n.biometricCancelledNotice);
      case BiometricSignInOutcome.lockedOut:
        context.showError(l10n.biometricLockedOutError);
      case BiometricSignInOutcome.unavailable:
        context.showError(l10n.biometricUnavailableError);
      case BiometricSignInOutcome.failed:
        if (_signInCubit.state.bannerErrorKey == null) {
          context.showError(l10n.biometricFailedError);
        }
    }
  }

  Future<void> _onSubmit(AppLocalizations l10n) async {
    if (!_submittedOnce) {
      setState(() => _submittedOnce = true);
    }

    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      if (AppValidators.email(_emailController.text, l10n) != null) {
        _emailFocus.requestFocus();
      } else {
        _passwordFocus.requestFocus();
      }
      return;
    }

    _clearFieldFocus();
    final OverlayState overlay = Overlay.of(context, rootOverlay: true);
    final String loginSuccessMessage = l10n.loginSuccessToast;
    final String googleLinkedMessage = l10n.googleLinkedSuccessToast;
    final String googleLinkFailedMessage = l10n.googleLinkFailedWarningToast;
    final ({
      bool succeeded,
      bool didLinkGoogle,
      AuthErrorKey? linkWarningKey,
    }) outcome = await _signInCubit.submit(
      SignInParams(
        email: _emailController.text,
        password: _passwordController.text,
      ),
    );
    if (outcome.succeeded && overlay.mounted) {
      if (outcome.linkWarningKey != null) {
        MessageUtils.showWarningToastWithOverlay(
          overlay,
          googleLinkFailedMessage,
        );
      } else if (outcome.didLinkGoogle) {
        MessageUtils.showSuccessToastWithOverlay(overlay, googleLinkedMessage);
      } else {
        MessageUtils.showSuccessToastWithOverlay(overlay, loginSuccessMessage);
      }
    }
  }

  SignInFormCard _buildFormCard(
    SignInState state,
    SocialAuthState socialState,
    AppLocalizations l10n, {
    bool isTablet = false,
    bool isCompactShort = false,
  }) {
    final bool hasFrom = AppRoutes.isBookingDestination(widget.redirectFrom);

    return SignInFormCard(
      formKey: _formKey,
      submittedOnce: _submittedOnce,
      state: state,
      socialState: socialState,
      l10n: l10n,
      emailController: _emailController,
      passwordController: _passwordController,
      emailFocus: _emailFocus,
      passwordFocus: _passwordFocus,
      validateEmail: (String? v) => AppValidators.email(v, l10n),
      validatePassword: (String? v) =>
          AppValidators.password(v, l10n, requirePolicy: false),
      onSubmit: () => _onSubmit(l10n),
      onRememberMeChanged: (bool value) => _signInCubit.toggleRememberMe(value),
      onForgotPasswordTap: _goToForgotPassword,
      onGoogleTap: () => _onGoogleTap(l10n),
      onBiometricTap: () => _onBiometricTap(l10n, state),
      onCancelPendingLink: _signInCubit.cancelPendingLink,
      onContactSupport: () => _showDisabledSupportMessage(l10n),
      onGoToSignUp: _goToSignUp,
      showBookingContextChip: hasFrom,
      isTablet: isTablet,
      isCompactShort: isCompactShort,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);

    return PopScope(
      canPop: context.appNavigator.canPop,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: BlocConsumer<SocialAuthCubit, SocialAuthState>(
        listener: (BuildContext context, SocialAuthState socialState) {
          if (socialState.isBusy) {
            context.showLoading(message: l10n.googleSignInLoading);
          } else if (!_signInCubit.state.isSubmitting) {
            context.hideLoading();
          }

          if (socialState.isAccountDisabled) {
            _showDisabledSupportMessage(l10n);
          }

          if (socialState.status == SocialAuthStatus.accountExists) {
            final String? pendingEmail = socialState.pendingEmail;
            context.read<SocialAuthCubit>().clearAccountExistsNavigation();
            if (pendingEmail != null && pendingEmail.isNotEmpty) {
              _emailController.text = pendingEmail;
            }
            _passwordController.clear();
            _signInCubit.syncPendingLinkEmail(pendingEmail);
          }
        },
        builder: (BuildContext context, SocialAuthState socialState) {
          return BlocConsumer<SignInCubit, SignInState>(
            listenWhen: (SignInState previous, SignInState current) =>
                previous.isSubmitting != current.isSubmitting ||
                previous.status != current.status ||
                previous.isAccountDisabled != current.isAccountDisabled,
            listener: (BuildContext context, SignInState state) {
              if (state.isSubmitting) {
                context.showLoading(message: l10n.loggingIn);
              } else if (!socialState.isBusy) {
                context.hideLoading();
              }

              if (state.status == SignInStatus.success) {
                TextInput.finishAutofillContext();
              }

              if (state.isAccountDisabled) {
                _showDisabledSupportMessage(l10n);
              }
            },
            builder: (BuildContext context, SignInState state) {
              // Tablet landscape: editorial photo left pane + glass form card right pane.
              if (!context.isCompactLayout && context.isLandscape) {
                return Scaffold(
                  body: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _clearFieldFocus,
                    child: AuthBackdrop(
                      child: Stack(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                flex: _landscapeHeroFlex,
                                child: _LandscapeBrandPane(l10n: l10n),
                              ),
                              Expanded(
                                flex: _landscapeFormFlex,
                                child: SafeArea(
                                  left: false,
                                  child: LayoutBuilder(
                                    builder: (
                                      BuildContext context,
                                      BoxConstraints constraints,
                                    ) {
                                      const double topPadding =
                                          AppConstants.pagePadding;
                                      const double bottomPadding =
                                          AppConstants.pagePadding * 1.5;

                                      return SingleChildScrollView(
                                        physics: const ClampingScrollPhysics(),
                                        padding: const EdgeInsets.fromLTRB(
                                          AppConstants.pagePadding,
                                          topPadding,
                                          AppConstants.pagePadding,
                                          bottomPadding,
                                        ),
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            minHeight: (constraints.maxHeight -
                                                    topPadding -
                                                    bottomPadding)
                                                .clamp(0.0, double.infinity),
                                          ),
                                          child: Center(
                                            child: ConstrainedBox(
                                              constraints: const BoxConstraints(
                                                maxWidth:
                                                    _tabletLandscapeFormMaxWidth,
                                              ),
                                              child: AuthGlassCard(
                                                padding: const EdgeInsets.all(
                                                  AppConstants.pagePadding *
                                                      1.25,
                                                ),
                                                child: _buildFormCard(
                                                  state,
                                                  socialState,
                                                  l10n,
                                                  isTablet: true,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.all(
                                  AppConstants.itemSpacing),
                              child: AuthBackButton(onPressed: _handleBack),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              // Tablet portrait: centered glass form card + bottom trust strip.
              if (!context.isCompactLayout && context.isPortrait) {
                return Scaffold(
                  body: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _clearFieldFocus,
                    child: AuthBackdrop(
                      child: SafeArea(
                        child: Stack(
                          children: <Widget>[
                            LayoutBuilder(
                              builder: (
                                BuildContext context,
                                BoxConstraints constraints,
                              ) {
                                const double topClearance =
                                    AppConstants.minTapTargetSize +
                                        AppConstants.sectionSpacing;
                                const double bottomPadding =
                                    AppConstants.pagePadding * 1.5;

                                return SingleChildScrollView(
                                  physics: const ClampingScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    AppConstants.pagePadding * 1.5,
                                    topClearance,
                                    AppConstants.pagePadding * 1.5,
                                    bottomPadding,
                                  ),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minHeight: (constraints.maxHeight -
                                              topClearance -
                                              bottomPadding)
                                          .clamp(0.0, double.infinity),
                                    ),
                                    child: Center(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: _tabletPortraitMaxWidth,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: <Widget>[
                                            AuthGlassCard(
                                              padding: const EdgeInsets.all(
                                                AppConstants.pagePadding * 1.5,
                                              ),
                                              child: _buildFormCard(
                                                state,
                                                socialState,
                                                l10n,
                                                isTablet: true,
                                              ),
                                            ),
                                            const SizedBox(
                                              height: AppConstants.pagePadding,
                                            ),
                                            AuthHighlightStrip(
                                              l10n: l10n,
                                              alignment: WrapAlignment.center,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            PositionedDirectional(
                              top: AppConstants.itemSpacing,
                              start: AppConstants.itemSpacing,
                              child: AuthBackButton(onPressed: _handleBack),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }

              // Mobile portrait & short landscape: anchored back button above
              // keyboard-safe scrollable form card.
              final bool isShort = context.isShortViewport;
              final bool isCompactPhone = context.isCompact;

              return Scaffold(
                body: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _clearFieldFocus,
                  child: AuthBackdrop(
                    child: SafeArea(
                      child: Column(
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              AppConstants.sectionSpacing,
                              AppConstants.itemSpacing / 2,
                              AppConstants.sectionSpacing,
                              AppConstants.itemSpacing,
                            ),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: AuthBackButton(onPressed: _handleBack),
                            ),
                          ),
                          Expanded(
                            child: LayoutBuilder(
                              builder: (
                                BuildContext context,
                                BoxConstraints constraints,
                              ) {
                                final double topPadding =
                                    isShort || isCompactPhone
                                        ? AppConstants.itemSpacing
                                        : AppConstants.sectionSpacing;
                                const double bottomPadding =
                                    AppConstants.pagePadding;
                                final double horizontalPadding = isShort
                                    ? AppConstants.sectionSpacing
                                    : AppConstants.pagePadding;

                                return SingleChildScrollView(
                                  physics: const ClampingScrollPhysics(),
                                  padding: EdgeInsets.fromLTRB(
                                    horizontalPadding,
                                    topPadding,
                                    horizontalPadding,
                                    bottomPadding,
                                  ),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minHeight: (constraints.maxHeight -
                                              topPadding -
                                              bottomPadding)
                                          .clamp(0.0, double.infinity),
                                    ),
                                    child: Center(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: _mobileCardMaxWidth,
                                        ),
                                        child: AuthGlassCard(
                                          padding: EdgeInsets.all(
                                            isShort
                                                ? AppConstants.sectionSpacing *
                                                    1.25
                                                : AppConstants.pagePadding,
                                          ),
                                          child: _buildFormCard(
                                            state,
                                            socialState,
                                            l10n,
                                            isCompactShort: isShort,
                                          ),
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
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _LandscapeBrandPane extends StatelessWidget {
  const _LandscapeBrandPane({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final AppGlassTheme glass = context.glassTheme;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(
          context.isDark ? AppAssets.signInHero : AppAssets.signUpHero,
          fit: BoxFit.cover,
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: glass.photoScrim,
          ),
        ),
        SafeArea(
          right: false,
          child: Align(
            alignment: AlignmentDirectional.bottomStart,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.all(AppConstants.pagePadding * 1.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.appTitle,
                    style: context.textTheme.titleMedium?.copyWith(
                      color: glass.onPhoto,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),
                  Text(
                    l10n.signInHeroTagline,
                    style: context.textTheme.headlineMedium?.copyWith(
                      color: glass.onPhoto,
                    ),
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),
                  Text(
                    l10n.signInHeroBody,
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: glass.onPhoto.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
