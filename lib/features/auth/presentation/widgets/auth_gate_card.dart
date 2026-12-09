import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';

/// Action card content rendered inside the authentication gate.
///
/// Hosts social sign-in buttons, email login, account creation link, and guest
/// continuation without holding navigation or screen-layout dependencies.
class AuthGateCard extends StatelessWidget {
  /// Creates an [AuthGateCard].
  const AuthGateCard({
    required this.l10n,
    required this.onGoogleTap,
    required this.onAppleTap,
    required this.onEmailTap,
    required this.onCreateAccountTap,
    required this.onGuestTap,
    this.showGuestButton = true,
    this.isTablet = false,
    super.key,
  });

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Triggered when the user taps `"Continue with Google"`.
  final VoidCallback onGoogleTap;

  /// Triggered when the user taps `"Continue with Apple"`.
  final VoidCallback onAppleTap;

  /// Triggered when the user taps `"Continue with email"`.
  final VoidCallback onEmailTap;

  /// Triggered when the user taps `"Create account"`.
  final VoidCallback onCreateAccountTap;

  /// Triggered when the user taps `"Continue as guest"`.
  final VoidCallback onGuestTap;

  /// Controls `"Continue as guest"` visibility (hidden when opened with `from`).
  final bool showGuestButton;

  /// Enables tablet typography scale and spacing.
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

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
        _SocialAuthButton(
          assetPath: AppAssets.googleLogo,
          label: l10n.continueWithGoogle,
          onPressed: onGoogleTap,
        ),
        const SizedBox(height: AppConstants.itemSpacing),
        _SocialAuthButton(
          assetPath: AppAssets.appleLogo,
          iconColor: scheme.onSurface,
          label: l10n.continueWithApple,
          onPressed: onAppleTap,
        ),
        const SizedBox(height: AppConstants.itemSpacing),
        context.themedElevatedButton(
          onPressed: onEmailTap,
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
              onPressed: onCreateAccountTap,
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
        if (showGuestButton) ...<Widget>[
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
            onPressed: onGuestTap,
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

class _SocialAuthButton extends StatelessWidget {
  const _SocialAuthButton({
    required this.assetPath,
    required this.label,
    required this.onPressed,
    this.iconColor,
  });

  static const double _iconSize = 20.0;

  final String assetPath;
  final String label;
  final VoidCallback onPressed;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return context.themedOutlinedButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Image.asset(
            assetPath,
            width: _iconSize,
            height: _iconSize,
            color: iconColor,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: AppConstants.itemSpacing * 1.25),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
