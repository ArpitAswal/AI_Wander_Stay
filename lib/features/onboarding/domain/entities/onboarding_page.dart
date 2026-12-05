import 'package:equatable/equatable.dart';
import 'package:wanderstay/core/enums/onboarding_enums.dart';

/// Immutable domain entity representing one slide in the onboarding flow.
///
/// Kept free of `package:flutter/material.dart` per strict MVVM separation;
/// localized text is resolved in the presentation layer from [slideKey].
class OnboardingPage extends Equatable {
  /// Creates an immutable [OnboardingPage].
  const OnboardingPage({
    required this.slideKey,
    required this.imageAsset,
  });

  /// Semantic slide identifier used to resolve localized title/description.
  final OnboardingSlideKey slideKey;

  /// Asset path for this slide's hero illustration (`AppAssets`).
  final String imageAsset;

  /// Returns a copy of this page with the given fields replaced.
  OnboardingPage copyWith({
    OnboardingSlideKey? slideKey,
    String? imageAsset,
  }) {
    return OnboardingPage(
      slideKey: slideKey ?? this.slideKey,
      imageAsset: imageAsset ?? this.imageAsset,
    );
  }

  @override
  List<Object?> get props => <Object?>[slideKey, imageAsset];
}
