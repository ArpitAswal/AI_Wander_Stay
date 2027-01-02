/// Centralized route path constants for WanderStay.
///
/// Used by `GoRouter` route definitions (`AppRouter`), `AppRouteGuard`, and
/// `from` deep-link/redirect validation. Screens navigate by [AppRouteNames]
/// via `context.appNavigator`.
abstract final class AppRoutes {
  /// Root deep-link entry evaluated by `AppRouteGuard` Rule 1.
  static const String root = '/';

  /// Initial Flutter splash route displayed after native splash dismissal.
  static const String splash = '/splash';

  /// First-launch onboarding carousel route (guest-only).
  static const String onboarding = '/onboarding';

  /// Authentication gate route (Google / Apple / Email / Guest; guest-only).
  static const String auth = '/auth';

  /// Email sign-in route (guest-only).
  static const String signIn = '/auth/sign-in';

  /// Forgot-password route nested under sign-in (guest-only).
  static const String forgotPassword = '/auth/sign-in/forgot';

  /// Email sign-up route (guest-only).
  static const String signUp = '/auth/sign-up';

  /// Top-level email verification route (authenticated-only).
  static const String verifyEmail = '/verify-email';

  /// Explore tab branch root inside `AppShell` (public).
  static const String explore = '/explore';

  /// Phase 5 Explore search & filter route pushed above `AppShell` (public).
  static const String exploreSearch = '/explore/search';

  /// Stays section "See all" route pushed above `AppShell` (public).
  static const String exploreSection = '/explore/section/:key';

  /// Popular destinations grid "See all" route pushed above `AppShell` (public).
  static const String exploreDestinations = '/explore/destinations';

  /// Phase 6 stay listing detail route pushed above `AppShell` (public).
  static const String listingDetail = '/explore/listing/:id';

  /// Verified-only checkout route nested under stay listing detail.
  static const String stayCheckout = '/explore/listing/:id/checkout';

  /// Saved stays tab branch root inside `AppShell` (public).
  static const String saved = '/saved';

  /// Profile & account tab branch root inside `AppShell` (public).
  static const String profile = '/profile';

  /// Check-in & official ID profiles list screen (max 2 profiles).
  static const String checkinProfiles = '/profile/checkin-details';

  /// Add / edit check-in verification profile form route.
  static const String checkinProfileForm = '/profile/checkin-details/form';

  /// User's confirmed/pending bookings history list (`TripsScreen`).
  static const String trips = '/profile/trips';

  /// Cart screen route pushed above `AppShell` (renders guest sign-in gate
  /// when unauthenticated and live Firestore cart items when signed in).
  static const String cart = '/cart';

  /// Verified-only checkout route nested under `/cart`.
  static const String cartCheckout = '/cart/checkout';

  /// Booking summary route (verified-only).
  static const String bookingSummary = '/booking/summary';

  /// Verified-only payment processing step route launched from Checkout.
  static const String bookingPayment = '/booking/payment';

  /// Builds the concrete [stayCheckout] path for [stayId].
  static String stayCheckoutPath(String stayId) =>
      '/explore/listing/$stayId/checkout';

  /// Path prefix matched for public legal document routes.
  static const String legalPathPrefix = '/legal';

  /// Public legal document route (`terms` or `privacy`).
  static const String legal = '$legalPathPrefix/:document';

  /// Query parameter key carrying an encoded post-login return location.
  static const String fromQueryParam = 'from';

  static const Set<String> _knownInternalDestinations = <String>{
    explore,
    saved,
    profile,
    checkinProfiles,
    checkinProfileForm,
    trips,
    cart,
    cartCheckout,
    bookingSummary,
    bookingPayment,
  };

  static final RegExp _stayCheckoutPattern =
      RegExp(r'^/explore/listing/[^/]+/checkout/?$');

  /// Returns `true` when [path] targets any verified-only checkout or booking route.
  static bool isCheckoutOrBookingPath(String path) {
    return path == bookingSummary ||
        path == bookingPayment ||
        path.startsWith('/booking/') ||
        path == cartCheckout ||
        path.startsWith('$cartCheckout/') ||
        _stayCheckoutPattern.hasMatch(path);
  }

  /// Validates that [rawFrom] is a safe, known internal path and never an auth,
  /// verification, onboarding, or splash route (preventing open redirects and
  /// redirect loops).
  static String? validateRedirectTarget(String? rawFrom) {
    if (rawFrom == null || rawFrom.isEmpty) return null;
    final Uri? parsed = Uri.tryParse(rawFrom);
    if (parsed == null || parsed.hasScheme || parsed.hasAuthority) return null;

    final String path = parsed.path;
    if (!path.startsWith('/') || path.startsWith('//')) return null;
    if (path == splash ||
        path == onboarding ||
        path == verifyEmail ||
        path == auth ||
        path.startsWith('$auth/')) {
      return null;
    }

    if (_knownInternalDestinations.contains(path) ||
        path.startsWith('$explore/') ||
        path.startsWith('$profile/') ||
        path.startsWith('$cart/') ||
        path.startsWith('/booking/') ||
        path.startsWith('$legalPathPrefix/')) {
      return rawFrom;
    }
    return null;
  }

  /// Returns `true` when [rawFrom] targets a protected booking/checkout route.
  static bool isBookingDestination(String? rawFrom) {
    final String? valid = validateRedirectTarget(rawFrom);
    if (valid == null) return false;
    final String path = Uri.tryParse(valid)?.path ?? valid;
    return isCheckoutOrBookingPath(path);
  }
}

/// Centralized `GoRouter` route names used for typed navigation and debug
/// route-observer logging (`AppNavigationObserver`).
abstract final class AppRouteNames {
  /// Route name for [AppRoutes.root] entry redirect.
  static const String root = 'root';

  /// Route name for [AppRoutes.splash] (`SplashScreen`).
  static const String splash = 'splash';

  /// Route name for [AppRoutes.onboarding] (`OnboardingScreen`).
  static const String onboarding = 'onboarding';

  /// Route name for [AppRoutes.auth] (`AuthScreen`).
  static const String auth = 'auth';

  /// Route name for [AppRoutes.signIn] (`SignInScreen`).
  static const String signIn = 'signIn';

  /// Route name for [AppRoutes.forgotPassword] (`ForgotPasswordScreen`).
  static const String forgotPassword = 'forgotPassword';

  /// Route name for [AppRoutes.signUp] (`SignUpScreen`).
  static const String signUp = 'signUp';

  /// Route name for [AppRoutes.verifyEmail] (`EmailVerificationScreen`).
  static const String verifyEmail = 'verifyEmail';

  /// Route name assigned to the `StatefulShellRoute` page in `AppNavigationObserver`.
  static const String shell = 'shell';

  /// Route name for [AppRoutes.explore] (`ExploreScreen`).
  static const String explore = 'explore';

  /// Route name for [AppRoutes.exploreSearch] (`ExploreSearchScreen`).
  static const String exploreSearch = 'exploreSearch';

  /// Route name for [AppRoutes.exploreSection] (`ExploreSectionScreen`).
  static const String exploreSection = 'exploreSection';

  /// Route name for [AppRoutes.exploreDestinations] (`ExploreDestinationsScreen`).
  static const String exploreDestinations = 'exploreDestinations';

  /// Route name for [AppRoutes.listingDetail] (`ListingDetailScreen`).
  static const String listingDetail = 'listingDetail';

  /// Route name for [AppRoutes.stayCheckout] (`CheckoutScreen` from Stay Detail).
  static const String stayCheckout = 'stayCheckout';

  /// Route name for [AppRoutes.saved] (`SavedScreen`).
  static const String saved = 'saved';

  /// Route name for [AppRoutes.profile] (`ProfileScreen`).
  static const String profile = 'profile';

  /// Route name for [AppRoutes.checkinProfiles] (`CheckinProfilesScreen`).
  static const String checkinProfiles = 'checkinProfiles';

  /// Route name for [AppRoutes.checkinProfileForm] (`CheckinProfileFormScreen`).
  static const String checkinProfileForm = 'checkinProfileForm';

  /// Route name for [AppRoutes.trips] (`TripsScreen`).
  static const String trips = 'trips';

  /// Route name for [AppRoutes.cart] (`CartScreen`).
  static const String cart = 'cart';

  /// Route name for [AppRoutes.cartCheckout] (`CheckoutScreen` from Cart).
  static const String cartCheckout = 'cartCheckout';

  /// Route name for [AppRoutes.bookingPayment] (`BookingPaymentScreen`).
  static const String bookingPayment = 'bookingPayment';

  /// Modal route name logged by `AppNavigationObserver` for profile sign-out.
  static const String signOutConfirmDialog = 'signOutConfirmDialog';

  /// Modal route name logged by `AppNavigationObserver` for discarding an
  /// unverified account.
  static const String discardAccountConfirmDialog =
      'discardAccountConfirmDialog';

  /// Modal route name logged by `AppNavigationObserver` for permanent account
  /// deletion.
  static const String deleteAccountConfirmDialog = 'deleteAccountConfirmDialog';

  /// Modal route name logged by `AppNavigationObserver` for in-place
  /// re-authentication before sensitive account actions.
  static const String reauthConfirmDialog = 'reauthConfirmDialog';

  /// Route name for [AppRoutes.bookingSummary].
  static const String bookingSummary = 'bookingSummary';

  /// Route name for [AppRoutes.legal] (`LegalDocumentScreen`).
  static const String legal = 'legal';
}
