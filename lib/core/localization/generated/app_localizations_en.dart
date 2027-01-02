// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'WanderStay';

  @override
  String get exploreStays => 'Explore stays';

  @override
  String welcomeGuest(String guestName) {
    return 'Welcome, $guestName';
  }

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String onboardingPageSemantic(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get onboardingSlide1Title => 'Find stays that fit the trip';

  @override
  String get onboardingSlide1Description =>
      'Browse villas, lofts and event spaces by destination, dates and guests.';

  @override
  String get onboardingSlide2Title => 'Plan stays and events';

  @override
  String get onboardingSlide2Description =>
      'Filter by capacity and amenities for weddings, reunions and weekends away.';

  @override
  String get onboardingSlide3Title => 'Browse first, log in later';

  @override
  String get onboardingSlide3Description =>
      'Explore freely. Create an account only when you save or request a booking.';

  @override
  String get signUpTitle => 'Create account';

  @override
  String get creatingAccount => 'Creating account...';

  @override
  String get signUpSubtitle => 'Join WanderStay in a minute.';

  @override
  String get signUpHeroTagline => 'Curated stays, booked in a minute.';

  @override
  String get signUpHeroBody =>
      'Save favorite hillside tents, overwater villas, and boutique hotels with transparent pricing and 24/7 support.';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Create a strong password';

  @override
  String get passwordRuleMinLength => '6+ characters';

  @override
  String get passwordRuleLowercase => 'Lowercase';

  @override
  String get passwordRuleUppercase => 'Uppercase';

  @override
  String get passwordRuleDigit => 'Number';

  @override
  String get passwordRuleSpecial => 'Special char';

  @override
  String get nameRequiredError => 'Enter your full name.';

  @override
  String get emailRequiredError => 'Enter your email address.';

  @override
  String get emailInvalidError => 'Enter a valid email address.';

  @override
  String get passwordRequiredError => 'Enter your password.';

  @override
  String get passwordInvalidError => 'Meet all password requirements above.';

  @override
  String get signInSubtitle =>
      'Welcome back. Sign in to view your wishlist and bookings.';

  @override
  String get signInSecurityNote =>
      'Your session and saved credentials are encrypted on device.';

  @override
  String get loggingIn => 'Logging in...';

  @override
  String get signInHeroTagline => 'Pick up right where you left off.';

  @override
  String get signInHeroBody =>
      'Access saved villas, upcoming reservations, and instant messaging with hosts.';

  @override
  String get signInBookingContextChip => 'Log in to continue booking';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get newHerePrompt => 'New here?';

  @override
  String get signUpAction => 'Sign up';

  @override
  String get contactSupport => 'Contact support';

  @override
  String disabledAccountSupportMessage(String email) {
    return 'This account has been disabled. Contact $email for help.';
  }

  @override
  String get legalPrefix => 'By continuing you agree to the ';

  @override
  String get termsOfService => 'Terms';

  @override
  String get legalAnd => ' and ';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get orDivider => 'or';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get logIn => 'Log in';

  @override
  String get retry => 'Retry';

  @override
  String get termsTitle => 'Terms of Service';

  @override
  String get privacyTitle => 'Privacy Policy';

  @override
  String get authBrandTagline => 'Find your next stay';

  @override
  String get authWelcomeTitle => 'Get started';

  @override
  String get authWelcomeSubtitle =>
      'Log in or sign up to save stays and request bookings.';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithEmail => 'Continue with email';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get newToWanderStay => 'New to WanderStay?';

  @override
  String get authHighlightCurated => 'Curated stays';

  @override
  String get authHighlightPricing => 'Transparent pricing';

  @override
  String get authHighlightSupport => '24/7 support';

  @override
  String socialSignInComingSoon(String provider) {
    return '$provider sign-in is coming soon.';
  }

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String get verifyEmailSentPrefix => 'We sent a link to';

  @override
  String get verifyEmailInstruction => 'Open it, then come back.';

  @override
  String get verifyEmailBookingContextChip => 'Verify to continue booking';

  @override
  String get verifyEmailStatusSent => 'Email sent';

  @override
  String get verifyEmailNotVerified =>
      'Not verified yet. Open the link in the email.';

  @override
  String get verifyEmailTooManyRequests =>
      'Too many requests. Please wait before resending.';

  @override
  String get verifyEmailNetworkError =>
      'No connection. Check your network and try again.';

  @override
  String get verifyEmailGenericError =>
      'Could not complete that request right now. Please try again.';

  @override
  String get verifyEmailDiscardFailed =>
      'Could not switch email right now. Please try again.';

  @override
  String get verifyEmailPrimaryButton => 'I\'ve verified';

  @override
  String get verifyEmailCheckingOverlay => 'Checking verification...';

  @override
  String get verifyEmailResendingOverlay => 'Sending verification email...';

  @override
  String get verifyEmailDiscardingOverlay => 'Updating account...';

  @override
  String get verifyEmailResendButton => 'Resend email';

  @override
  String verifyEmailResendCooldownButton(String time) {
    return 'Resend email ($time)';
  }

  @override
  String get verifyEmailSpamHint => 'Can\'t find it? Check spam.';

  @override
  String get verifyEmailProminentHint =>
      'Didn\'t get it? Check your spam folder, or use a different email.';

  @override
  String get continueBrowsing => 'Continue browsing';

  @override
  String get useDifferentEmail => 'Use a different email';

  @override
  String get discardAccountDialogTitle => 'Use a different email?';

  @override
  String discardAccountDialogBody(String email) {
    return 'This removes the account for $email. You can then sign up again with a different email.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get removeAccountConfirm => 'Remove & sign up';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email and we\'ll send you a link to reset it.';

  @override
  String get sendingResetLink => 'Sending reset link...';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String sendResetLinkCooldownButton(String time) {
    return 'Send reset link ($time)';
  }

  @override
  String get forgotPasswordSentTitle => 'Check your email';

  @override
  String get forgotPasswordSentPrefix => 'If an account exists for ';

  @override
  String get forgotPasswordSentSuffix =>
      ', we\'ve sent a link to reset your password.';

  @override
  String get tryDifferentEmail => 'Enter a different email';

  @override
  String get backToLogIn => 'Back to log in';

  @override
  String get profileTitle => 'Profile';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutDialogTitle => 'Sign out of WanderStay?';

  @override
  String get signOutDialogBody => 'You can log back in at any time.';

  @override
  String get signOutFailed => 'Couldn\'t sign out. Try again.';

  @override
  String get loginSuccessToast => 'Logged in successfully.';

  @override
  String get signUpSuccessToast => 'Account created! Please verify your email.';

  @override
  String get resetPasswordSentToast => 'Reset link sent. Check your email.';

  @override
  String get signOutSuccessToast => 'Signed out successfully.';

  @override
  String get authErrorInvalidCredentials => 'Invalid email or password.';

  @override
  String get authErrorEmailAlreadyInUse =>
      'An account already exists with this email. Log in with email or Google.';

  @override
  String get authErrorWeakPassword => 'Please choose a stronger password.';

  @override
  String get authErrorInvalidEmail => 'Enter a valid email address.';

  @override
  String get authErrorUserDisabled => 'This account has been disabled.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get authErrorOperationNotAllowed =>
      'This sign-in method is currently unavailable.';

  @override
  String get authErrorAccountExistsWithDifferentCredential =>
      'An account already exists with this email using a different sign-in method.';

  @override
  String get authErrorCredentialAlreadyInUse =>
      'This Google account is already linked to another account.';

  @override
  String get authErrorCancelled => '';

  @override
  String get authErrorProviderUnavailable =>
      'Google Sign-In is unavailable on this device.';

  @override
  String get authErrorRequiresRecentLogin =>
      'Please sign in again to continue.';

  @override
  String get authErrorNetwork =>
      'Network error. Check your connection and try again.';

  @override
  String get authErrorEmailSendFailed =>
      'Could not send email right now. Please try again.';

  @override
  String get authErrorUserNotFound => 'This account could not be found.';

  @override
  String get authErrorUnknown => 'Authentication failed. Please try again.';

  @override
  String get navExplore => 'Explore';

  @override
  String get navSaved => 'Wishlist';

  @override
  String get navProfile => 'Profile';

  @override
  String get legalLoadError => 'Unable to load document.';

  @override
  String get routeNotFoundRedirected =>
      'Page not found. Redirected to Explore.';

  @override
  String get profileGuestTitle => 'Log in to see your profile';

  @override
  String get profileGuestSubtitle =>
      'Bookings and wishlist sync across devices.';

  @override
  String get profileGuestCta => 'Log in or sign up';

  @override
  String get profileEmailVerifiedChip => 'Email verified';

  @override
  String get profileEmailUnverifiedChip => 'Email not verified';

  @override
  String get profileVerifyBannerBody =>
      'Verify your email to request bookings.';

  @override
  String get profileVerifyAction => 'Verify';

  @override
  String get profileSectionPreferences => 'Preferences';

  @override
  String get profileThemeLabel => 'Theme';

  @override
  String get themeOptionAuto => 'Auto';

  @override
  String get themeOptionLight => 'Light';

  @override
  String get themeOptionDark => 'Dark';

  @override
  String get profileLanguageLabel => 'Language';

  @override
  String get languageAutoTitle => 'Auto';

  @override
  String languageAutoSubtitle(String language) {
    return 'Follow device language ($language)';
  }

  @override
  String get languageSheetTitle => 'Language';

  @override
  String get profileSectionLegal => 'Legal';

  @override
  String appVersionLabel(String version) {
    return 'WanderStay v$version';
  }

  @override
  String pendingLinkBannerMessage(String email) {
    return 'Log in with your password to link Google to $email.';
  }

  @override
  String get googleSignInLoading => 'Signing in with Google...';

  @override
  String get googleSignInSuccessToast => 'Signed in with Google.';

  @override
  String get googleLinkedSuccessToast => 'Google account linked!';

  @override
  String get googleLinkFailedWarningToast =>
      'Signed in, but this Google account couldn\'t be linked.';

  @override
  String get profileProviderEmail => 'Email';

  @override
  String get profileProviderGoogle => 'Google';

  @override
  String profileSyncPermissionDenied(String email) {
    return 'Cloud sync was blocked by server permissions. Contact $email for help.';
  }

  @override
  String get profileSyncOffline =>
      'You appear to be offline. Showing saved profile data.';

  @override
  String profileSyncLocalFailed(String email) {
    return 'Could not save profile on this device. Restart the app or contact $email.';
  }

  @override
  String profileSyncFailed(String email) {
    return 'Could not sync your profile right now. Try again or contact $email.';
  }

  @override
  String exploreGreetingNamed(String name) {
    return 'Hi, $name';
  }

  @override
  String get exploreGreetingGuest => 'Find your stay';

  @override
  String get exploreSubtitle => 'Curated stays ready for your next trip';

  @override
  String exploreSearchPlaceholder(String dates) {
    return 'Where to? · $dates';
  }

  @override
  String get exploreSelectDatesSemantic =>
      'Select check-in and check-out dates';

  @override
  String exploreNightsLabel(int count) {
    return '$count nights';
  }

  @override
  String exploreLocationUsingDevice(String city) {
    return 'Current city: $city';
  }

  @override
  String exploreLocationFallback(String city) {
    return 'Current city: $city';
  }

  @override
  String get exploreLocationEnableAction => 'Use my location';

  @override
  String exploreLocationDisabledBanner(String city) {
    return 'Location unavailable. Showing stays in $city.';
  }

  @override
  String get exploreCategoryAll => 'All';

  @override
  String get exploreCategoryHotels => 'Hotels';

  @override
  String get exploreCategoryVillas => 'Villas';

  @override
  String get exploreCategoryApartments => 'Apartments';

  @override
  String get exploreCategoryResorts => 'Resorts';

  @override
  String get exploreCategoryHolidayHomes => 'Holiday homes';

  @override
  String get exploreSectionDestinations => 'Popular destinations';

  @override
  String exploreSectionFeatured(String city) {
    return 'Featured stays in $city';
  }

  @override
  String get exploreSectionTopRated => 'Top rated';

  @override
  String exploreSectionCategory(String category, String city) {
    return '$category in $city';
  }

  @override
  String get exploreSeeAll => 'See all';

  @override
  String get exploreRetry => 'Retry';

  @override
  String get exploreShowingSavedCache =>
      'Showing saved results · Pull to refresh live prices';

  @override
  String exploreDestinationsCount(int count) {
    return '$count properties';
  }

  @override
  String explorePricePerNight(String price) {
    return 'From $price / night';
  }

  @override
  String exploreReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '($count reviews)',
      one: '(1 review)',
    );
    return '$_temp0';
  }

  @override
  String get exploreRatingNew => 'New';

  @override
  String get exploreEmptySection =>
      'No stays matched for these dates or category.';

  @override
  String get exploreSaveToggleAdded => 'Added to your wishlist';

  @override
  String get exploreSaveToggleRemoved => 'Removed from your wishlist';

  @override
  String exploreSaveSemanticAdd(String name) {
    return 'Add $name to wishlist';
  }

  @override
  String exploreSaveSemanticRemove(String name) {
    return 'Remove $name from wishlist';
  }

  @override
  String get exploreGuestCardTitle => 'Log in to save and sync';

  @override
  String get exploreGuestCardBody =>
      'Keep your favorite stays and trip plans synced across devices.';

  @override
  String get exploreGuestCardAction => 'Log in or sign up';

  @override
  String get exploreErrorNoConnection =>
      'No internet connection. Check your network and retry.';

  @override
  String get exploreErrorTimeout =>
      'The request took too long. Tap retry to try again.';

  @override
  String get exploreErrorRateLimited =>
      'API request quota reached. Wait a moment and retry.';

  @override
  String exploreErrorRateLimitedWithRetry(int seconds) {
    return 'API request quota reached. Try again in $seconds seconds.';
  }

  @override
  String get exploreErrorMissingApiKey =>
      'RapidAPI key is not configured for this build.';

  @override
  String get exploreErrorUnauthorized =>
      'Unable to authenticate with the stays service.';

  @override
  String get exploreErrorServer => 'Stays service is temporarily unavailable.';

  @override
  String get exploreErrorUnknown => 'Couldn\'t load this section right now.';

  @override
  String get exploreSearchStubTitle => 'Search stays';

  @override
  String get exploreSearchStubComingSoon =>
      'Full filters, map pins, and instant search arrive in Phase 5.';

  @override
  String get listingDetailStubTitle => 'Stay details';

  @override
  String get listingDetailStubComingSoon =>
      'Full gallery, amenities, availability, and booking flow arrive in Phase 6.';

  @override
  String get exploreFetchingStays => 'Fetching new stays...';

  @override
  String get exploreCheckingLocation => 'Checking your location...';

  @override
  String get exploreLocationTurnOnPrompt =>
      'Location is turned off on your device. Please turn on your device\'s Location setting to find stays near you.';

  @override
  String get exploreLocationPermissionPrompt =>
      'Location access is blocked. Please allow Location permission in Settings to use your current city.';

  @override
  String exploreLocationPermissionDeniedNotice(String city) {
    return 'Location permission was not allowed. Showing stays in $city.';
  }

  @override
  String get exploreSearchWhereTo => 'Where to? · Search stays';

  @override
  String exploreSectionAllStays(String city) {
    return 'All stays in $city';
  }

  @override
  String get exploreEmptyDestinations =>
      'No popular destinations available right now.';

  @override
  String get exploreEmptyFeatured => 'No featured stays available right now.';

  @override
  String get exploreEmptyTopRated => 'No top rated stays available right now.';

  @override
  String get exploreEmptyCategoryStays =>
      'No stays available in this category right now.';

  @override
  String get searchDestinationHint => 'Where to? City, area, or stay';

  @override
  String get searchClearTooltip => 'Clear destination';

  @override
  String get searchRecentTitle => 'Recent searches';

  @override
  String get searchSuggestionsTitle => 'Matching places';

  @override
  String searchAvailableCount(int count) {
    return '$count stays available';
  }

  @override
  String get searchFilterTooltip => 'Filters';

  @override
  String get searchSortDefault => 'Recommended';

  @override
  String get searchFilterSheetTitle => 'Filter stays';

  @override
  String get searchFilterRoomsLabel => 'Rooms';

  @override
  String searchFilterRoomsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rooms',
      one: '1 room',
    );
    return '$_temp0';
  }

  @override
  String get searchFilterAdultsLabel => 'Adults';

  @override
  String searchFilterAdultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adults',
      one: '1 adult',
    );
    return '$_temp0';
  }

  @override
  String get searchFilterDatesLabel => 'Dates';

  @override
  String get searchFilterPriceLabel => 'Budget range';

  @override
  String get searchFilterRatingLabel => 'Guest review score';

  @override
  String get searchFilterPopularLabel => 'Popular filters';

  @override
  String get searchFilterReset => 'Reset';

  @override
  String get searchFilterApply => 'Apply filters';

  @override
  String get searchEndOfResults => 'You have reached the end of the results';

  @override
  String get searchEmptyFiltered =>
      'No stays match your selected filters. Try adjusting price, category, or dates.';

  @override
  String get searchEmptyDefault =>
      'No stays found for this destination and dates.';

  @override
  String get searchResetFiltersAction => 'Reset filters';

  @override
  String get searchShowOnMap => 'Show on map';

  @override
  String searchEmptyCategory(String category, String city) {
    return 'No $category in $city';
  }

  @override
  String get searchShowAllCategories => 'Show all categories';

  @override
  String searchEmptyRatingAndPrice(String rating, String price) {
    return 'No stays with $rating under $price';
  }

  @override
  String searchEmptyRatingOnly(String rating) {
    return 'No stays with $rating';
  }

  @override
  String searchEmptyPriceOnly(String price) {
    return 'No stays under $price';
  }

  @override
  String get searchClearRatingAndPrice => 'Clear rating and price';

  @override
  String searchEmptyDestination(String city) {
    return 'No stays in $city yet';
  }

  @override
  String get searchChooseAnotherDestination => 'Choose another destination';

  @override
  String exploreSectionStaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stays',
      one: '1 stay',
    );
    return '$_temp0';
  }

  @override
  String exploreDestinationsSummaryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count destinations',
      one: '1 destination',
    );
    return '$_temp0';
  }

  @override
  String get exploreErrorTitleOffline => 'You\'re offline';

  @override
  String get exploreErrorBodyOffline =>
      'Check your internet connection and try again.';

  @override
  String get exploreErrorTitleTimeout => 'Request timed out';

  @override
  String get exploreErrorBodyTimeout =>
      'This took longer than expected. Please try again.';

  @override
  String get exploreErrorTitleRateLimited => 'Too many requests';

  @override
  String get exploreErrorBodyRateLimited =>
      'Please wait a moment before searching again.';

  @override
  String exploreErrorBodyRateLimitedWithRetry(int seconds) {
    return 'Please wait $seconds seconds before trying again.';
  }

  @override
  String get exploreErrorTitleGeneric => 'Something went wrong';

  @override
  String get exploreErrorBodyGeneric =>
      'We couldn\'t load stays right now. Please try again.';

  @override
  String get searchToolbarLoading => 'Searching stays...';

  @override
  String get searchToolbarUnavailable => 'Results unavailable';

  @override
  String get detailNotAvailableTitle => 'Stay details unavailable';

  @override
  String get detailNotAvailableBody =>
      'This stay\'s details aren\'t available right now. Please try another property or check back later.';

  @override
  String get detailGoBack => 'Go back';

  @override
  String get detailAmenitiesHighlightsTitle => 'Amenities & highlights';

  @override
  String detailShowAllAmenities(int count) {
    return 'Show all ($count)';
  }

  @override
  String get detailShowLessAmenities => 'Show less';

  @override
  String get detailRoomOptionsTitle => 'Room & stay details';

  @override
  String get detailPoliciesTitle => 'Policies & important info';

  @override
  String get detailFreeCancellation => 'Free cancellation';

  @override
  String get detailNonRefundable => 'Non-refundable';

  @override
  String detailRoomsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rooms available',
      one: 'Only 1 room left',
    );
    return '$_temp0';
  }

  @override
  String get detailSoldOut => 'Currently sold out';

  @override
  String detailMaxGuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guests',
      one: '1 guest',
    );
    return 'Up to $_temp0';
  }

  @override
  String detailRoomSize(int size) {
    return '$size m²';
  }

  @override
  String detailDistanceFromCenter(String distance) {
    return '$distance km from city center';
  }

  @override
  String get detailBookStay => 'Add stay';

  @override
  String detailTaxesAndCharges(String price) {
    return '+$price taxes and charges';
  }

  @override
  String get detailActionWishlist => 'Wishlist';

  @override
  String get detailActionSaved => 'Wishlisted';

  @override
  String get detailActionCheckout => 'Checkout';

  @override
  String get detailActionShare => 'Share';

  @override
  String get detailShareCopied => 'Stay details copied to share.';

  @override
  String detailShareMessage(String name, String location, String url) {
    return 'Check out $name ($location) on WanderStay:\n$url';
  }

  @override
  String get detailShareFailed => 'Couldn\'t open the share sheet right now.';

  @override
  String get detailRoomQuantity => 'Room quantity';

  @override
  String detailRoomCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rooms',
      one: '1 room',
    );
    return '$_temp0';
  }

  @override
  String detailGuestReviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guest reviews',
      one: '1 guest review',
    );
    return '$_temp0';
  }

  @override
  String detailTotalForStayWithRooms(String price, int rooms, int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      rooms,
      locale: localeName,
      other: '$rooms rooms',
      one: '1 room',
    );
    String _temp1 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights nights',
      one: '1 night',
    );
    return 'From $price total ($_temp0 · $_temp1)';
  }

  @override
  String get detailBookingComingSoon =>
      'Booking summary arrives in the next phase.';

  @override
  String get detailMapComingSoon =>
      'Interactive map view arrives in a future phase.';

  @override
  String get detailGeniusDeal => 'Genius deal';

  @override
  String detailPhotoCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get exploreSectionDetailPreview => 'Stays with details';

  @override
  String get exploreEmptyDetailPreview =>
      'No stays with cached details available.';

  @override
  String get detailAllRoomsBooked => 'All rooms booked';

  @override
  String get detailLastRoomAvailable => 'Only 1 room left!';

  @override
  String detailFewRoomsLeft(int count) {
    return 'Hurry, $count rooms left';
  }

  @override
  String detailMaxRoomsAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rooms',
      one: '1 room',
    );
    return 'Up to $_temp0 available';
  }

  @override
  String get savedTitle => 'Wishlist';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stays',
      one: '1 stay',
    );
    return '$_temp0';
  }

  @override
  String get savedGuestBannerMessage =>
      'Stored on this device. Log in to sync your wishlist.';

  @override
  String get savedGuestBannerAction => 'Log in';

  @override
  String get savedOfflineBanner =>
      'Offline — changes will sync when you\'re back online.';

  @override
  String get savedSyncErrorPermission =>
      'Couldn\'t sync your wishlist due to account permissions.';

  @override
  String get savedSyncErrorOffline =>
      'Offline — wishlist changes will sync later.';

  @override
  String get savedSyncErrorGeneric => 'Couldn\'t sync your wishlist right now.';

  @override
  String get savedEmptyTitle => 'Your wishlist is empty';

  @override
  String get savedEmptySubtitle =>
      'Tap the heart on any stay to keep track of places you love.';

  @override
  String get savedEmptyCta => 'Explore stays';

  @override
  String savedLastSeenPrice(String price) {
    return 'Last seen $price / night';
  }

  @override
  String get savedRemoveDialogTitle => 'Remove from wishlist?';

  @override
  String savedRemoveDialogMessage(String name) {
    return 'Remove $name from your wishlist?';
  }

  @override
  String get savedRemoveDialogConfirm => 'Remove';

  @override
  String get savedActionView => 'View';

  @override
  String get savedActionUndo => 'Undo';

  @override
  String savedRemovedWithUndo(String name) {
    return 'Removed $name';
  }

  @override
  String get wishlistClearAllTooltip => 'Clear wishlist';

  @override
  String get wishlistClearDialogTitle => 'Clear wishlist?';

  @override
  String get wishlistClearDialogMessage =>
      'Remove all stays from your wishlist? This can\'t be undone.';

  @override
  String get wishlistClearDialogConfirm => 'Clear all';

  @override
  String get wishlistClearedToast => 'Wishlist cleared';

  @override
  String get cartTitle => 'Cart';

  @override
  String cartCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stays',
      one: '1 stay',
    );
    return '$_temp0';
  }

  @override
  String get cartIconSemantic => 'Open cart';

  @override
  String get cartGuestTitle => 'Sign in to see your cart';

  @override
  String get cartGuestSubtitle =>
      'Keep track of stays you\'re ready to book across your devices.';

  @override
  String get cartGuestSignInCta => 'Sign in';

  @override
  String get cartSheetTitle => 'Sign in to use Cart';

  @override
  String get cartSheetSubtitle =>
      'Sign in to save stays in your cart and continue to checkout.';

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptySubtitle =>
      'Add a stay from Explore or Search when you\'re ready to plan your trip.';

  @override
  String get cartEmptyCta => 'Explore stays';

  @override
  String get cartOfflineBanner =>
      'Offline — cart changes will sync when you\'re back online.';

  @override
  String get cartSyncErrorPermission =>
      'Couldn\'t sync your cart due to account permissions.';

  @override
  String get cartSyncErrorOffline => 'Offline — cart changes will sync later.';

  @override
  String get cartSyncErrorGeneric => 'Couldn\'t sync your cart right now.';

  @override
  String get cartRemoveDialogTitle => 'Remove from cart?';

  @override
  String cartRemoveDialogMessage(String name) {
    return 'Remove $name from your cart?';
  }

  @override
  String get cartRemoveTooltip => 'Remove from cart';

  @override
  String get cartClearAllTooltip => 'Clear cart';

  @override
  String get cartClearDialogTitle => 'Clear cart?';

  @override
  String get cartClearDialogMessage =>
      'Remove all stays from your cart? This can\'t be undone.';

  @override
  String get cartClearedToast => 'Cart cleared';

  @override
  String get cartItemRemovedToast => 'Removed from cart';

  @override
  String get cartProceedToCheckout => 'Checkout';

  @override
  String cartCheckoutComingSoon(String name) {
    return 'Checkout for $name arrives in the next step.';
  }

  @override
  String get cartProfileSubtitleEmpty => 'Review stays ready to book';

  @override
  String cartProfileSubtitleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stays in cart',
      one: '1 stay in cart',
    );
    return '$_temp0';
  }

  @override
  String cartGuestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guests',
      one: '1 guest',
    );
    return '$_temp0';
  }

  @override
  String get detailAddedToCartToast => 'Added to your cart';

  @override
  String get detailViewInCart => 'View cart';

  @override
  String get detailAlreadyInCartToast => 'This stay is already in your cart';

  @override
  String get detailUpdatedCartToast => 'Updated in your cart';

  @override
  String get cartPolicyMore => 'Policy';

  @override
  String get cartPoliciesSheetTitle => 'Cancellation & policies';

  @override
  String cartNightlyRate(String price) {
    return '$price / night';
  }

  @override
  String cartDateRangeSameMonth(
      int startDay, int endDay, String month, int year) {
    return '$startDay to $endDay $month, $year';
  }

  @override
  String cartDateRangeCrossMonth(int startDay, String startMonth, int startYear,
      int endDay, String endMonth, int endYear) {
    return '$startDay $startMonth $startYear to $endDay $endMonth $endYear';
  }

  @override
  String cartGrandTotalSummary(int stays, int rooms) {
    String _temp0 = intl.Intl.pluralLogic(
      stays,
      locale: localeName,
      other: '$stays stays',
      one: '1 stay',
    );
    String _temp1 = intl.Intl.pluralLogic(
      rooms,
      locale: localeName,
      other: '$rooms rooms',
      one: '1 room',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String cartTotalBookingPrice(String price) {
    return 'Total Booking Price : $price';
  }

  @override
  String cartTaxesIncluded(String price) {
    return 'Includes $price taxes & charges';
  }

  @override
  String get cartRoomsLabel => 'Room quantity';

  @override
  String cartDateWithNights(String dateRange, int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights nights',
      one: '1 night',
    );
    return '$dateRange · $_temp0';
  }

  @override
  String cartStayTotalNights(int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights nights',
      one: '1 night',
    );
    return 'Stay total · $_temp0';
  }

  @override
  String cartInclTaxes(String price) {
    return 'Incl. $price taxes & charges';
  }

  @override
  String cartTotalPrices(String price) {
    return 'Total Prices : $price';
  }

  @override
  String cartStaysWithTaxesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stays',
      one: '1 stay',
    );
    return '$_temp0 · Incl. taxes & charges';
  }

  @override
  String get phoneRequiredError => 'Enter your phone number.';

  @override
  String get phoneInvalidError => 'Enter a valid phone number (7–15 digits).';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String checkoutStaysSummaryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your stays ($count)',
      one: 'Your stay',
    );
    return '$_temp0';
  }

  @override
  String get checkoutGuestSectionTitle => 'Guest details';

  @override
  String get checkoutGuestSectionSubtitle =>
      'Prefilled from your account. Phone number is required so the property can reach you.';

  @override
  String get checkoutPhoneLabel => 'Phone number';

  @override
  String get checkoutPhoneHint => '+91 98765 43210';

  @override
  String get checkoutPriceSummaryTitle => 'Price breakdown';

  @override
  String get checkoutRoomsLabel => 'Rooms';

  @override
  String get checkoutNightsLabel => 'Nights';

  @override
  String checkoutNightsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nights',
      one: '1 night',
    );
    return '$_temp0';
  }

  @override
  String get checkoutSubtotalLabel => 'Room subtotal';

  @override
  String get checkoutTaxesLabel => 'Taxes & charges';

  @override
  String get checkoutTotalPayableLabel => 'Total payable';

  @override
  String get checkoutRecheckButton => 'Refresh rate';

  @override
  String get checkoutRecheckingBanner => 'Verifying latest stay prices...';

  @override
  String get checkoutPriceVerifiedBadge => 'Rates verified';

  @override
  String checkoutPriceUpdatedBanner(String price) {
    return 'Latest rate refreshed ($price).';
  }

  @override
  String get checkoutPriceRecheckOfflineNote =>
      'Showing saved stay pricing (live rate check unavailable right now).';

  @override
  String get checkoutProceedToPayment => 'Book & Pay';

  @override
  String get checkoutPaymentTitle => 'Payment';

  @override
  String get checkoutPaymentStubHeadline => 'Ready for payment';

  @override
  String get checkoutPaymentStubSubtitle =>
      'Payment processing and booking confirmation arrive in the next phase.';

  @override
  String checkoutPaymentGuestSummary(String name, String phone) {
    return 'Guest contact: $name · $phone';
  }

  @override
  String get checkoutPaymentBackButton => 'Back to checkout';

  @override
  String get paymentCreatingOrderOverlay => 'Processing payment...';

  @override
  String get paymentProcessingOverlay => 'Opening Razorpay...';

  @override
  String get paymentVerifyingOverlay => 'Verifying payment...';

  @override
  String get paymentConfirmingOverlay => 'Confirming booking...';

  @override
  String get paymentReviewTitle => 'Ready to pay';

  @override
  String get paymentReviewSubtitle =>
      'Review your stay total and select a payment method powered by Razorpay.';

  @override
  String get paymentTotalLabel => 'TOTAL';

  @override
  String paymentTaxesIncludedLine(String taxes) {
    return 'Includes $taxes taxes & charges';
  }

  @override
  String paymentPaidWithMethod(String taxes, String method) {
    return 'Includes $taxes taxes & charges\nPaid with $method';
  }

  @override
  String get paymentColumnDates => 'DATES';

  @override
  String get paymentColumnStay => 'STAY';

  @override
  String get paymentColumnGuests => 'GUESTS';

  @override
  String paymentMultiStayCount(int count) {
    return '$count stays';
  }

  @override
  String get paymentReadyToPayButton => 'Confirm & Pay';

  @override
  String get paymentGuestNameLabel => 'Guest Name';

  @override
  String get paymentGuestPhoneLabel => 'Guest Phone No';

  @override
  String get paymentStaysCountLabel => 'No. of Stays';

  @override
  String paymentStayCountValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stays',
      one: '1 stay',
    );
    return '$_temp0';
  }

  @override
  String get paymentNoMethodsAvailableError =>
      'This payment method is not available for the selected currency. Please choose another option.';

  @override
  String paymentBillTotalHeader(String amount) {
    return 'Bill total: $amount';
  }

  @override
  String get paymentSheetCategoryUpi => 'UPI Pay';

  @override
  String get paymentMethodUpiPayTitle => 'Pay via UPI';

  @override
  String get paymentMethodUpiPaySubtitle =>
      'Pay via any UPI app or enter UPI ID';

  @override
  String get paymentUpiInstalledLabel => 'Pay via your installed UPI Apps';

  @override
  String paymentUpiLimitExceededNote(String amount) {
    return 'UPI is unavailable for $amount. Please use Cards or Netbanking.';
  }

  @override
  String get paymentSheetCategoryCards => 'Cards';

  @override
  String get paymentSheetCategoryWallets => 'Wallets';

  @override
  String get paymentSheetCategoryPayOnDelivery => 'Pay On Delivery';

  @override
  String get paymentMethodPayOnDeliveryTitle => 'Pay on Delivery';

  @override
  String get paymentMethodPayOnDeliveryUnavailableNote =>
      'Booking on cash is not available for more than \$500.';

  @override
  String get paymentSheetCategoryNetbanking => 'Netbanking';

  @override
  String get paymentMethodCardTitle => 'Credit or debit card';

  @override
  String get paymentMethodCardSubtitle => 'Visa, Mastercard & RuPay';

  @override
  String get paymentMethodWalletsTitle => 'Digital wallets';

  @override
  String get paymentMethodWalletsSubtitle => 'Amazon Pay, Mobikwik & more';

  @override
  String get paymentMethodNetbankingTitle => 'Netbanking';

  @override
  String get paymentMethodNetbankingSubtitle =>
      'All major Indian banks supported';

  @override
  String get paymentSheetActionPay => 'PAY';

  @override
  String get paymentCancelledMessage =>
      'Payment was cancelled. No booking was created and your stay remains in the cart.';

  @override
  String get paymentFailedMessage =>
      'Payment could not be completed. No booking was created and your stay remains in the cart.';

  @override
  String get paymentMissingKeyError =>
      'Razorpay Key ID is not configured. Add RAZORPAY_KEY_ID to your local .env file and build with --dart-define-from-file=.env.';

  @override
  String get paymentMissingBackendUrlError =>
      'Payment verification server URL is not configured. Deploy payment_backend to Vercel or Render and set PAYMENT_API_BASE_URL in your local .env.';

  @override
  String get paymentMissingProfileError =>
      'Your booking profile is missing or incomplete. Please update it to continue.';

  @override
  String get bookingConfirmedTitle => 'Booking confirmed!';

  @override
  String get bookingConfirmedSubtitle =>
      'Your reservation is confirmed. Safe travels with WanderStay!';

  @override
  String get bookingPendingSyncTitle => 'Payment received — confirming soon';

  @override
  String get bookingPendingSyncSubtitle =>
      'We received your payment and saved your booking offline. It will finish syncing automatically when connected—you will not be charged twice.';

  @override
  String bookingAttemptIdLabel(String attemptId) {
    return 'Booking ID: $attemptId';
  }

  @override
  String bookingConfirmedToast(String bookingId) {
    return 'Your WanderStay booking is confirmed.\nBooking ID: $bookingId';
  }

  @override
  String get bookingIdCopiedToast => 'Booking ID copied';

  @override
  String get bookingExploreAction => 'Explore stays';

  @override
  String get bookingViewTripsAction => 'View my trips';

  @override
  String get tripsTitle => 'My trips';

  @override
  String tripsProfileCountSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '1 trip',
      zero: 'No trips yet',
    );
    return '$_temp0';
  }

  @override
  String get tripsProfileGuestSubtitle => 'View your booked stays';

  @override
  String get tripsGuestTitle => 'Sign in to see your trips';

  @override
  String get tripsGuestSubtitle =>
      'Your confirmed stays and check-in details appear here once you sign in.';

  @override
  String get tripsEmptyTitle => 'No trips yet';

  @override
  String get tripsEmptySubtitle =>
      'Book a stay from Explore or Cart and your reservations will appear here.';

  @override
  String get tripsStatusConfirmed => 'Confirmed';

  @override
  String get tripsStatusPendingSync => 'Syncing confirmation';

  @override
  String get checkoutUnavailableTitle => 'Checkout details unavailable';

  @override
  String get checkoutUnavailableSubtitle =>
      'We couldn\'t load this stay for checkout right now.';

  @override
  String get checkinDetailsTitle => 'Booking Profile';

  @override
  String get checkinDetailsProfileSubtitle => 'Manage booking check-in details';

  @override
  String get checkinEmptyHeadline => 'Guest Verification';

  @override
  String get checkinEmptySubtitle =>
      'Save your booking details for check-in verification.';

  @override
  String get checkinAddButton => 'New Booking Profile';

  @override
  String get checkinAlternateButton => 'Alternate';

  @override
  String checkinProfileNumber(int index) {
    return 'Guest profile $index';
  }

  @override
  String checkinProfilesLimitNote(int count) {
    return '$count of 2 check-in profiles saved. Delete an existing profile to add a different one.';
  }

  @override
  String get checkinEmptyProfilesTitle => 'No check-in details saved';

  @override
  String get checkinEmptyProfilesSubtitle =>
      'Save up to 2 guest & official ID profiles for faster check-in at your stays.';

  @override
  String get checkinFormAddTitle => 'Add Booking Profile';

  @override
  String get checkinFormEditTitle => 'Edit Booking Profile';

  @override
  String get checkinPhoneHint => '9876543210';

  @override
  String get phoneInvalid10DigitsError =>
      'Enter a valid 10-digit mobile number.';

  @override
  String get checkinGovtIdLabel => 'Official Government ID number';

  @override
  String get checkinGovtIdHint => 'Enter Aadhaar, PAN, or Driving Licence';

  @override
  String get checkinPinLabel => 'Verification PIN';

  @override
  String get checkinPinHelper =>
      'Enter verification PIN code for security and authentication.';

  @override
  String get checkinPinSetBadge => 'PIN configured';

  @override
  String get checkinResidentIndiaBadge => 'Resident (India)';

  @override
  String get checkinForeignVisitorBadge => 'Foreign Visitor';

  @override
  String get checkinForeignVisitorCheckbox =>
      'Tourist / Visitor / Immigrant / Student';

  @override
  String get checkinForeignVisitorDisclaimer =>
      'Passport verification at check-in is mandatory. Failure to verify cancels the booking with a 30% fee.';

  @override
  String get checkinSaveButton => 'Save Details';

  @override
  String get checkinSavingOverlay => 'Saving booking profile...';

  @override
  String get checkinSavedToast => 'Check-in details saved';

  @override
  String get checkinDeleteDialogTitle => 'Delete check-in details?';

  @override
  String checkinDeleteDialogMessage(String name) {
    return 'Remove $name\'s check-in & ID verification details?';
  }

  @override
  String get checkinDeletedToast => 'Check-in details deleted';

  @override
  String get govtIdRequiredError => 'Enter your official Government ID number.';

  @override
  String get govtIdInvalidError =>
      'Enter a valid Government ID (6–20 letters or digits).';

  @override
  String get checkinPinRequiredError => 'Enter a 4-digit verification PIN.';

  @override
  String get checkinPinInvalidError => 'Verification PIN must be 4 digits.';

  @override
  String get checkinSaveFailedError =>
      'Couldn\'t save check-in details right now. Please try again.';

  @override
  String get checkinEditBlockedNote =>
      'Check-in details can be edited or deleted from your Profile.';

  @override
  String get checkinAddBeforePaymentHint =>
      'Add check-in details above to continue';

  @override
  String get biometricSignInToggleTitle => 'Biometric Sign-In';

  @override
  String get biometricSignInToggleSubtitle =>
      'Quick sign-in with fingerprint or Face ID';

  @override
  String get biometricPromptTitle => 'Sign in to WanderStay';

  @override
  String get biometricPromptEnableSubtitle =>
      'Verify your identity to enable Biometric Sign-In';

  @override
  String biometricPromptSignInSubtitle(String account) {
    return 'Verify your identity to sign in as $account';
  }

  @override
  String get biometricQuickSignInCta => 'USE FINGERPRINT';

  @override
  String get biometricEnabledToast => 'Biometric Sign-In enabled';

  @override
  String get biometricDisabledToast => 'Biometric Sign-In disabled';

  @override
  String get biometricNotEnrolledError =>
      'No fingerprint or Face ID is enrolled on this device.';

  @override
  String get biometricUnavailableError =>
      'Biometric authentication is unavailable on this device.';

  @override
  String get biometricLockedOutError =>
      'Too many failed attempts. Biometrics are temporarily locked.';

  @override
  String get biometricCancelledNotice => 'Biometric sign-in was cancelled.';

  @override
  String get biometricFailedError =>
      'Biometric verification failed. Please sign in manually.';

  @override
  String get biometricPasswordDialogTitle => 'Confirm your password';

  @override
  String get biometricPasswordDialogBody =>
      'Enter your password once so it can be encrypted securely for Biometric Sign-In.';

  @override
  String get biometricPasswordIncorrectError =>
      'Incorrect password. Please try again.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountDialogTitle => 'Delete your account?';

  @override
  String get deleteAccountDialogBody =>
      'This permanently removes your account, wishlist, cart, and Booking Profile. This action cannot be undone.';

  @override
  String get deleteAccountConfirm => 'Delete account';

  @override
  String get deletingAccountOverlay => 'Deleting account...';

  @override
  String get deleteAccountSuccessToast => 'Your account has been deleted.';

  @override
  String get deleteAccountFailed =>
      'Couldn\'t delete your account. Please try again.';

  @override
  String get reauthRequiredTitle => 'Confirm your identity';

  @override
  String get reauthPasswordBody =>
      'For your security, enter your password to confirm deleting your account.';

  @override
  String get reauthGoogleBody =>
      'For your security, sign in again with Google to confirm deleting your account.';
}
