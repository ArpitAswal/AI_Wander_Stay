import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';

import '../localization/app_locale.dart';

/// BuildContext extension that exposes the `AppStrings` helper via `context.strings`.
///
/// Why an extension instead of a static helper:
/// - Extension syntax reads more naturally at the call site: `context.strings.appTitle`
///   rather than `AppStrings.get(context).appTitle`.
/// - Keeps the context dependency implicit while remaining easy to discover.
extension LocalizationContextExtension on BuildContext {
  /// Returns an `AppStrings` instance bound to the current [BuildContext],
  /// which resolves all localization keys against the active locale.
  AppStrings get strings => AppStrings._(this);
}

/// Type-safe localization accessor for all user-facing strings in WanderStay.
///
/// Why type-safe getters instead of raw key strings at call sites:
/// - Prevents typo bugs at compile time (a mistyped getter is a compile error;
///   a mistyped raw string silently falls back to the key itself at runtime).
/// - Provides a single place to rename/audit all string references.
///
/// Usage:
/// ```dart
/// Text(context.strings.appTitle)
/// Text(context.strings.onboardingTitle1)
/// ```
class AppStrings {
  /// The BuildContext used to resolve the active locale's translation map.
  final BuildContext _context;

  // Private named constructor — only created via the `context.strings` extension.
  AppStrings._(this._context);

  // ── Dynamic operator ──────────────────────────────────────────────────────

  /// Fallback operator for runtime-dynamic key access, e.g. when a key is
  /// held in a variable (as in `context.strings[page.titleKey]`).
  /// Prefer typed getters below for all static call sites.
  String operator [](String key) => key.getString(_context);

  // ── Global getters ────────────────────────────────────────────────────────

  /// Application title — shown in OS task switcher and browser tab.
  String get appTitle => AppLocale.appTitle.getString(_context);

  /// "Settings" label for navigation and headers.
  String get settings => AppLocale.settings.getString(_context);

  /// "Change Language" label for the locale picker action.
  String get changeLanguage => AppLocale.changeLanguage.getString(_context);

  /// Generic welcome/placeholder message used on debug screens.
  String get helloMessage => AppLocale.helloMessage.getString(_context);

  // ── Onboarding getters ────────────────────────────────────────────────────
  // Each getter corresponds to one key in AppLocale. The split between title
  // and body mirrors the two text areas displayed by flutter_overboard's
  // PageModel (title → large headline, body → descriptive subtitle).

  /// Headline for onboarding slide 1.
  String get onboardingTitle1 => AppLocale.onboardingTitle1.getString(_context);

  /// Body text for onboarding slide 1.
  String get onboardingBody1 => AppLocale.onboardingBody1.getString(_context);

  /// Headline for onboarding slide 2.
  String get onboardingTitle2 => AppLocale.onboardingTitle2.getString(_context);

  /// Body text for onboarding slide 2.
  String get onboardingBody2 => AppLocale.onboardingBody2.getString(_context);

  /// Headline for onboarding slide 3.
  String get onboardingTitle3 => AppLocale.onboardingTitle3.getString(_context);

  /// Body text for onboarding slide 3.
  String get onboardingBody3 => AppLocale.onboardingBody3.getString(_context);

  /// Label for the "Skip" button that lets the user bypass onboarding.
  String get onboardingSkip => AppLocale.onboardingSkip.getString(_context);

  /// Label for the "Next" pagination button between slides.
  String get onboardingNext => AppLocale.onboardingNext.getString(_context);

  /// Label for the primary CTA button on the final onboarding slide.
  String get onboardingGetStarted =>
      AppLocale.onboardingGetStarted.getString(_context);
}