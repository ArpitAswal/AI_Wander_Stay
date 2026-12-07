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
import 'package:wanderstay/features/auth/domain/entities/sign_up_params.dart';
import 'package:wanderstay/features/auth/domain/rules/password_policy.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_state.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_glass_card.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_header.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:wanderstay/features/auth/presentation/widgets/password_strength_checklist.dart';

/// Email/password registration screen aligned with the Stitch Mobile Portrait
/// and Tablet Landscape glassmorphism layouts.
///
/// Navigation on successful registration is driven automatically by
/// `SessionCubit` + `AppRouteGuard` (`/auth/sign-up` -> `/verify-email`).
class SignUpScreen extends StatelessWidget {
  /// Creates the [SignUpScreen].
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SignUpCubit>(
      create: (_) => Injection.getIt<SignUpCubit>(),
      child: const _SignUpView(),
    );
  }
}

class _SignUpView extends StatefulWidget {
  const _SignUpView();

  @override
  State<_SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<_SignUpView> {
  static const double _tabletPortraitMaxWidth = 520.0;
  static const double _tabletLandscapeFormMaxWidth = 460.0;
  static const int _landscapeHeroFlex = 5;
  static const int _landscapeFormFlex = 6;
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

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

  void _openLegal(LegalDocument document) {
    context.unfocusKeyboard();
    context.appNavigator.push<void>(
      AppRouteNames.legal,
      pathParameters: <String, String>{'document': document.routeParam},
      transition: const AppSlideTransition(AppSlideDirection.fromBottom),
    );
  }

  void _goToSignIn() {
    context.unfocusKeyboard();
    context.appNavigator.pushReplacement<void>(AppRouteNames.signIn);
  }

  String? _validateName(String? value, AppLocalizations l10n) {
    if (value == null || value.trim().isEmpty) {
      return l10n.nameRequiredError;
    }
    return null;
  }

  String? _validateEmail(String? value, AppLocalizations l10n) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return l10n.emailRequiredError;
    if (!_emailRegex.hasMatch(trimmed)) return l10n.emailInvalidError;
    return null;
  }

  String? _validatePassword(String? value, AppLocalizations l10n) {
    if (!PasswordPolicy.evaluate(value ?? '').isValid) {
      return l10n.passwordInvalidError;
    }
    return null;
  }

  void _onSubmit(AppLocalizations l10n) {
    if (!_submittedOnce) {
      setState(() => _submittedOnce = true);
    }

    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      if (_validateName(_nameController.text, l10n) != null) {
        _nameFocus.requestFocus();
      } else if (_validateEmail(_emailController.text, l10n) != null) {
        _emailFocus.requestFocus();
      } else {
        _passwordFocus.requestFocus();
      }
      return;
    }

    context.unfocusKeyboard();
    context.read<SignUpCubit>().submit(
          SignUpParams(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);

    return BlocBuilder<SignUpCubit, SignUpState>(
      builder: (BuildContext context, SignUpState state) {
        final Widget formCard = AuthGlassCard(
          child: _SignUpFormContent(
            formKey: _formKey,
            submittedOnce: _submittedOnce,
            state: state,
            l10n: l10n,
            nameController: _nameController,
            emailController: _emailController,
            passwordController: _passwordController,
            nameFocus: _nameFocus,
            emailFocus: _emailFocus,
            passwordFocus: _passwordFocus,
            termsRecognizer: _termsRecognizer,
            privacyRecognizer: _privacyRecognizer,
            validateName: (String? v) => _validateName(v, l10n),
            validateEmail: (String? v) => _validateEmail(v, l10n),
            validatePassword: (String? v) => _validatePassword(v, l10n),
            onSubmit: () => _onSubmit(l10n),
            onGoToSignIn: _goToSignIn,
          ),
        );

        // Tablet / wide landscape two-pane split matching Stitch Tablet Landscape.
        if (context.isLandscape && !context.isCompact) {
          return Scaffold(
            body: AuthBackdrop(
              child: Row(
                children: <Widget>[
                  Expanded(
                    flex: _landscapeHeroFlex,
                    child: _LandscapeBrandPane(l10n: l10n),
                  ),
                  Expanded(
                    flex: _landscapeFormFlex,
                    child: SafeArea(
                      left: false,
                      child: Center(
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          padding:
                              const EdgeInsets.all(AppConstants.pagePadding),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: _tabletLandscapeFormMaxWidth,
                            ),
                            child: formCard,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Mobile Portrait & Tablet Portrait centered scrollable glass card.
        return Scaffold(
          body: AuthBackdrop(
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.all(AppConstants.pagePadding),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _tabletPortraitMaxWidth,
                    ),
                    child: formCard,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SignUpFormContent extends StatelessWidget {
  const _SignUpFormContent({
    required this.formKey,
    required this.submittedOnce,
    required this.state,
    required this.l10n,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.nameFocus,
    required this.emailFocus,
    required this.passwordFocus,
    required this.termsRecognizer,
    required this.privacyRecognizer,
    required this.validateName,
    required this.validateEmail,
    required this.validatePassword,
    required this.onSubmit,
    required this.onGoToSignIn,
  });

  final GlobalKey<FormState> formKey;
  final bool submittedOnce;
  final SignUpState state;
  final AppLocalizations l10n;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final FocusNode nameFocus;
  final FocusNode emailFocus;
  final FocusNode passwordFocus;
  final TapGestureRecognizer termsRecognizer;
  final TapGestureRecognizer privacyRecognizer;
  final String? Function(String?) validateName;
  final String? Function(String?) validateEmail;
  final String? Function(String?) validatePassword;
  final VoidCallback onSubmit;
  final VoidCallback onGoToSignIn;

  @override
  Widget build(BuildContext context) {
    final bool enabled = !state.isSubmitting;
    final SignUpCubit cubit = context.read<SignUpCubit>();

    return AutofillGroup(
      child: Form(
        key: formKey,
        autovalidateMode: submittedOnce
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AuthHeader(
              title: l10n.signUpTitle,
              subtitle: l10n.signUpSubtitle,
            ),
            const SizedBox(height: AppConstants.pagePadding),
            AuthTextField(
              controller: nameController,
              focusNode: nameFocus,
              labelText: l10n.fullNameLabel,
              prefixIcon: Icons.person_outline,
              enabled: enabled,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.name],
              validator: validateName,
            ),
            const SizedBox(height: AppConstants.sectionSpacing),
            AuthTextField(
              controller: emailController,
              focusNode: emailFocus,
              labelText: l10n.emailLabel,
              prefixIcon: Icons.mail_outline,
              enabled: enabled,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.email],
              errorText: state.emailError,
              validator: validateEmail,
              onChanged: (_) => cubit.clearEmailError(),
            ),
            if (state.isEmailInUse)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: enabled ? onGoToSignIn : null,
                  child: Text(l10n.logIn),
                ),
              ),
            const SizedBox(height: AppConstants.sectionSpacing),
            AuthTextField(
              controller: passwordController,
              focusNode: passwordFocus,
              labelText: l10n.passwordLabel,
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              enabled: enabled,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.newPassword],
              errorText: state.passwordError,
              validator: validatePassword,
              onChanged: (_) => cubit.clearPasswordError(),
              onFieldSubmitted: (_) => onSubmit(),
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            PasswordStrengthChecklist(passwordController: passwordController),
            if (state.bannerMessage != null) ...<Widget>[
              const SizedBox(height: AppConstants.sectionSpacing),
              _ErrorBanner(
                message: state.bannerMessage!,
                retryLabel: state.isRetryable ? l10n.retry : null,
                onRetry: state.isRetryable && enabled ? onSubmit : null,
              ),
            ],
            const SizedBox(height: AppConstants.pagePadding),
            ElevatedButton(
              onPressed: enabled ? onSubmit : null,
              child: state.isSubmitting
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.colorScheme.onPrimary,
                      ),
                    )
                  : Text(l10n.signUpTitle),
            ),
            const SizedBox(height: AppConstants.sectionSpacing),
            Text.rich(
              TextSpan(
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
                children: <InlineSpan>[
                  TextSpan(text: l10n.legalPrefix),
                  TextSpan(
                    text: l10n.termsOfService,
                    style: TextStyle(
                      color: context.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: termsRecognizer,
                  ),
                  TextSpan(text: l10n.legalAnd),
                  TextSpan(
                    text: l10n.privacyPolicy,
                    style: TextStyle(
                      color: context.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: privacyRecognizer,
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.sectionSpacing),
            Row(
              children: <Widget>[
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.sectionSpacing,
                  ),
                  child: Text(
                    l10n.orDivider,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: AppConstants.sectionSpacing),
            // Phase 3 will wire native Google Sign-In; UI-only button for now.
            OutlinedButton.icon(
              onPressed: enabled ? () {} : null,
              icon: const Icon(Icons.g_mobiledata, size: 24),
              label: Text(l10n.continueWithGoogle),
            ),
            const SizedBox(height: AppConstants.sectionSpacing),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  l10n.alreadyHaveAccount,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                TextButton(
                  onPressed: enabled ? onGoToSignIn : null,
                  child: Text(l10n.logIn),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    required this.message,
    this.retryLabel,
    this.onRetry,
  });

  final String message;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.sectionSpacing,
        vertical: AppConstants.itemSpacing,
      ),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(AppConstants.snackBarRadius),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.error_outline, color: scheme.onErrorContainer, size: 20),
          const SizedBox(width: AppConstants.itemSpacing),
          Expanded(
            child: Text(
              message,
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onErrorContainer,
              ),
            ),
          ),
          if (retryLabel != null && onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text(retryLabel!),
            ),
        ],
      ),
    );
  }
}

class _LandscapeBrandPane extends StatelessWidget {
  const _LandscapeBrandPane({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(
          AppAssets.onboardingFirst,
          fit: BoxFit.cover,
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: context.glassTheme.photoScrim,
          ),
        ),
        SafeArea(
          right: false,
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.pagePadding * 1.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Text(
                  l10n.appTitle,
                  style: context.textTheme.titleMedium?.copyWith(
                    color: context.glassTheme.onPhoto,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppConstants.itemSpacing),
                Text(
                  l10n.signUpHeroTagline,
                  style: context.textTheme.headlineMedium?.copyWith(
                    color: context.glassTheme.onPhoto,
                  ),
                ),
                const SizedBox(height: AppConstants.itemSpacing),
                Text(
                  l10n.signUpHeroBody,
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: context.glassTheme.onPhoto.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
