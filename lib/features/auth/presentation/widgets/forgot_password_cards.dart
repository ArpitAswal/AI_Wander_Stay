import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_text_field.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/forgot_password_state.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/resend_cooldown_timer.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_error_banner.dart';

/// Email-entry request view inside [ForgotPasswordScreen]'s frosted card.
class ForgotPasswordRequestCard extends StatelessWidget {
  /// Creates a [ForgotPasswordRequestCard].
  const ForgotPasswordRequestCard({
    required this.formKey,
    required this.submittedOnce,
    required this.state,
    required this.l10n,
    required this.emailController,
    required this.emailFocus,
    required this.validateEmail,
    required this.onEmailChanged,
    required this.onSubmit,
    required this.onRetry,
    this.isTablet = false,
    this.isCompactShort = false,
    super.key,
  });

  /// Form key for client-side email validation on submit.
  final GlobalKey<FormState> formKey;

  /// Enables per-keystroke revalidation after the first submit attempt.
  final bool submittedOnce;

  /// Current [ForgotPasswordCubit] state.
  final ForgotPasswordState state;

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Local email controller owned by the parent screen state.
  final TextEditingController emailController;

  /// Focus node for the email field.
  final FocusNode emailFocus;

  /// Localized email validator callback.
  final String? Function(String?) validateEmail;

  /// Clears server-side errors when the user modifies the field.
  final VoidCallback onEmailChanged;

  /// Submits the reset request.
  final VoidCallback onSubmit;

  /// Retries after a retryable banner failure (e.g., network interruption).
  final VoidCallback onRetry;

  /// Enables tablet typography spacing.
  final bool isTablet;

  /// Compacts vertical spacing on short landscape windows.
  final bool isCompactShort;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final double sectionGap = isCompactShort
        ? AppConstants.itemSpacing * 1.5
        : AppConstants.sectionSpacing;

    return Form(
      key: formKey,
      autovalidateMode: submittedOnce
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            l10n.forgotPasswordTitle,
            style: (isTablet
                    ? context.textTheme.headlineMedium
                    : context.textTheme.headlineSmall)
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppConstants.itemSpacing / 2),
          Text(
            l10n.forgotPasswordSubtitle,
            style: (isTablet
                    ? context.textTheme.bodyLarge
                    : context.textTheme.bodyMedium)
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          SizedBox(height: sectionGap * 1.25),
          AppTextField(
            controller: emailController,
            focusNode: emailFocus,
            labelText: l10n.emailLabel,
            hintText: l10n.emailHint,
            prefixIcon: const Icon(Icons.mail_outline),
            errorText: state.emailErrorKey != null
                ? AppLocalization.resolveAuthError(l10n, state.emailErrorKey!)
                : null,
            enabled: !state.isBusy,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.email],
            validator: validateEmail,
            onChanged: (_) => onEmailChanged(),
            onFieldSubmitted: (_) {
              if (state.canSend) {
                onSubmit();
              }
            },
          ),
          _ForgotPasswordFeedback(
            state: state,
            l10n: l10n,
            onRetry: onRetry,
            topSpacing: sectionGap,
          ),
          SizedBox(height: sectionGap * 1.25),
          context.themedElevatedButton(
            onPressed: state.canSend ? onSubmit : null,
            label: state.cooldownRemainingSeconds > 0
                ? l10n.sendResetLinkCooldownButton(
                    ResendCooldownTimer.formatCooldown(
                      state.cooldownRemainingSeconds,
                    ),
                  )
                : l10n.sendResetLink,
          ),
        ],
      ),
    );
  }
}

/// Anti-enumeration `"Check your email"` view displayed after reset submission.
class ForgotPasswordSentCard extends StatelessWidget {
  /// Creates a [ForgotPasswordSentCard].
  const ForgotPasswordSentCard({
    required this.state,
    required this.l10n,
    required this.onResend,
    required this.onRetry,
    required this.onTryDifferentEmail,
    required this.onBackToLogin,
    this.isTablet = false,
    this.isCompactShort = false,
    super.key,
  });

  /// Current [ForgotPasswordCubit] state.
  final ForgotPasswordState state;

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Resends the password-reset email and restarts the 60s cooldown.
  final VoidCallback onResend;

  /// Retries after a retryable resend error.
  final VoidCallback onRetry;

  /// Returns to the request form (preserving active cooldown).
  final VoidCallback onTryDifferentEmail;

  /// Returns to `SignInScreen`.
  final VoidCallback onBackToLogin;

  /// Enables tablet typography spacing.
  final bool isTablet;

  /// Scales down the hero mail badge and vertical gaps on short viewports.
  final bool isCompactShort;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final double iconBadgeSize = isCompactShort ? 52.0 : 72.0;
    final double iconGlyphSize = isCompactShort ? 24.0 : 32.0;
    final double sectionGap = isCompactShort
        ? AppConstants.itemSpacing * 1.5
        : AppConstants.sectionSpacing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Center(
          child: Container(
            width: iconBadgeSize,
            height: iconBadgeSize,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.mark_email_unread_outlined,
              size: iconGlyphSize,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ),
        SizedBox(height: sectionGap),
        Text(
          l10n.forgotPasswordSentTitle,
          textAlign: TextAlign.center,
          style: (isTablet
                  ? context.textTheme.headlineMedium
                  : context.textTheme.headlineSmall)
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppConstants.itemSpacing),
        Text.rich(
          TextSpan(
            style: (isTablet
                    ? context.textTheme.bodyLarge
                    : context.textTheme.bodyMedium)
                ?.copyWith(color: scheme.onSurfaceVariant),
            children: <InlineSpan>[
              TextSpan(text: l10n.forgotPasswordSentPrefix),
              TextSpan(
                text: state.submittedEmail,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              TextSpan(text: l10n.forgotPasswordSentSuffix),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        _ForgotPasswordFeedback(
          state: state,
          l10n: l10n,
          onRetry: onRetry,
          topSpacing: sectionGap,
        ),
        SizedBox(height: sectionGap),
        context.themedOutlinedButton(
          onPressed: state.canSend ? onResend : null,
          label: state.cooldownRemainingSeconds > 0
              ? l10n.verifyEmailResendCooldownButton(
                  ResendCooldownTimer.formatCooldown(
                    state.cooldownRemainingSeconds,
                  ),
                )
              : l10n.verifyEmailResendButton,
        ),
        const SizedBox(height: AppConstants.itemSpacing),
        Text(
          l10n.verifyEmailSpamHint,
          textAlign: TextAlign.center,
          style: context.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppConstants.itemSpacing),
        Center(
          child: context.themedTextButton(
            onPressed: state.isBusy ? null : onTryDifferentEmail,
            label: l10n.tryDifferentEmail,
          ),
        ),
        SizedBox(height: sectionGap / 2),
        context.themedElevatedButton(
          onPressed: state.isBusy ? null : onBackToLogin,
          label: l10n.backToLogIn,
        ),
      ],
    );
  }
}

class _ForgotPasswordFeedback extends StatelessWidget {
  const _ForgotPasswordFeedback({
    required this.state,
    required this.l10n,
    required this.onRetry,
    required this.topSpacing,
  });

  final ForgotPasswordState state;
  final AppLocalizations l10n;
  final VoidCallback onRetry;
  final double topSpacing;

  @override
  Widget build(BuildContext context) {
    final ForgotPasswordBannerKind? kind = state.bannerKind;
    if (kind == null) {
      return const SizedBox.shrink();
    }

    final String message = switch (kind) {
      ForgotPasswordBannerKind.tooManyRequests =>
        l10n.verifyEmailTooManyRequests,
      ForgotPasswordBannerKind.networkError => l10n.verifyEmailNetworkError,
      ForgotPasswordBannerKind.genericError => l10n.verifyEmailGenericError,
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: EdgeInsets.only(top: topSpacing),
        child: AuthErrorBanner(
          message: message,
          actionLabel: state.isRetryable ? l10n.retry : null,
          onAction: state.isRetryable ? onRetry : null,
        ),
      ),
    );
  }
}
