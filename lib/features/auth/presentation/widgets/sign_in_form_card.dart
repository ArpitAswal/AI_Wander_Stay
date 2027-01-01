import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_text_field.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/sign_in_state.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_state.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:wanderstay/features/auth/presentation/widgets/social_auth_section.dart';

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
    required this.socialState,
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
    required this.onCancelPendingLink,
    required this.onContactSupport,
    required this.onGoToSignUp,
    this.showBookingContextChip = false,
    this.onBiometricTap,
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

  /// Current [SocialAuthCubit] state.
  final SocialAuthState socialState;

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

  /// Triggered when dismissing the pending Google link banner.
  final VoidCallback onCancelPendingLink;

  /// Triggered when tapping `"Contact support"` on disabled-account errors.
  final VoidCallback onContactSupport;

  /// Triggered when switching to the registration screen.
  final VoidCallback onGoToSignUp;

  /// Shows `"Log in to continue booking"` chip when opened with a `from` target.
  final bool showBookingContextChip;

  /// Triggered when tapping `"Sign in with Biometrics"` if saved on this device.
  final VoidCallback? onBiometricTap;

  /// Enables tablet typography scale and spacing.
  final bool isTablet;

  /// Compacts vertical spacing on short landscape viewports.
  final bool isCompactShort;

  @override
  Widget build(BuildContext context) {
    final bool enabled = !state.isSubmitting && !socialState.isBusy;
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
            if (state.pendingLinkEmail != null) ...<Widget>[
              const SizedBox(height: AppConstants.itemSpacing * 1.5),
              _PendingLinkBanner(
                email: state.pendingLinkEmail!,
                l10n: l10n,
                enabled: enabled,
                onCancel: onCancelPendingLink,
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
              readOnly: !enabled,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.email],
              errorText: state.emailErrorKey != null
                  ? AppLocalization.resolveAuthError(l10n, state.emailErrorKey!)
                  : null,
              validator: validateEmail,
              onChanged: (String value) {
                cubit.clearEmailError();
                if (state.pendingLinkEmail != null &&
                    value.trim().toLowerCase() !=
                        state.pendingLinkEmail!.trim().toLowerCase()) {
                  cubit.cancelPendingLink();
                }
              },
            ),
            SizedBox(height: fieldGap),
            AppTextField(
              controller: passwordController,
              focusNode: passwordFocus,
              labelText: l10n.passwordLabel,
              hintText: l10n.passwordHint,
              prefixIcon: const Icon(Icons.lock_outline),
              isPassword: true,
              readOnly: !enabled,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.password],
              errorText: state.passwordErrorKey != null
                  ? AppLocalization.resolveAuthError(
                      l10n,
                      state.passwordErrorKey!,
                    )
                  : null,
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
            if (state.bannerErrorKey != null) ...<Widget>[
              const SizedBox(height: AppConstants.itemSpacing),
              AuthErrorBanner(
                message: AppLocalization.resolveAuthError(
                    l10n, state.bannerErrorKey!),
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
            if (state.savedBiometricAccount != null &&
                state.savedBiometricAccount!.canQuickSignIn &&
                onBiometricTap != null) ...<Widget>[
              const SizedBox(height: AppConstants.itemSpacing * 1.25),
              context.themedOutlinedButton(
                onPressed: enabled ? onBiometricTap : null,
                icon: const Icon(Icons.fingerprint_rounded),
                label: l10n.biometricQuickSignInCta,
              ),
              const SizedBox(height: AppConstants.itemSpacing / 2),
              Text(
                l10n.biometricQuickSignInAccount(
                  state.savedBiometricAccount!.label,
                ),
                textAlign: TextAlign.center,
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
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

class _PendingLinkBanner extends StatelessWidget {
  const _PendingLinkBanner({
    required this.email,
    required this.l10n,
    required this.enabled,
    required this.onCancel,
  });

  final String email;
  final AppLocalizations l10n;
  final bool enabled;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.sectionSpacing * 0.75,
        vertical: AppConstants.itemSpacing,
      ),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius / 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.link,
            size: 18,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: AppConstants.itemSpacing),
          Expanded(
            child: Text(
              l10n.pendingLinkBannerMessage(email),
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSecondaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: AppConstants.itemSpacing / 2),
          context.themedTextButton(
            onPressed: enabled ? onCancel : null,
            label: l10n.cancel,
            foregroundColor: scheme.onSecondaryContainer,
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.itemSpacing,
              vertical: AppConstants.itemSpacing / 2,
            ),
          ),
        ],
      ),
    );
  }
}
