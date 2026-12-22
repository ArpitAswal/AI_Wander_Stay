/// General scalar UI and math constants for WanderStay.
///
/// Centralizes reusable numeric dimensions, radii, paddings, stroke widths,
/// blur sigmas, and alpha opacities consumed by `AppTheme` and `AppGlassTheme`.
///
/// Domain-specific constants such as image asset paths, Firestore collection
/// paths, and API endpoints belong in their own dedicated constant classes
/// rather than here.
abstract final class AppConstants {
  // ---------------------------------------------------------------------------
  // Radii — rounded corner radii applied across Material 3 components.
  // ---------------------------------------------------------------------------

  /// Corner radius (`20.0`) for default cards and frosted glass property cards.
  static const double cardRadius = 20.0;

  /// Corner radius (`14.0`) for outlined search, date, and form text fields.
  static const double inputRadius = 14.0;

  /// Corner radius (`12.0`) for floating snackbars.
  static const double snackBarRadius = 12.0;

  /// Top corner radius (`24.0`) for modal filter and booking bottom sheets.
  static const double bottomSheetRadius = 24.0;

  /// Corner radius (`10.0`) for filter and amenity chips.
  static const double chipRadius = 10.0;

  // ---------------------------------------------------------------------------
  // Dimensions & Paddings — touch targets and inner component spacing.
  // ---------------------------------------------------------------------------

  /// Minimum height (`48.0`) for primary, filled, and outlined pill buttons
  /// to satisfy comfortable mobile/tablet touch targets.
  static const double buttonHeight = 48.0;

  /// Minimum height (`40.0`) for compact inline text buttons.
  static const double textButtonHeight = 40.0;

  /// Horizontal padding (`24.0`) inside elevated, filled, and outlined buttons.
  static const double buttonHorizontalPadding = 24.0;

  /// Vertical padding (`12.0`) inside elevated, filled, and outlined buttons.
  static const double buttonVerticalPadding = 12.0;

  /// Horizontal padding (`14.0`) inside inline text buttons.
  static const double textButtonHorizontalPadding = 14.0;

  /// Vertical padding (`8.0`) inside inline text buttons.
  static const double textButtonVerticalPadding = 8.0;

  /// Horizontal content padding (`16.0`) inside form and search input fields.
  static const double inputHorizontalPadding = 16.0;

  /// Vertical content padding (`14.0`) inside form and search input fields.
  static const double inputVerticalPadding = 14.0;

  // ---------------------------------------------------------------------------
  // Borders, Dividers & Elevation
  // ---------------------------------------------------------------------------

  /// Standard 1px stroke width (`1.0`) for resting outlines and glass edges.
  static const double defaultBorderWidth = 1.0;

  /// Emphasized 2px stroke width (`2.0`) for focused and error input borders.
  static const double focusedBorderWidth = 2.0;

  /// Hairline thickness (`1.0`) for section dividers.
  static const double dividerThickness = 1.0;

  /// Vertical/horizontal extent (`1.0`) allocated by default `Divider` widgets.
  static const double dividerSpace = 1.0;

  /// Flat `0.0` elevation used where tone-based surfaces or glass blur replace
  /// Material drop shadows.
  static const double zeroElevation = 0.0;

  // ---------------------------------------------------------------------------
  // Opacities & Glassmorphism Blur
  // ---------------------------------------------------------------------------

  /// M3 standard container opacity (`0.12`) for disabled button backgrounds.
  static const double disabledContainerOpacity = 0.12;

  /// M3 standard foreground opacity (`0.38`) for disabled button labels/icons.
  static const double disabledContentOpacity = 0.38;

  /// Backdrop barrier opacity (`0.45`) behind modal bottom sheets.
  static const double modalScrimOpacity = 0.45;

  /// Gaussian blur sigma (`20.0`) applied to `ImageFilter.blur` in glass panels.
  static const double glassBlurSigma = 20.0;

  /// Light-mode frosted card fill opacity (`0.72`) so `BackdropFilter` frost
  /// shows through while clearing WCAG 4.5:1 over photos and gradients.
  static const double glassLightSurfaceOpacity = 0.72;

  /// Light-mode floating nav/badge glass opacity (`0.92`).
  static const double glassLightElevatedOpacity = 0.92;

  /// Light-mode specular border top-left highlight opacity (`0.75`).
  static const double glassLightBorderStartOpacity = 0.75;

  /// Light-mode specular border bottom-right edge opacity (`0.45`).
  static const double glassLightBorderEndOpacity = 0.45;

  /// Dark-mode frosted card fill opacity (`0.78`) clearing WCAG 4.5:1 over photos.
  static const double glassDarkSurfaceOpacity = 0.78;

  /// Dark-mode floating nav/badge glass opacity (`0.86`).
  static const double glassDarkElevatedOpacity = 0.86;

  /// Dark-mode specular border top-left highlight opacity (`0.22`).
  static const double glassDarkBorderStartOpacity = 0.22;

  /// Dark-mode specular border bottom-right edge opacity (`0.06`).
  static const double glassDarkBorderEndOpacity = 0.06;

  /// Bottom-edge opacity (`0.55`) for gradient scrims protecting text on photos.
  static const double photoScrimOpacity = 0.55;

  /// Fully transparent alpha (`0.0`) used at the top stop of photo scrims.
  static const double transparentOpacity = 0.0;

  // ---------------------------------------------------------------------------
  // Breakpoints — Material 3 window size classes & adaptive viewport guards.
  // ---------------------------------------------------------------------------

  /// Upper bound (`600.0`) for Material 3 Compact width (`width < 600` = phone).
  static const double compactBreakpoint = 600.0;

  /// Upper bound (`840.0`) for Material 3 Medium width (`600 <= width < 840`).
  static const double mediumBreakpoint = 840.0;

  /// Upper bound (`1200.0`) for Material 3 Expanded width (`840 <= width < 1200`).
  static const double expandedBreakpoint = 1200.0;

  /// Upper bound (`1600.0`) for Material 3 Large width (`1200 <= width < 1600`;
  /// `>= 1600` is Extra-Large).
  static const double largeBreakpoint = 1600.0;

  /// Short-viewport height guard (`550.0`) from `flutter-adaptive-ui.md`:
  /// viewports with `height <= 550` (e.g., landscape phones or split screen)
  /// force Compact single-column layout to prevent vertical overflow.
  static const double shortViewportHeight = 550.0;

  /// Material 3 Compact vertical height threshold (`480.0`, `height < 480`).
  static const double compactHeightBreakpoint = 480.0;

  /// Material 3 Expanded vertical height threshold (`900.0`, `height >= 900`).
  static const double expandedHeightBreakpoint = 900.0;

  // ---------------------------------------------------------------------------
  // Durations — timing constants for splash and UI transitions.
  // ---------------------------------------------------------------------------

  /// Display duration in seconds (`2`) for the Flutter `SplashScreen`.
  static const int splashDurationSeconds = 2;

  /// Cooldown in seconds (`60`) between verification email resend requests.
  static const int verificationResendCooldownSeconds = 60;

  /// Delay in seconds (`180`) before elevating the spam/different-email hint on
  /// `EmailVerificationScreen`.
  static const int verificationHelpHintDelaySeconds = 180;

  // ---------------------------------------------------------------------------
  // Navigation & Transitions — default route animation scalars.
  // ---------------------------------------------------------------------------

  /// Default route transition duration in milliseconds (`300`).
  static const int defaultTransitionDurationMs = 300;

  /// Stay Detail Hero transition duration in milliseconds (`500`) so card-to-hero
  /// image flights remain clearly visible to the user.
  static const int detailHeroTransitionDurationMs = 500;

  /// Default starting scale factor (`0.94`) for `AppScaleTransition`.
  static const double defaultScaleBegin = 0.94;

  // ---------------------------------------------------------------------------
  // Shared Layout & Accessibility — app-wide spacing and hit targets.
  // ---------------------------------------------------------------------------

  /// Standard horizontal/page edge padding (`24.0`) reused across screens.
  static const double pagePadding = 24.0;

  /// Standard vertical spacing (`16.0`) between content sections.
  static const double sectionSpacing = 16.0;

  /// Compact spacing (`8.0`) between closely related elements.
  static const double itemSpacing = 8.0;

  /// Tight card vertical gap (`4.0`) between title and location.
  static const double cardGapSmall = 4.0;

  /// Medium card vertical gap (`8.0`) between location, rating, and price.
  static const double cardGapMedium = 8.0;

  /// Standard card inner padding (`12.0`).
  static const double cardPadding = 12.0;

  /// Fixed cover photo height (`140.0`) for stay listing cards.
  static const double stayCardPhotoHeight = 140.0;

  /// Shared Hero tag animating Explore's search pill into `ExploreSearchScreen`.
  static const String exploreSearchHeroTag = 'explore_search_pill_hero';

  /// Autocomplete debounce duration in milliseconds (`400`) for destination search.
  static const int searchDebounceMs = 400;

  /// Number of stays revealed per local pagination slice (`10`).
  static const int searchPageSize = 10;

  /// Maximum stay cards previewed per horizontal/grid section on `ExploreScreen`
  /// (`"See all"` reveals the full fetched/paginated list).
  static const int exploreSectionPreviewLimit = 5;

  /// Maximum amenities/highlights chips shown before tapping `"Show all"` on
  /// `ListingDetailScreen`.
  static const int detailAmenitiesPreviewLimit = 6;

  /// Minimum 0–10 Booking.com review score required for `Featured stays`.
  static const double featuredMinReviewScore = 7.5;

  /// Minimum 0–10 Booking.com review score (`4.0★+`) required for `Top rated`.
  static const double topRatedMinReviewScore = 8.0;

  /// Maximum persisted recent search destinations (`5`).
  static const int maxRecentSearches = 5;

  /// Maximum width (`560.0`) for centered modal filter bottom sheets on tablets.
  static const double filterSheetMaxWidth = 560.0;

  /// Maximum content width (`1080.0`) for multi-column search results on larger screens.
  static const double searchMaxContentWidth = 1080.0;

  /// Maximum content width (`1120.0`) for Explore and Stay Detail views on
  /// large tablet/desktop viewports.
  static const double detailMaxContentWidth = 1120.0;

  /// Left thumbnail width (`120.0`) for horizontal single-column search cards.
  static const double searchResultImageWidth = 120.0;

  /// Minimum accessible tap target (`48.0`) enforced on interactive controls.
  static const double minTapTargetSize = 48.0;

  /// Standard Material 3 icon glyph size (`24.0`) for `IconButton` and nav icons.
  static const double defaultIconSize = 24.0;

  // ---------------------------------------------------------------------------
  // Support & Contact & Feature Toggles
  // ---------------------------------------------------------------------------

  /// When `true`, Explore reads from on-device cache (and seeds it from
  /// `rapidAPIJson/` when empty) instead of calling live RapidAPI endpoints.
  static const bool useExploreCache = true;

  /// Placeholder support email shown when users need assistance with disabled accounts.
  static const String supportEmail = 'support@wanderstay.app';
}
