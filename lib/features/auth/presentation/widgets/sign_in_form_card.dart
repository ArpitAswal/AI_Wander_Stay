import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/widgets/app_text_field.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_state.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:wanderstay/features/auth/presentation/widgets/social_auth_button.dart';

/// Sign-in form card rendered inside [SignInScreen].
///
/// Hosts optional booking-redirect context chip, email/password inputs with
/// autofill hints, `"Forgot password?"` button, contextual error banners,
/// primary `"Log in"` CTA, Google social button, and `"New here? Sign up"` link.
class SignInFormCard extends StatelessWidget {
  /// Creates a [SignInFormCard].
  const SignInFormCard({
    required this.formKey,
    required this.submittedOnce,
    required this.state,
    required this.l10n,
    required this.emailController,
    required this.passwordController,
    required this.emailFocus,
    required this.passwordFocus,
    required this.validateEmail,
    required this.validatePassword,
    required this.onSubmit,
    required this.onRememberMeChanged,
    required this.onForgotPasswordTap,
    required this.onGoogleTap,
    required this.onContactSupport,
    required this.onGoToSignUp,
    this.showBookingContextChip = false,
    this.isTablet = false,
    this.isCompactShort = false,
    super.key,
  });

  /// Form key owned by the parent screen for submit-time validation.
  final GlobalKey<FormState> formKey;

  /// Enables per-keystroke revalidation after the first submit attempt.
  final bool submittedOnce;

  /// Current [SignInCubit] state.
  final SignInState state;

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Controller for the user's email address.
  final TextEditingController emailController;

  /// Controller for the user's password.
  final TextEditingController passwordController;

  /// Focus node for the email input.
  final FocusNode emailFocus;

  /// Focus node for the password input.
  final FocusNode passwordFocus;

  /// Email validator callback.
  final String? Function(String?) validateEmail;

  /// Password validator callback (required check only; no sign-up policy).
  final String? Function(String?) validatePassword;

  /// Triggered when submitting the sign-in form.
  final VoidCallback onSubmit;

  /// Triggered when toggling `"Remember me"`.
  final ValueChanged<bool> onRememberMeChanged;

  /// Triggered when tapping `"Forgot password?"`.
  final VoidCallback onForgotPasswordTap;

  /// Triggered when tapping `"Continue with Google"`.
  final VoidCallback onGoogleTap;

  /// Triggered when tapping `"Contact support"` on disabled-account errors.
  final VoidCallback onContactSupport;

  /// Triggered when switching to the registration screen.
  final VoidCallback onGoToSignUp;

  /// Shows `"Log in to continue booking"` chip when opened with a `from` target.
  final bool showBookingContextChip;

  /// Enables tablet typography scale and spacing.
  final bool isTablet;

  /// Compacts vertical spacing on short landscape viewports.
  final bool isCompactShort;

  @override
  Widget build(BuildContext context) {
    final bool enabled = !state.isSubmitting;
    final ColorScheme scheme = context.colorScheme;
    final SignInCubit cubit = context.read<SignInCubit>();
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
              l10n.logIn,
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
              l10n.signInSubtitle,
              style: (isTablet
                      ? context.textTheme.bodyLarge
                      : context.textTheme.bodyMedium)
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (showBookingContextChip) ...<Widget>[
              const SizedBox(height: AppConstants.itemSpacing * 1.5),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.sectionSpacing * 0.75,
                    vertical: AppConstants.itemSpacing * 0.75,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius:
                        BorderRadius.circular(AppConstants.chipRadius),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: scheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: AppConstants.itemSpacing),
                      Flexible(
                        child: Text(
                          l10n.signInBookingContextChip,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: scheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            SizedBox(
              height: isTablet
                  ? AppConstants.pagePadding
                  : AppConstants.sectionSpacing,
            ),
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
              errorText: state.emailError,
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
              autofillHints: const <String>[AutofillHints.password],
              errorText: state.passwordError,
              validator: validatePassword,
              onChanged: (_) => cubit.clearPasswordRelatedFeedback(),
              onFieldSubmitted: (_) => onSubmit(),
            ),
            const SizedBox(height: AppConstants.itemSpacing / 2),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppConstants.itemSpacing,
              runSpacing: 0,
              children: <Widget>[
                InkWell(
                  borderRadius: BorderRadius.circular(AppConstants.chipRadius),
                  onTap: enabled
                      ? () => onRememberMeChanged(!state.rememberMe)
                      : null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(
                        width: AppConstants.defaultIconSize,
                        height: AppConstants.defaultIconSize,
                        child: Checkbox(
                          value: state.rememberMe,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          onChanged: enabled
                              ? (bool? value) =>
                                  onRememberMeChanged(value ?? false)
                              : null,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      const SizedBox(width: AppConstants.itemSpacing / 2),
                      Text(
                        l10n.rememberMe,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                context.themedTextButton(
                  onPressed: enabled ? onForgotPasswordTap : null,
                  label: l10n.forgotPassword,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.itemSpacing / 2,
                    vertical: AppConstants.itemSpacing / 2,
                  ),
                ),
              ],
            ),
            if (state.bannerMessage != null) ...<Widget>[
              const SizedBox(height: AppConstants.itemSpacing),
              AuthErrorBanner(
                message: state.bannerMessage!,
                actionLabel: state.isRetryable
                    ? l10n.retry
                    : (state.isAccountDisabled ? l10n.contactSupport : null),
                onAction: !enabled
                    ? null
                    : (state.isRetryable
                        ? onSubmit
                        : (state.isAccountDisabled ? onContactSupport : null)),
              ),
            ],
            SizedBox(
              height: isTablet
                  ? AppConstants.pagePadding
                  : AppConstants.sectionSpacing,
            ),
            context.themedElevatedButton(
              onPressed: enabled ? onSubmit : null,
              label: l10n.logIn,
            ),
            SizedBox(height: fieldGap),
            Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Icon(
                  Icons.verified_user_outlined,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppConstants.itemSpacing),
                Flexible(
                  child: Text(
                    l10n.signInSecurityNote,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.start,
                  ),
                ),
              ],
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
            // Phase 3 will wire native Google Sign-In; no-op button for now.
            SocialAuthButton(
              assetPath: AppAssets.googleLogo,
              label: l10n.continueWithGoogle,
              onPressed: enabled ? onGoogleTap : null,
            ),
            const SizedBox(height: AppConstants.itemSpacing),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  l10n.newHerePrompt,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                context.themedTextButton(
                  onPressed: enabled ? onGoToSignUp : null,
                  label: l10n.signUpAction,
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
