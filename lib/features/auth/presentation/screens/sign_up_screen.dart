import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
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
import 'package:wanderstay/core/utils/app_validators.dart';
import 'package:wanderstay/core/utils/loading_overlay.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/auth/domain/entities/sign_up_params.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_state.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_state.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_brand_header.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_glass_card.dart';
import 'package:wanderstay/features/auth/presentation/widgets/sign_up_form_card.dart';

/// Email/password registration screen aligned with WanderStay's Material 3
/// glassmorphism design across Mobile Portrait, Short Landscape, Tablet Portrait,
/// and Tablet Landscape layouts.
///
/// Navigation on successful registration is driven automatically by
/// `SessionCubit` + `AppRouteGuard` (`/auth/sign-up` -> `/verify-email`).
class SignUpScreen extends StatelessWidget {
  /// Creates the [SignUpScreen].
  const SignUpScreen({this.redirectFrom, super.key});

  /// Optional validated destination preserved when switching to sign-in.
  final String? redirectFrom;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<SignUpCubit>(
          create: (_) => Injection.getIt<SignUpCubit>(),
        ),
        BlocProvider<SocialAuthCubit>(
          create: (_) => Injection.getIt<SocialAuthCubit>(),
        ),
      ],
      child: _SignUpView(redirectFrom: redirectFrom),
    );
  }
}

class _SignUpView extends StatefulWidget {
  const _SignUpView({this.redirectFrom});

  final String? redirectFrom;

  @override
  State<_SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<_SignUpView> {
  static const double _mobileCardMaxWidth = 440.0;
  static const double _tabletPortraitMaxWidth = 520.0;
  static const double _tabletLandscapeFormMaxWidth = 460.0;
  static const int _landscapeHeroFlex = 5;
  static const int _landscapeFormFlex = 6;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  bool _submittedOnce = false;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => _openLegal(LegalDocument.terms);
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => _openLegal(LegalDocument.privacy);
  }

  @override
  void dispose() {
    LoadingOverlay.hide();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _clearFieldFocus() {
    _nameFocus.unfocus();
    _emailFocus.unfocus();
    _passwordFocus.unfocus();
    context.unfocusKeyboard();
  }

  void _handleBack() {
    if (context.read<SignUpCubit>().state.isSubmitting ||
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

  Future<void> _openLegal(LegalDocument document) async {
    _clearFieldFocus();
    await context.appNavigator.push<void>(
      AppRouteNames.legal,
      pathParameters: <String, String>{'document': document.routeParam},
      transition: const AppSlideTransition(AppSlideDirection.fromBottom),
    );
    if (mounted) {
      _clearFieldFocus();
    }
  }

  void _goToSignIn({bool prefillEmail = false, String? explicitEmail}) {
    _clearFieldFocus();
    final String? from = widget.redirectFrom;
    final String candidateEmail =
        (explicitEmail ?? _emailController.text).trim().toLowerCase();
    context.appNavigator.pushReplacement<void>(
      AppRouteNames.signIn,
      transition: const AppFadeTransition(),
      payload:
          (prefillEmail || explicitEmail != null) && candidateEmail.isNotEmpty
              ? candidateEmail
              : null,
      queryParameters: (from != null && from.isNotEmpty)
          ? <String, dynamic>{AppRoutes.fromQueryParam: from}
          : const <String, dynamic>{},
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

  Future<void> _onSubmit(AppLocalizations l10n) async {
    if (!_submittedOnce) {
      setState(() => _submittedOnce = true);
    }

    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      if (AppValidators.fullName(_nameController.text, l10n) != null) {
        _nameFocus.requestFocus();
      } else if (AppValidators.email(_emailController.text, l10n) != null) {
        _emailFocus.requestFocus();
      } else {
        _passwordFocus.requestFocus();
      }
      return;
    }

    _clearFieldFocus();
    final OverlayState overlay = Overlay.of(context);
    final String successMessage = l10n.signUpSuccessToast;
    final bool ok = await context.read<SignUpCubit>().submit(
          SignUpParams(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          ),
          languageCode: Localizations.localeOf(context).languageCode,
        );
    if (ok && overlay.mounted) {
      MessageUtils.showSuccessToastWithOverlay(overlay, successMessage);
    }
  }

  SignUpFormCard _buildFormCard(
    SignUpState state,
    SocialAuthState socialState,
    AppLocalizations l10n, {
    bool isTablet = false,
    bool isCompactShort = false,
  }) {
    return SignUpFormCard(
      formKey: _formKey,
      submittedOnce: _submittedOnce,
      state: state,
      socialState: socialState,
      l10n: l10n,
      nameController: _nameController,
      emailController: _emailController,
      passwordController: _passwordController,
      nameFocus: _nameFocus,
      emailFocus: _emailFocus,
      passwordFocus: _passwordFocus,
      termsRecognizer: _termsRecognizer,
      privacyRecognizer: _privacyRecognizer,
      validateName: (String? v) => AppValidators.fullName(v, l10n),
      validateEmail: (String? v) => AppValidators.email(v, l10n),
      validatePassword: (String? v) => AppValidators.password(v, l10n),
      onSubmit: () => _onSubmit(l10n),
      onGoogleTap: () => _onGoogleTap(l10n),
      onContactSupport: () => _showDisabledSupportMessage(l10n),
      onGoToSignIn: () => _goToSignIn(),
      onGoToSignInWithEmail: () => _goToSignIn(prefillEmail: true),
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
          } else if (!context.read<SignUpCubit>().state.isSubmitting) {
            context.hideLoading();
          }

          if (socialState.isAccountDisabled) {
            _showDisabledSupportMessage(l10n);
          }

          if (socialState.status == SocialAuthStatus.accountExists) {
            final String? pendingEmail = socialState.pendingEmail;
            context.read<SocialAuthCubit>().clearAccountExistsNavigation();
            _goToSignIn(explicitEmail: pendingEmail);
          }
        },
        builder: (BuildContext context, SocialAuthState socialState) {
          return BlocConsumer<SignUpCubit, SignUpState>(
            listenWhen: (SignUpState previous, SignUpState current) =>
                previous.isSubmitting != current.isSubmitting,
            listener: (BuildContext context, SignUpState state) {
              if (state.isSubmitting) {
                context.showLoading(message: l10n.creatingAccount);
              } else if (!socialState.isBusy) {
                context.hideLoading();
              }
            },
            builder: (BuildContext context, SignUpState state) {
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
                    l10n.signUpHeroTagline,
                    style: context.textTheme.headlineMedium?.copyWith(
                      color: glass.onPhoto,
                    ),
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),
                  Text(
                    l10n.signUpHeroBody,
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
