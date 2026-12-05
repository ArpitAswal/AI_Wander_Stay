import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';

/// Decorative page-indicator pills for the onboarding flow.
///
/// Announces `"Page X of Y"` via [Semantics] while excluding individual dots
/// from the accessibility tree, and honors `MediaQuery.disableAnimationsOf`.
class OnboardingPageIndicator extends StatelessWidget {
  /// Creates an [OnboardingPageIndicator].
  const OnboardingPageIndicator({
    required this.currentPage,
    required this.pageCount,
    super.key,
  });

  static const double _dotSize = 8.0;
  static const double _activeDotWidth = 24.0;
  static const double _dotSpacing = 6.0;

  /// Zero-based active page index.
  final int currentPage;

  /// Total number of onboarding slides.
  final int pageCount;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    final Duration duration = disableAnimations
        ? Duration.zero
        : const Duration(
            milliseconds: AppConstants.defaultTransitionDurationMs,
          );

    return Semantics(
      label: l10n.onboardingPageSemantic(currentPage + 1, pageCount),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List<Widget>.generate(pageCount, (int index) {
            final bool isActive = index == currentPage;
            return AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
              margin: EdgeInsetsDirectional.only(
                end: index == pageCount - 1 ? 0 : _dotSpacing,
              ),
              width: isActive ? _activeDotWidth : _dotSize,
              height: _dotSize,
              decoration: BoxDecoration(
                color: isActive
                    ? context.colorScheme.primary
                    : context.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(_dotSize),
              ),
            );
          }),
        ),
      ),
    );
  }
}
