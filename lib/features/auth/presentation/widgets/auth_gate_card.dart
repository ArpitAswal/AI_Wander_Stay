import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/storage/biometric_credential_store.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_state.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_legal_notice.dart';
import 'package:wanderstay/features/auth/presentation/widgets/social_auth_section.dart';

/// Action card content rendered inside the authentication gate (`AuthScreen`).
///
/// Hosts Google Sign-In first (with Apple deferred/commented out for Android),
/// `"Continue with email"`, `"New to WanderStay? Create account"`, legal consent
/// links, and `"Continue as guest"`.
class AuthGateCard extends StatelessWidget {
  /// Creates an [AuthGateCard].
  const AuthGateCard({
    required this.l10n,
    required this.socialState,
    required this.onGoogleTap,
    required this.onContactSupport,
    required this.onEmailTap,
    required this.onCreateAccountTap,
    required this.onGuestTap,
    required this.termsRecognizer,
    required this.privacyRecognizer,
    this.showGuestButton = true,
    this.isTablet = false,
    this.savedBiometricAccount,
    this.isBiometricBusy = false,
    this.onBiometricTap,
    super.key,
  });

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Active state of `SocialAuthCubit`.
  final SocialAuthState socialState;

  /// Triggered when tapping `"Continue with Google"` (or Retry on network error).
  final VoidCallback onGoogleTap;

  /// Triggered when tapping `"Contact support"` on disabled account errors.
  final VoidCallback onContactSupport;

  /// Triggered when tapping `"Continue with email"`.
  final VoidCallback onEmailTap;

  /// Triggered when tapping `"Create account"`.
  final VoidCallback onCreateAccountTap;

  /// Triggered when tapping `"Continue as guest"`.
  final VoidCallback onGuestTap;

  /// Tap recognizer for the Terms of Service link.
  final TapGestureRecognizer termsRecognizer;

  /// Tap recognizer for the Privacy Policy link.
  final TapGestureRecognizer privacyRecognizer;

  /// Controls `"Continue as guest"` visibility (hidden when opened with `from`).
  final bool showGuestButton;

  /// Enables tablet typography scale and spacing.
  final bool isTablet;

  /// Saved single-user biometric account for 1-tap quick unlock, if opted in.
  final SavedBiometricAccount? savedBiometricAccount;

  /// Disables actions while biometric authentication is running.
  final bool isBiometricBusy;

  /// Triggered when tapping `"Sign in with Biometrics"`.
  final VoidCallback? onBiometricTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool enabled = !socialState.isBusy && !isBiometricBusy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          l10n.authWelcomeTitle,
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
          l10n.authWelcomeSubtitle,
          style: (isTablet
                  ? context.textTheme.bodyLarge
                  : context.textTheme.bodyMedium)
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        SizedBox(
          height:
              isTablet ? AppConstants.pagePadding : AppConstants.sectionSpacing,
        ),
        if (savedBiometricAccount != null &&
            savedBiometricAccount!.canQuickSignIn &&
            onBiometricTap != null) ...<Widget>[
          context.themedOutlinedButton(
            onPressed: enabled ? onBiometricTap : null,
            icon: const Icon(Icons.fingerprint_rounded),
            label: l10n.biometricQuickSignInCta,
          ),
          const SizedBox(height: AppConstants.itemSpacing / 2),
          Text(
            l10n.biometricQuickSignInAccount(savedBiometricAccount!.label),
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppConstants.itemSpacing * 1.25),
        ],
        SocialAuthSection(
          l10n: l10n,
          socialState: socialState,
          enabled: enabled,
          onGoogleTap: onGoogleTap,
          onContactSupport: onContactSupport,
        ),
        const SizedBox(height: AppConstants.itemSpacing),
        context.themedElevatedButton(
          onPressed: enabled ? onEmailTap : null,
          icon: const Icon(Icons.mail_outline),
          label: l10n.continueWithEmail,
        ),
        const SizedBox(height: AppConstants.itemSpacing / 2),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(
              l10n.newToWanderStay,
              style: context.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            context.themedTextButton(
              onPressed: enabled ? onCreateAccountTap : null,
              label: l10n.signUpTitle,
              style: context.theme.textButtonTheme.style?.copyWith(
                padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
                  EdgeInsets.symmetric(
                    horizontal: AppConstants.itemSpacing,
                    vertical: AppConstants.itemSpacing / 2,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.itemSpacing),
        AuthLegalNotice(
          l10n: l10n,
          termsRecognizer: termsRecognizer,
          privacyRecognizer: privacyRecognizer,
        ),
        if (showGuestButton) ...<Widget>[
          const SizedBox(height: AppConstants.itemSpacing * 1.25),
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
          const SizedBox(height: AppConstants.itemSpacing / 2),
          context.themedTextButton(
            onPressed: enabled ? onGuestTap : null,
            label: l10n.continueAsGuest,
            style: context.theme.textButtonTheme.style?.copyWith(
              foregroundColor: WidgetStatePropertyAll<Color>(scheme.onSurface),
            ),
            labelStyle: context.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
