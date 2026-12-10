import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/email_verification_state.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/resend_cooldown_timer.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_glass_card.dart';

/// Frosted Material 3 card presenting the email verification prompt, status
/// live region, resend cooldown, 3-minute spam hint, and secondary actions.
class EmailVerificationCard extends StatelessWidget {
  /// Creates an [EmailVerificationCard].
  const EmailVerificationCard({
    required this.state,
    required this.l10n,
    required this.onCheckVerified,
    required this.onResendEmail,
    required this.onRetryNotice,
    required this.onContinueBrowsing,
    required this.onUseDifferentEmail,
    this.showBookingContextChip = false,
    this.isTablet = false,
    this.isCompactShort = false,
    super.key,
  });

  /// Current verification cubit state.
  final EmailVerificationState state;

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Invoked when tapping `"I've verified"`.
  final VoidCallback onCheckVerified;

  /// Invoked when tapping `"Resend email"`.
  final VoidCallback onResendEmail;

  /// Invoked when tapping `"Retry"` on a retryable inline error notice.
  final VoidCallback onRetryNotice;

  /// Invoked when tapping `"Continue browsing"`.
  final VoidCallback onContinueBrowsing;

  /// Invoked when tapping `"Use a different email"`.
  final VoidCallback onUseDifferentEmail;

  /// Displays the `"Verify to continue booking"` chip when `from` was supplied.
  final bool showBookingContextChip;

  /// Uses tablet typography spacing when `true`.
  final bool isTablet;

  /// Scales down the hero mail icon and vertical spacing on short viewports.
  final bool isCompactShort;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final double iconBadgeSize = isCompactShort ? 52.0 : 72.0;
    final double iconGlyphSize = isCompactShort ? 24.0 : 32.0;
    final double sectionGap = isCompactShort
        ? AppConstants.itemSpacing * 1.5
        : AppConstants.sectionSpacing;

    return AuthGlassCard(
      padding: EdgeInsets.all(
        isCompactShort ? AppConstants.sectionSpacing : AppConstants.pagePadding,
      ),
      child: Column(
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
            l10n.verifyEmailTitle,
            textAlign: TextAlign.center,
            style: (isTablet
                    ? context.textTheme.headlineMedium
                    : context.textTheme.headlineSmall)
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppConstants.itemSpacing),
          Text(
            l10n.verifyEmailSentPrefix,
            textAlign: TextAlign.center,
            style: (isTablet
                    ? context.textTheme.bodyLarge
                    : context.textTheme.bodyMedium)
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (state.email.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppConstants.itemSpacing * 0.75),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.sectionSpacing * 0.75,
                  vertical: AppConstants.itemSpacing * 0.5,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(AppConstants.chipRadius),
                ),
                child: Text(
                  state.email,
                  textAlign: TextAlign.center,
                  style: (isTablet
                          ? context.textTheme.bodyLarge
                          : context.textTheme.bodyMedium)
                      ?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppConstants.itemSpacing),
          Text(
            l10n.verifyEmailInstruction,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (showBookingContextChip) ...<Widget>[
            const SizedBox(height: AppConstants.sectionSpacing),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.sectionSpacing * 0.75,
                  vertical: AppConstants.itemSpacing * 0.75,
                ),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppConstants.chipRadius),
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
                        l10n.verifyEmailBookingContextChip,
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
          Semantics(
            liveRegion: true,
            container: true,
            child: _LiveStatusRegion(
              state: state,
              l10n: l10n,
              onRetry: onRetryNotice,
              topSpacing: sectionGap,
            ),
          ),
          SizedBox(height: sectionGap),
          context.themedElevatedButton(
            onPressed: state.isBusy ? null : onCheckVerified,
            label: l10n.verifyEmailPrimaryButton,
          ),
          const SizedBox(height: AppConstants.itemSpacing * 1.5),
          context.themedOutlinedButton(
            onPressed: state.canResend ? onResendEmail : null,
            label: state.cooldownRemainingSeconds > 0
                ? l10n.verifyEmailResendCooldownButton(
                    ResendCooldownTimer.formatCooldown(
                      state.cooldownRemainingSeconds,
                    ),
                  )
                : l10n.verifyEmailResendButton,
          ),
          const SizedBox(height: AppConstants.itemSpacing * 1.5),
          _HelpHintBanner(
            prominent: state.showProminentHelpHint,
            text: state.showProminentHelpHint
                ? l10n.verifyEmailProminentHint
                : l10n.verifyEmailSpamHint,
          ),
          SizedBox(height: sectionGap),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppConstants.itemSpacing,
            runSpacing: AppConstants.itemSpacing / 2,
            children: <Widget>[
              context.themedTextButton(
                onPressed: state.isBusy ? null : onContinueBrowsing,
                label: l10n.continueBrowsing,
              ),
              context.themedTextButton(
                onPressed: state.isBusy ? null : onUseDifferentEmail,
                label: l10n.useDifferentEmail,
                foregroundColor: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LiveStatusRegion extends StatelessWidget {
  const _LiveStatusRegion({
    required this.state,
    required this.l10n,
    required this.onRetry,
    required this.topSpacing,
  });

  final EmailVerificationState state;
  final AppLocalizations l10n;
  final VoidCallback onRetry;
  final double topSpacing;

  @override
  Widget build(BuildContext context) {
    final EmailVerificationNoticeKind? kind = state.noticeKind;
    if (kind == null || kind == EmailVerificationNoticeKind.sent) {
      return const SizedBox.shrink();
    }

    final String message = switch (kind) {
      EmailVerificationNoticeKind.sent => l10n.verifyEmailStatusSent,
      EmailVerificationNoticeKind.notVerifiedYet => l10n.verifyEmailNotVerified,
      EmailVerificationNoticeKind.tooManyRequests =>
        l10n.verifyEmailTooManyRequests,
      EmailVerificationNoticeKind.networkError => l10n.verifyEmailNetworkError,
      EmailVerificationNoticeKind.genericError => l10n.verifyEmailGenericError,
      EmailVerificationNoticeKind.discardFailed =>
        l10n.verifyEmailDiscardFailed,
    };

    if (state.noticeType == EmailVerificationNoticeType.error) {
      return Padding(
        padding: EdgeInsets.only(top: topSpacing),
        child: AuthErrorBanner(
          message: message,
          actionLabel: state.isRetryable ? l10n.retry : null,
          onAction: state.isRetryable ? onRetry : null,
        ),
      );
    }

    final ColorScheme scheme = context.colorScheme;
    return Padding(
      padding: EdgeInsets.only(top: topSpacing),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.sectionSpacing,
          vertical: AppConstants.itemSpacing * 1.25,
        ),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(AppConstants.snackBarRadius),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.info_outline,
              size: 18,
              color: scheme.onSecondaryContainer,
            ),
            const SizedBox(width: AppConstants.itemSpacing),
            Expanded(
              child: Text(
                message,
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSecondaryContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpHintBanner extends StatelessWidget {
  const _HelpHintBanner({
    required this.prominent,
    required this.text,
  });

  final bool prominent;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    if (!prominent) {
      return Text(
        text,
        textAlign: TextAlign.center,
        style: context.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.sectionSpacing,
        vertical: AppConstants.itemSpacing * 1.25,
      ),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppConstants.snackBarRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.mark_email_read_outlined,
            size: 18,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: AppConstants.itemSpacing),
          Expanded(
            child: Text(
              text,
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSecondaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
