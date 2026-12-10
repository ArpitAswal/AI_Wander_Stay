import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/social_auth_state.dart';
import 'package:wanderstay/features/auth/presentation/widgets/auth_error_banner.dart';
import 'package:wanderstay/features/auth/presentation/widgets/social_auth_button.dart';

/// Shared social authentication section displaying Google Sign-In (and the
/// deferred Apple slot commented out for Android) plus inline error banners.
class SocialAuthSection extends StatelessWidget {
  /// Creates a [SocialAuthSection].
  const SocialAuthSection({
    required this.l10n,
    required this.socialState,
    required this.enabled,
    required this.onGoogleTap,
    required this.onContactSupport,
    this.showBannerAboveButton = true,
    super.key,
  });

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Current state emitted by `SocialAuthCubit`.
  final SocialAuthState socialState;

  /// Disables social triggers while form or social auth is busy.
  final bool enabled;

  /// Invoked when tapping `"Continue with Google"` (or Retry on network failure).
  final VoidCallback onGoogleTap;

  /// Invoked when tapping `"Contact support"` on disabled account errors.
  final VoidCallback onContactSupport;

  /// Controls whether error banners appear above or below the Google button.
  final bool showBannerAboveButton;

  @override
  Widget build(BuildContext context) {
    final Widget? errorBanner = socialState.bannerErrorKey != null
        ? AuthErrorBanner(
            message: AppLocalization.resolveAuthError(
              l10n,
              socialState.bannerErrorKey!,
            ),
            actionLabel: socialState.isRetryable
                ? l10n.retry
                : (socialState.isAccountDisabled ? l10n.contactSupport : null),
            onAction: !enabled
                ? null
                : (socialState.isRetryable
                    ? onGoogleTap
                    : (socialState.isAccountDisabled
                        ? onContactSupport
                        : null)),
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (errorBanner != null && showBannerAboveButton) ...<Widget>[
          errorBanner,
          const SizedBox(height: AppConstants.itemSpacing * 1.5),
        ],
        SocialAuthButton(
          assetPath: AppAssets.googleLogo,
          label: l10n.continueWithGoogle,
          onPressed: enabled ? onGoogleTap : null,
        ),
        // Apple Sign-In is not supported on Android; keep disabled/commented out for now:
        // const SizedBox(height: AppConstants.itemSpacing),
        // SocialAuthButton(
        //   assetPath: AppAssets.appleLogo,
        //   iconColor: context.colorScheme.onSurface,
        //   label: l10n.continueWithApple,
        //   onPressed: enabled ? onAppleTap : null,
        // ),
        if (errorBanner != null && !showBannerAboveButton) ...<Widget>[
          const SizedBox(height: AppConstants.itemSpacing * 1.5),
          errorBanner,
        ],
      ],
    );
  }
}
