/// Centralized Cloud Firestore collection and document path constants for
/// WanderStay (`rules/platforms/flutter-firebase.md` §2).
///
/// Kept separate from `AppConstants` per `CLAUDE.md` §3 so cloud schema paths
/// live in one single source of truth.
abstract final class FirestorePaths {
  /// Top-level application collection prefix isolating all WanderStay cloud data.
  static const String appRoot = 'WanderStay';

  /// Root application container document (`WanderStay/data`).
  static const String appDoc = 'data';

  /// Collection path storing user profile documents (`WanderStay/data/users`).
  static const String users = '$appRoot/$appDoc/users';

  /// Subcollection under a user document storing saved stay IDs.
  static const String savedStays = 'saved_stays';

  /// Subcollection under a user document storing stay booking cart items.
  static const String cart = 'cart';

  /// Subcollection under a user document storing guest check-in verification
  /// profiles (maximum 2 profiles per user).
  static const String checkinProfiles = 'checkin_profiles';

  /// Subcollection under a user document storing booking summaries (supports
  /// filtering/ordering by `arrivalDate` and `createdAtMs`).
  static const String bookings = 'bookings';

  /// Subcollection under a user document storing recent search history.
  static const String searchHistory = 'search_history';

  /// Returns the document path `WanderStay/data/users/{uid}` for a given [uid].
  static String userDocument(String uid) => '$users/$uid';

  /// Returns the subcollection path `WanderStay/data/users/{uid}/saved_stays`.
  static String userSavedStays(String uid) => '$users/$uid/$savedStays';

  /// Returns the document path `WanderStay/data/users/{uid}/saved_stays/{stayId}`.
  static String userSavedStay(String uid, String stayId) =>
      '$users/$uid/$savedStays/$stayId';

  /// Returns the subcollection path `WanderStay/data/users/{uid}/cart`.
  static String userCart(String uid) => '$users/$uid/$cart';

  /// Returns the document path `WanderStay/data/users/{uid}/cart/{hotelId}`.
  static String userCartItem(String uid, String hotelId) =>
      '$users/$uid/$cart/$hotelId';

  /// Returns the subcollection path `WanderStay/data/users/{uid}/checkin_profiles`.
  static String userCheckinProfiles(String uid) =>
      '$users/$uid/$checkinProfiles';

  /// Returns the document path
  /// `WanderStay/data/users/{uid}/checkin_profiles/{profileId}`.
  static String userCheckinProfile(String uid, String profileId) =>
      '$users/$uid/$checkinProfiles/$profileId';

  /// Returns the subcollection path `WanderStay/data/users/{uid}/bookings`.
  static String userBookings(String uid) => '$users/$uid/$bookings';

  /// Returns the document path `WanderStay/data/users/{uid}/bookings/{bookingId}`.
  static String userBooking(String uid, String bookingId) =>
      '$users/$uid/$bookings/$bookingId';

  /// Returns the subcollection path `WanderStay/data/users/{uid}/search_history`.
  static String userSearchHistory(String uid) => '$users/$uid/$searchHistory';
}
