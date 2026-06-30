import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Domain entity representing a single WanderStay onboarding slide.
///
/// Why this exists:
/// The `flutter_overboard` package has its own `PageModel` class that mirrors
/// the library's rendering contract. Our `OnboardingPage` is independent of
/// that contract — it holds *localization keys* (not resolved strings) and
/// pure Dart/Color values from `AppColors`. This separation means:
///   - A library upgrade that changes `PageModel`'s API only affects the
///     mapping code in the View layer (OnboardingScreen), not this class.
///   - The Cubit can load and reason about pages without any BuildContext,
///     keeping it unit-testable in isolation.
///   - The View resolves `titleKey`/`bodyKey` → translated strings via
///     `context.strings[page.titleKey]` at build time.
///
/// Extends [Equatable] so that state
/// comparisons involving lists of pages work correctly without manual
/// `==`/`hashCode` implementations.
class OnboardingPage extends Equatable {
  // ── Identity ──────────────────────────────────────────────────────────────

  /// Unique identifier for this slide; used as a stable key in widget trees.
  final String id;

  // ── Localization keys ─────────────────────────────────────────────────────
  // Keys, not resolved strings — the Cubit is completely isolated from the
  // active locale. Resolution happens in OnboardingScreen via context.strings.

  /// Key into AppLocale that resolves to this slide's large headline text.
  final String titleKey;

  /// Key into AppLocale that resolves to this slide's descriptive body text.
  final String bodyKey;

  // ── Visual metadata ───────────────────────────────────────────────────────
  // Color is from dart:ui (not package:flutter/widgets) and is acceptable in
  // the domain layer. All values come from AppColors/AppAssets constants —
  // no literals are hardcoded here or in the repository implementation.

  /// Asset path for the slide's hero image (sourced from AppAssets constants).
  final String imagePath;

  /// Full-screen background color for the circular reveal animation.
  final Color slideColor;

  /// Whether the hero image should animate in on page entry.
  /// Passed directly to flutter_overboard's `PageModel.doAnimateImage`.
  final bool doAnimate;

  /// Change color of title text
  final Color titleColor;

  /// Change color of body text
  final Color bodyColor;

  /// Creates an [OnboardingPage] domain entity.
  ///
  /// All fields are required — every slide must be fully specified.
  /// No optional fields to avoid partially-constructed entities that would
  /// silently render with missing data.
  const OnboardingPage({
    required this.id,
    required this.titleKey,
    required this.bodyKey,
    required this.imagePath,
    required this.slideColor,
    required this.doAnimate,
    required this.titleColor,
    required this.bodyColor
  });

  // ── Equatable ─────────────────────────────────────────────────────────────

  /// All fields participate in equality so that a state carrying a list of
  /// identical pages compares correctly — important for BlocBuilder's
  /// `buildWhen` optimisations (no unnecessary widget rebuilds).
  @override
  List<Object?> get props => [
        id,
        titleKey,
        bodyKey,
        imagePath,
        slideColor,
        doAnimate,
        titleColor,
        bodyColor
      ];
}
