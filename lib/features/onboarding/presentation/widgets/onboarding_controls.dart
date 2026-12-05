import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';

/// Top-end `Skip` control hidden on the final onboarding slide while
/// preserving its `48dp` minimum hit-target height to prevent layout shifts.
class OnboardingSkipButton extends StatelessWidget {
  /// Creates an [OnboardingSkipButton].
  const OnboardingSkipButton({
    required this.visible,
    required this.isCompleting,
    required this.onPressed,
    super.key,
  });

  /// `false` on the last slide where only the primary CTA is shown.
  final bool visible;

  /// Disables taps while onboarding completion is persisting.
  final bool isCompleting;

  /// Callback invoked when the user taps Skip.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    return Visibility(
      visible: visible,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: TextButton(
        onPressed: isCompleting ? null : onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(
            AppConstants.minTapTargetSize,
            AppConstants.minTapTargetSize,
          ),
        ),
        child: Text(l10n.onboardingSkip,
            style: context.textTheme.titleSmall?.copyWith(
                color: context.colorScheme.secondary,
                fontWeight: FontWeight.w600)),
      ),
    );
  }
}

/// Full-width primary CTA (`Next` / `Get started`) shared across all onboarding
/// viewport layouts.
class OnboardingPrimaryButton extends StatelessWidget {
  /// Creates an [OnboardingPrimaryButton].
  const OnboardingPrimaryButton({
    required this.isLastPage,
    required this.isCompleting,
    required this.onPressed,
    super.key,
  });

  /// Switches the label from `Next` to `Get started` on the final slide.
  final bool isLastPage;

  /// Shows a compact loading state and blocks duplicate taps while saving.
  final bool isCompleting;

  /// Callback invoked when tapped.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isCompleting ? null : onPressed,
        child: Text(
          isLastPage ? l10n.onboardingGetStarted : l10n.onboardingNext,
          style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onPrimary,
              fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

/// Start-aligned title and description copy for the active onboarding slide.
class OnboardingTextBlock extends StatelessWidget {
  /// Creates an [OnboardingTextBlock] displaying [title] and [description].
  const OnboardingTextBlock({
    required this.title,
    required this.description,
    super.key,
  });

  /// Localized slide heading.
  final String title;

  /// Localized slide supporting copy.
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          title,
          style: context.textTheme.headlineMedium?.copyWith(
              color: context.colorScheme.onSurface,
              fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: AppConstants.itemSpacing),
        Text(
          description,
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
