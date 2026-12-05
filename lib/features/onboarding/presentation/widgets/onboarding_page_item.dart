import 'package:flutter/material.dart';
import 'package:wanderstay/features/onboarding/domain/entities/onboarding_page.dart';

/// Displays a single onboarding hero illustration scaled with [BoxFit.cover].
///
/// Uses [borderRadius] when rendered inset (Phone/Tablet Portrait) and
/// `BorderRadius.zero` when rendered edge-to-edge in Tablet/Short Landscape.
class OnboardingPageItem extends StatelessWidget {
  /// Creates an [OnboardingPageItem] for [page].
  const OnboardingPageItem({
    required this.page,
    this.borderRadius = BorderRadius.zero,
    super.key,
  });

  /// Slide entity containing the hero image asset path.
  final OnboardingPage page;

  /// Corner radius clipped around the hero artwork.
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox.expand(
        child: Image.asset(
          page.imageAsset,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
