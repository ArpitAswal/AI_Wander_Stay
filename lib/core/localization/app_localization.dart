import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/enums/profile_enums.dart';
import 'package:wanderstay/core/localization/generated/app_localizations.dart';

export 'package:wanderstay/core/localization/generated/app_localizations.dart';

/// Centralized Flutter localization facade for WanderStay.
///
/// Wraps Flutter's ARB-generated [AppLocalizations] (`lib/l10n/app_en.arb` and
/// `lib/l10n/app_hi.arb` configured via `l10n.yaml`) to provide a single entry
/// point for:
/// - `MaterialApp.router(supportedLocales: AppLocalization.supportedLocales, ...)`
/// - `MaterialApp.router(localizationsDelegates: AppLocalization.localizationsDelegates, ...)`
/// - Widget string lookup via `AppLocalization.of(context)`.
abstract final class AppLocalization {
  /// Default English locale (`en`).
  static const Locale english = Locale('en');

  /// Hindi locale (`hi`).
  static const Locale hindi = Locale('hi');

  /// Supported locales passed to `MaterialApp.router.supportedLocales`.
  static const List<Locale> supportedLocales = <Locale>[
    english,
    hindi,
  ];

  /// Complete delegate list (app ARB strings + Material/Widgets/Cupertino
  /// built-in delegates) passed to `MaterialApp.router.localizationsDelegates`.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  /// Returns the non-null [AppLocalizations] instance for [context].
  ///
  /// Throws a descriptive assertion error if called above `MaterialApp`.
  static AppLocalizations of(BuildContext context) {
    final AppLocalizations? localizations = AppLocalizations.of(context);
    assert(
      localizations != null,
      'AppLocalizations not found in context. Ensure AppLocalization.localizationsDelegates '
      'and AppLocalization.supportedLocales are wired in MaterialApp.',
    );
    return localizations!;
  }

  /// Nullable variant of [of] for contexts where localization may not yet be mounted.
  static AppLocalizations? maybeOf(BuildContext context) =>
      AppLocalizations.of(context);

  /// Human-readable native label for language switcher UIs (`English` / `हिन्दी`).
  static String localeDisplayName(Locale locale) {
    return switch (locale.languageCode) {
      'hi' => 'हिन्दी',
      _ => 'English',
    };
  }

  /// Resolves a locale-independent [AuthErrorKey] using active [l10n] strings.
  static String resolveAuthError(AppLocalizations l10n, AuthErrorKey key) {
    return switch (key) {
      AuthErrorKey.invalidCredentials => l10n.authErrorInvalidCredentials,
      AuthErrorKey.emailAlreadyInUse => l10n.authErrorEmailAlreadyInUse,
      AuthErrorKey.weakPassword => l10n.authErrorWeakPassword,
      AuthErrorKey.invalidEmail => l10n.authErrorInvalidEmail,
      AuthErrorKey.userDisabled => l10n.authErrorUserDisabled,
      AuthErrorKey.tooManyRequests => l10n.authErrorTooManyRequests,
      AuthErrorKey.operationNotAllowed => l10n.authErrorOperationNotAllowed,
      AuthErrorKey.accountExistsWithDifferentCredential =>
        l10n.authErrorAccountExistsWithDifferentCredential,
      AuthErrorKey.credentialAlreadyInUse =>
        l10n.authErrorCredentialAlreadyInUse,
      AuthErrorKey.cancelled => l10n.authErrorCancelled,
      AuthErrorKey.providerUnavailable => l10n.authErrorProviderUnavailable,
      AuthErrorKey.requiresRecentLogin => l10n.authErrorRequiresRecentLogin,
      AuthErrorKey.network => l10n.authErrorNetwork,
      AuthErrorKey.emailSendFailed => l10n.authErrorEmailSendFailed,
      AuthErrorKey.userNotFound => l10n.authErrorUserNotFound,
      AuthErrorKey.unknown => l10n.authErrorUnknown,
    };
  }

  /// Resolves a locale-independent [ProfileSyncErrorKey] using active [l10n]
  /// strings and [AppConstants.supportEmail].
  static String resolveProfileSyncError(
    AppLocalizations l10n,
    ProfileSyncErrorKey key,
  ) {
    return switch (key) {
      ProfileSyncErrorKey.permissionDenied =>
        l10n.profileSyncPermissionDenied(AppConstants.supportEmail),
      ProfileSyncErrorKey.offlineFallback => l10n.profileSyncOffline,
      ProfileSyncErrorKey.localStorageFailed =>
        l10n.profileSyncLocalFailed(AppConstants.supportEmail),
      ProfileSyncErrorKey.syncFailed =>
        l10n.profileSyncFailed(AppConstants.supportEmail),
    };
  }

  /// Resolves a locale-independent [ExploreErrorKey] into localized UI text.
  static String resolveExploreError(
    AppLocalizations l10n,
    ExploreErrorKey key,
  ) {
    return switch (key) {
      ExploreErrorKey.noConnection => l10n.exploreErrorNoConnection,
      ExploreErrorKey.timeout => l10n.exploreErrorTimeout,
      ExploreErrorKey.rateLimited => l10n.exploreErrorRateLimited,
      ExploreErrorKey.missingApiKey => l10n.exploreErrorMissingApiKey,
      ExploreErrorKey.unauthorized => l10n.exploreErrorUnauthorized,
      ExploreErrorKey.serverError => l10n.exploreErrorServer,
      ExploreErrorKey.detailsUnavailable => l10n.detailNotAvailableBody,
      ExploreErrorKey.unknown => l10n.exploreErrorUnknown,
    };
  }

  /// Resolves a [StayCategory] enum into its localized filter chip label.
  static String resolveStayCategory(
    AppLocalizations l10n,
    StayCategory category,
  ) {
    return switch (category) {
      StayCategory.all => l10n.exploreCategoryAll,
      StayCategory.hotels => l10n.exploreCategoryHotels,
      StayCategory.villas => l10n.exploreCategoryVillas,
      StayCategory.apartments => l10n.exploreCategoryApartments,
      StayCategory.resorts => l10n.exploreCategoryResorts,
      StayCategory.holidayHomes => l10n.exploreCategoryHolidayHomes,
    };
  }
}
