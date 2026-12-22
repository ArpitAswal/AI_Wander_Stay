import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_text_field.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_up_state.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_state.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_legal_notice.dart';
import 'package:wanderstay/features/auth/presentation/widgets/password_strength_checklist.dart';
import 'package:wanderstay/features/auth/presentation/widgets/social_auth_section.dart';

/// Registration form card rendered inside [SignUpScreen].
///
/// Encapsulates the name/email/password inputs, live password checklist,
/// inline error banner, primary CTA, legal notice, Google sign-in option, and
/// login redirect without holding navigation or responsive layout state.
class SignUpFormCard extends StatelessWidget {
  /// Creates a [SignUpFormCard].
  const SignUpFormCard({
    required this.formKey,
    required this.submittedOnce,
    required this.state,
    required this.socialState,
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
    required this.onGoogleTap,
    required this.onContactSupport,
    required this.onGoToSignIn,
    this.onGoToSignInWithEmail,
    this.isTablet = false,
    this.isCompactShort = false,
    super.key,
  });

  /// Form key owned by the parent screen for submit-time validation.
  final GlobalKey<FormState> formKey;

  /// Enables per-keystroke revalidation only after the first submit attempt.
  final bool submittedOnce;

  /// Current [SignUpCubit] state.
  final SignUpState state;

  /// Current [SocialAuthCubit] state.
  final SocialAuthState socialState;

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Controller for the user's full name.
  final TextEditingController nameController;

  /// Controller for the user's email address.
  final TextEditingController emailController;

  /// Controller for the user's password.
  final TextEditingController passwordController;

  /// Focus node for the full-name input.
  final FocusNode nameFocus;

  /// Focus node for the email input.
  final FocusNode emailFocus;

  /// Focus node for the password input.
  final FocusNode passwordFocus;

  /// Tap recognizer for the Terms of Service link.
  final TapGestureRecognizer termsRecognizer;

  /// Tap recognizer for the Privacy Policy link.
  final TapGestureRecognizer privacyRecognizer;

  /// Full-name validator.
  final String? Function(String?) validateName;

  /// Email validator.
  final String? Function(String?) validateEmail;

  /// Password validator.
  final String? Function(String?) validatePassword;

  /// Triggered when submitting the email/password registration form.
  final VoidCallback onSubmit;

  /// Triggered when tapping `"Continue with Google"`.
  final VoidCallback onGoogleTap;

  /// Triggered when tapping `"Contact support"` on disabled account errors.
  final VoidCallback onContactSupport;

  /// Triggered when navigating to the login screen.
  final VoidCallback onGoToSignIn;

  /// Triggered from `emailAlreadyInUse` to navigate with the typed email prefilled.
  final VoidCallback? onGoToSignInWithEmail;

  /// Enables tablet typography scale and spacing.
  final bool isTablet;

  /// Compacts vertical spacing on short landscape viewports.
  final bool isCompactShort;

  @override
  Widget build(BuildContext context) {
    final bool enabled = !state.isSubmitting && !socialState.isBusy;
    final ColorScheme scheme = context.colorScheme;
    final SignUpCubit cubit = context.read<SignUpCubit>();
    final double fieldGap = isCompactShort
        ? AppConstants.itemSpacing * 1.5
        : AppConstants.sectionSpacing;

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
            Text(
              l10n.signUpTitle,
              style: (isTablet
                      ? context.textTheme.headlineMedium
                      : context.textTheme.headlineSmall)
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(
              height: isTablet
                  ? AppConstants.itemSpacing
                  : AppConstants.itemSpacing / 2,
            ),
            Text(
              l10n.signUpSubtitle,
              style: (isTablet
                      ? context.textTheme.bodyLarge
                      : context.textTheme.bodyMedium)
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            SizedBox(
              height: isTablet
                  ? AppConstants.pagePadding
                  : AppConstants.sectionSpacing,
            ),
            AppTextField(
              controller: nameController,
              focusNode: nameFocus,
              labelText: l10n.fullNameLabel,
              hintText: l10n.fullNameHint,
              prefixIcon: const Icon(Icons.person_outline),
              enabled: enabled,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.name],
              validator: validateName,
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: emailController,
              focusNode: emailFocus,
              labelText: l10n.emailLabel,
              hintText: l10n.emailHint,
              prefixIcon: const Icon(Icons.mail_outline),
              enabled: enabled,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.email],
              errorText: state.emailErrorKey != null
                  ? AppLocalization.resolveAuthError(l10n, state.emailErrorKey!)
                  : null,
              validator: validateEmail,
              onChanged: (_) => cubit.clearEmailError(),
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: passwordController,
              focusNode: passwordFocus,
              labelText: l10n.passwordLabel,
              hintText: l10n.passwordHint,
              prefixIcon: const Icon(Icons.lock_outline),
              isPassword: true,
              enabled: enabled,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.newPassword],
              errorText: state.passwordErrorKey != null
                  ? AppLocalization.resolveAuthError(
                      l10n,
                      state.passwordErrorKey!,
                    )
                  : null,
              validator: validatePassword,
              onChanged: (_) => cubit.clearPasswordError(),
              onFieldSubmitted: (_) => onSubmit(),
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            PasswordStrengthChecklist(passwordController: passwordController),
            if (state.bannerErrorKey != null) ...<Widget>[
              SizedBox(height: fieldGap),
              AuthErrorBanner(
                message: AppLocalization.resolveAuthError(
                    l10n, state.bannerErrorKey!),
                actionLabel: state.isRetryable ? l10n.retry : null,
                onAction: state.isRetryable && enabled ? onSubmit : null,
              ),
            ],
            SizedBox(
              height: isTablet
                  ? AppConstants.pagePadding
                  : AppConstants.sectionSpacing,
            ),
            context.themedElevatedButton(
              onPressed: enabled ? onSubmit : null,
              label: l10n.signUpTitle,
            ),
            SizedBox(height: fieldGap),
            AuthLegalNotice(
              l10n: l10n,
              termsRecognizer: termsRecognizer,
              privacyRecognizer: privacyRecognizer,
            ),
            SizedBox(height: fieldGap),
            Row(
              children: <Widget>[
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.sectionSpacing,
                  ),
                  child: Text(
                    l10n.orDivider,
                    style: (isTablet
                            ? context.textTheme.bodyMedium
                            : context.textTheme.bodySmall)
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            SizedBox(height: fieldGap),
            SocialAuthSection(
              l10n: l10n,
              socialState: socialState,
              enabled: enabled,
              onGoogleTap: onGoogleTap,
              onContactSupport: onContactSupport,
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  l10n.alreadyHaveAccount,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                context.themedTextButton(
                  onPressed: enabled
                      ? (state.isEmailInUse
                          ? (onGoToSignInWithEmail ?? onGoToSignIn)
                          : onGoToSignIn)
                      : null,
                  label: l10n.logIn,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.itemSpacing,
                    vertical: AppConstants.itemSpacing / 2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
