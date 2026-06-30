import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/onboarding_page.dart';
import '../../domain/repositories/onboarding_repository.dart';

/// Concrete implementation of [OnboardingRepository].
///
/// Why this lives in the data layer:
/// The repository implementation is the boundary between domain and data.
/// It is the *only* place that knows the concrete data source — in this case
/// static, in-memory slide definitions (no network call needed for onboarding
/// content). When the owner later decides to fetch slide content from a CMS or
/// Firestore, this is the *only* class that changes; the Cubit and the domain
/// entity remain untouched.
///
/// Color values come exclusively from [AppColors] constants.
/// Asset paths come exclusively from [AppAssets] constants.
/// String values are [AppLocale] key constants — never inline literals.
/// This satisfies agents.md §5 (no hardcoded colors, strings, or asset paths).
class OnboardingRepositoryImpl implements OnboardingRepository {
  /// Returns the ordered list of [OnboardingPage] entities for the 3-slide
  /// WanderStay onboarding flow.
  ///
  /// Wrapped in try/catch/finally for error handling. — even though the current
  /// implementation is synchronous and cannot fail, the async contract must
  /// still be honoured so a future data-source swap (network, Firestore) does
  /// not require adding error handling retroactively.
  @override
  Future<List<OnboardingPage>> getPages() async {
    try {
      // ── Build the static slide definitions ─────────────────────────────────
      // Each OnboardingPage carries KEYS (from AppLocale) not resolved strings,
      // keeping this method locale-agnostic and BuildContext-free.
      // The View layer (OnboardingScreen) resolves keys → text via
      // `context.strings[page.titleKey]` at build time.
      final pages = _buildPages();

      debugPrint(
        '[OnboardingRepositoryImpl] getPages — success: ${pages.length} pages built',
      );

      return pages;
    } catch (e, stackTrace) {
      // Log the failure with the full stack trace before re-throwing.
      // Re-throwing (not swallowing) keeps the Cubit in control of error state.
      debugPrint(
        '[OnboardingRepositoryImpl] getPages — failure: $e\n$stackTrace',
      );
      rethrow;
    } finally {
      // Always reached — useful hook for cleanup if a real data source
      // (e.g., a Firestore listener) is introduced later.
      debugPrint('[OnboardingRepositoryImpl] getPages — complete');
    }
  }

  /// Constructs the three [OnboardingPage] domain entities.
  ///
  /// Extracted into a private helper so [getPages] stays focused on the
  /// async/error-handling contract and this method stays focused on data
  /// definition — single-responsibility principle.
  List<OnboardingPage> _buildPages() {
    return const [
      // ── Slide 1 — Discovery ─────────────────────────────────────────────
      OnboardingPage(
        // Stable identifier; used as widget key to avoid flutter tree confusion
        // when the list is rebuilt after a locale switch.
        id: 'onboarding_slide_1',

        // Localization keys —
        titleKey: AppLocale.onboardingTitle1,
        bodyKey: AppLocale.onboardingBody1,

        // Asset path from AppAssets —
        imagePath: AppAssets.ONBOARDING_1,

        // A color that gives the first slide maximum brand recognition.
        slideColor: AppColors.onboardingLight,

        // Animate the hero image for a polished first impression.
        doAnimate: true,

        // Change color of title text
        titleColor: AppColors.neutral,

        // Change color of body text
        bodyColor: AppColors.neutral,

      ),

      // ── Slide 2 — Booking ───────────────────────────────────────────────
      OnboardingPage(
        id: 'onboarding_slide_2',
        titleKey: AppLocale.onboardingTitle2,
        bodyKey: AppLocale.onboardingBody2,
        imagePath: AppAssets.ONBOARDING_2,
        slideColor: AppColors.onboardingLight,
        doAnimate: true,
        titleColor: AppColors.neutral,
        bodyColor: AppColors.neutral,
      ),

      // ── Slide 3 — CTA (final slide) ─────────────────────────────────────
      OnboardingPage(
        id: 'onboarding_slide_3',
        titleKey: AppLocale.onboardingTitle3,
        bodyKey: AppLocale.onboardingBody3,
        imagePath: AppAssets.ONBOARDING_3,
        slideColor: AppColors.onboardingLight,
        doAnimate: true,
        titleColor: AppColors.neutral,
        bodyColor: AppColors.neutral,
      ),
    ];
  }
}
