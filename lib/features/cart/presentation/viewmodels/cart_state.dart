import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';

/// Immutable UI & sync state emitted by [CartCubit].
final class CartState extends Equatable {
  /// Creates a [CartState].
  const CartState({
    this.items = const <CartItem>[],
    this.isLoading = false,
    this.isOfflineCache = false,
    this.syncErrorKey,
  });

  /// Cart items ordered newest first (`addedAtMs` descending).
  final List<CartItem> items;

  /// `true` while awaiting initial Firestore stream attachment for a signed-in user.
  final bool isLoading;

  /// `true` when Firestore has served offline-cached cart data for >= 1.5s.
  final bool isOfflineCache;

  /// Non-null when a Firestore cart read or write fails (permission/network).
  final CartSyncErrorKey? syncErrorKey;

  /// Total distinct stays currently in the cart.
  int get itemCount => items.length;

  /// Sum of `roomQty` across all stays currently in the cart.
  int get totalRoomCount =>
      items.fold<int>(0, (int sum, CartItem item) => sum + item.roomQty);

  /// Returns `true` when [stayId] matches any cart item's document ID or
  /// property `hotelId`.
  bool containsStay(String stayId) =>
      items.any((CartItem item) => item.id == stayId || item.hotelId == stayId);

  /// Returns the matching [CartItem] for document ID [cartItemId], or `null`.
  CartItem? itemFor(String cartItemId) {
    for (final CartItem item in items) {
      if (item.id == cartItemId) return item;
    }
    return null;
  }

  /// Returns the matching [CartItem] for exact stay [hotelId] and trip window
  /// ([arrivalDate], [departureDate]), or `null` when absent.
  CartItem? itemForTrip({
    required String hotelId,
    required String arrivalDate,
    required String departureDate,
  }) {
    final String cleanHotelId = hotelId.trim();
    final String cleanArrival = arrivalDate.trim();
    final String cleanDeparture = departureDate.trim();
    for (final CartItem item in items) {
      if (item.hotelId == cleanHotelId &&
          item.arrivalDate == cleanArrival &&
          item.departureDate == cleanDeparture) {
        return item;
      }
    }
    return null;
  }

  /// Returns an updated immutable [CartState].
  CartState copyWith({
    List<CartItem>? items,
    bool? isLoading,
    bool? isOfflineCache,
    CartSyncErrorKey? syncErrorKey,
    bool clearSyncError = false,
  }) {
    return CartState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isOfflineCache: isOfflineCache ?? this.isOfflineCache,
      syncErrorKey: clearSyncError ? null : (syncErrorKey ?? this.syncErrorKey),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        items,
        isLoading,
        isOfflineCache,
        syncErrorKey,
      ];
}
