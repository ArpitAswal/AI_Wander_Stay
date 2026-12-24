/// Centralized Cloud Firestore collection and document path constants for
/// WanderStay (`rules/platforms/flutter-firebase.md` §2).
///
/// Kept separate from `AppConstants` per `CLAUDE.md` §3 so cloud schema paths
/// live in one single source of truth.
abstract final class FirestorePaths {
  /// Root collection storing user profile documents (`users/{uid}`).
  static const String users = 'users';

  /// Subcollection under a user document storing saved stay IDs.
  static const String savedStays = 'saved_stays';

  /// Subcollection under a user document storing stay booking cart items.
  static const String cart = 'cart';

  /// Subcollection under a user document storing booking summaries.
  static const String bookings = 'bookings';

  /// Subcollection under a user document storing recent search history.
  static const String searchHistory = 'search_history';

  /// Returns the document path `users/{uid}` for a given [uid].
  static String userDocument(String uid) => '$users/$uid';

  /// Returns the subcollection path `users/{uid}/saved_stays`.
  static String userSavedStays(String uid) => '$users/$uid/$savedStays';

  /// Returns the document path `users/{uid}/saved_stays/{stayId}`.
  static String userSavedStay(String uid, String stayId) =>
      '$users/$uid/$savedStays/$stayId';

  /// Returns the subcollection path `users/{uid}/cart`.
  static String userCart(String uid) => '$users/$uid/$cart';

  /// Returns the document path `users/{uid}/cart/{hotelId}`.
  static String userCartItem(String uid, String hotelId) =>
      '$users/$uid/$cart/$hotelId';

  /// Returns the subcollection path `users/{uid}/bookings`.
  static String userBookings(String uid) => '$users/$uid/$bookings';

  /// Returns the subcollection path `users/{uid}/search_history`.
  static String userSearchHistory(String uid) => '$users/$uid/$searchHistory';
}
