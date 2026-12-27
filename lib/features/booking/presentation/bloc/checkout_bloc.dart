import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/features/auth/domain/entities/auth_user.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/booking/domain/entities/checkout_models.dart';
import 'package:wanderstay/features/booking/presentation/bloc/checkout_event.dart';
import 'package:wanderstay/features/booking/presentation/bloc/checkout_state.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';
import 'package:wanderstay/features/cart/presentation/viewmodels/cart_cubit.dart';
import 'package:wanderstay/features/cart/presentation/viewmodels/cart_state.dart';
import 'package:wanderstay/features/profile/domain/entities/user_profile.dart';
import 'package:wanderstay/features/profile/presentation/viewmodels/user_profile_cubit.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';
import 'package:wanderstay/features/stay_detail/domain/repositories/stay_detail_repository.dart';

/// Coordinates Checkout initialization, single-stay vs. full-cart resolution,
/// automatic post-auth Cart sync, pre-payment rate verification, and guest
/// contact prefill/submission.
class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  /// Creates a [CheckoutBloc].
  CheckoutBloc({
    required StayDetailRepository stayDetailRepository,
    CartCubit? cartCubit,
    SessionCubit? sessionCubit,
    UserProfileCubit? userProfileCubit,
    DateTime Function()? now,
  })  : _stayDetailRepository = stayDetailRepository,
        _cartCubit = cartCubit,
        _sessionCubit = sessionCubit,
        _userProfileCubit = userProfileCubit,
        _now = now ?? DateTime.now,
        super(const CheckoutState()) {
    on<CheckoutStarted>(_onStarted);
    on<CheckoutRateRechecked>(_onRateRechecked);
    on<CheckoutGuestDetailsChanged>(_onGuestDetailsChanged);
    on<CheckoutSubmitted>(_onSubmitted);
  }

  final StayDetailRepository _stayDetailRepository;
  final CartCubit? _cartCubit;
  final SessionCubit? _sessionCubit;
  final UserProfileCubit? _userProfileCubit;
  final DateTime Function() _now;

  Future<void> _onStarted(
    CheckoutStarted event,
    Emitter<CheckoutState> emit,
  ) async {
    final ({String name, String email}) prefill = _resolveAccountPrefill();
    emit(
      state.copyWith(
        status: CheckoutStatus.loading,
        source: event.source,
        rateStatus: CheckoutRateStatus.unverified,
        guestName:
            state.guestName.trim().isNotEmpty ? state.guestName : prefill.name,
        guestEmail: state.guestEmail.trim().isNotEmpty
            ? state.guestEmail
            : prefill.email,
        clearPendingPayment: true,
      ),
    );

    final List<CartItem> resolvedItems = event.source == CheckoutSource.detail
        ? await _resolveDetailCheckoutItem(event)
        : await _resolveCartCheckoutItems(event);

    if (resolvedItems.isEmpty) {
      emit(
        state.copyWith(
          status: CheckoutStatus.unavailable,
          stays: const <CheckoutStaySummary>[],
          rateStatus: CheckoutRateStatus.unverified,
        ),
      );
      return;
    }

    final List<CheckoutStaySummary> summaries = resolvedItems
        .map((CartItem item) => CheckoutStaySummary(item: item))
        .toList(growable: false);

    emit(
      state.copyWith(
        status: CheckoutStatus.ready,
        stays: summaries,
        rateStatus: CheckoutRateStatus.verifying,
      ),
    );

    await _recheckRates(emit, summaries);
  }

  Future<void> _onRateRechecked(
    CheckoutRateRechecked event,
    Emitter<CheckoutState> emit,
  ) async {
    if (state.stays.isEmpty ||
        state.rateStatus == CheckoutRateStatus.verifying) {
      return;
    }
    emit(state.copyWith(rateStatus: CheckoutRateStatus.verifying));
    await _recheckRates(emit, state.stays);
  }

  void _onGuestDetailsChanged(
    CheckoutGuestDetailsChanged event,
    Emitter<CheckoutState> emit,
  ) {
    emit(
      state.copyWith(
        guestName: event.guestName ?? state.guestName,
        guestEmail: event.guestEmail ?? state.guestEmail,
        guestPhone: event.guestPhone ?? state.guestPhone,
      ),
    );
  }

  void _onSubmitted(
    CheckoutSubmitted event,
    Emitter<CheckoutState> emit,
  ) {
    if (state.status != CheckoutStatus.ready || state.stays.isEmpty) return;

    final profile = event.checkinProfile;
    final String resolvedName =
        profile != null ? profile.fullName.trim() : state.guestName.trim();
    final String resolvedEmail =
        profile != null ? profile.email.trim() : state.guestEmail.trim();
    final String resolvedPhone =
        profile != null ? profile.phone.trim() : state.guestPhone.trim();

    final CheckoutPaymentArgs paymentArgs = CheckoutPaymentArgs(
      source: state.source,
      stays: state.stays,
      guestName: resolvedName,
      guestEmail: resolvedEmail,
      guestPhone: resolvedPhone,
      checkinProfileId: profile?.id,
      govtIdMasked: profile?.govtIdMasked,
      checkinPinHash: profile?.checkinPinHash,
      isForeignVisitor: profile?.isForeignVisitor ?? false,
    );

    emit(
      state.copyWith(
        guestName: resolvedName,
        guestEmail: resolvedEmail,
        guestPhone: resolvedPhone,
        pendingPaymentArgs: paymentArgs,
        paymentLaunchSequence: state.paymentLaunchSequence + 1,
      ),
    );
  }

  ({String name, String email}) _resolveAccountPrefill() {
    final AuthUser? authUser = _sessionCubit?.state.user;
    final UserProfile? profile = _userProfileCubit?.state.profile;
    final String rawName = (profile?.displayName.trim().isNotEmpty == true)
        ? profile!.displayName.trim()
        : (authUser?.displayName.trim() ?? '');
    final String rawEmail = (profile?.email.trim().isNotEmpty == true)
        ? profile!.email.trim()
        : (authUser?.email.trim() ?? '');
    return (name: rawName, email: rawEmail);
  }

  Future<List<CartItem>> _resolveDetailCheckoutItem(
    CheckoutStarted event,
  ) async {
    final CheckoutArgs? args = event.args;
    final String hotelId = (args?.stayId ?? event.stayId ?? '').trim();
    if (hotelId.isEmpty) return const <CartItem>[];

    final ({DateTime arrival, DateTime departure, int nights}) dates =
        _normalizeTripDates(
      args?.arrivalDate ?? event.arrivalDate,
      args?.departureDate ?? event.departureDate,
    );
    final int adults =
        (args?.adults ?? event.adults) < 1 ? 1 : (args?.adults ?? event.adults);
    final int roomQty = (args?.roomQty ?? event.roomQty) < 1
        ? 1
        : (args?.roomQty ?? event.roomQty);

    CartItem? resolvedItem;
    if (args?.cartItems.isNotEmpty == true) {
      resolvedItem = args!.cartItems.first;
    } else if (args?.stayDetails != null) {
      resolvedItem = CartItem.fromStayDetails(
        details: args!.stayDetails!,
        arrivalDate: dates.arrival,
        departureDate: dates.departure,
        nights: dates.nights,
        adults: adults,
        roomQty: roomQty,
        timestampMs: _now().toUtc().millisecondsSinceEpoch,
      );
    } else {
      try {
        final result = await _stayDetailRepository.getHotelDetails(
          hotelId: hotelId,
          arrivalDate: dates.arrival,
          departureDate: dates.departure,
          adults: adults,
          roomQty: roomQty,
          previewListing: args?.previewListing,
          useCache: AppConstants.useExploreCache,
        );
        if (result.items.isNotEmpty) {
          resolvedItem = CartItem.fromStayDetails(
            details: result.items.first,
            arrivalDate: dates.arrival,
            departureDate: dates.departure,
            nights: dates.nights,
            adults: adults,
            roomQty: roomQty,
            timestampMs: _now().toUtc().millisecondsSinceEpoch,
          );
        }
      } on Exception {
        // Fall back to existing matching item in Cart if API/cache unavailable.
        resolvedItem = _cartCubit?.state.itemForTrip(
          hotelId: hotelId,
          arrivalDate: _formatIsoDate(dates.arrival),
          departureDate: _formatIsoDate(dates.departure),
        );
      }
    }

    if (resolvedItem == null) return const <CartItem>[];

    // Guarantee single stay is present in Cart (handles post-guest-login redirect
    // directly into `/explore/listing/:id/checkout` as well as in-app Checkout).
    await _ensureStayInCartIfNeeded(resolvedItem);
    return <CartItem>[resolvedItem];
  }

  Future<List<CartItem>> _resolveCartCheckoutItems(
    CheckoutStarted event,
  ) async {
    final CheckoutArgs? args = event.args;
    if (args?.cartItems.isNotEmpty == true) {
      return args!.cartItems;
    }

    final CartCubit? cart = _cartCubit;
    if (cart == null) return const <CartItem>[];

    // Wait briefly if CartCubit is still fetching initial Firestore snapshot
    // right after a post-sign-in redirect to `/cart/checkout`.
    if (cart.state.isLoading && cart.state.items.isEmpty) {
      try {
        final CartState settled = await cart.stream
            .firstWhere((CartState s) => !s.isLoading || s.items.isNotEmpty)
            .timeout(const Duration(seconds: 3));
        return settled.items;
      } on Exception {
        return cart.state.items;
      }
    }

    return cart.state.items;
  }

  Future<void> _ensureStayInCartIfNeeded(CartItem item) async {
    final CartCubit? cart = _cartCubit;
    if (cart == null) return;
    final AuthTier tier = _sessionCubit?.state.tier ?? AuthTier.guest;
    if (_sessionCubit != null && tier == AuthTier.guest) return;

    final CartItem? existing = cart.state.itemForTrip(
      hotelId: item.hotelId,
      arrivalDate: item.arrivalDate,
      departureDate: item.departureDate,
    );
    if (existing == null || existing.roomQty != item.roomQty) {
      await cart.addToCart(item);
    }
  }

  Future<void> _recheckRates(
    Emitter<CheckoutState> emit,
    List<CheckoutStaySummary> baseSummaries,
  ) async {
    final List<CheckoutStaySummary> updatedSummaries = <CheckoutStaySummary>[];
    bool anyRateUpdated = false;
    bool anyRecheckFailed = false;

    for (final CheckoutStaySummary summary in baseSummaries) {
      final CartItem item = summary.item;
      final ({DateTime arrival, DateTime departure, int nights}) dates =
          _normalizeTripDates(
        DateTime.tryParse(item.arrivalDate),
        DateTime.tryParse(item.departureDate),
      );

      try {
        final result = await _stayDetailRepository.getHotelDetails(
          hotelId: item.hotelId,
          arrivalDate: dates.arrival,
          departureDate: dates.departure,
          adults: item.adults,
          roomQty: item.roomQty,
          previewListing: item.listing,
          useCache: AppConstants.useExploreCache,
        );
        if (result.items.isEmpty) {
          updatedSummaries.add(summary);
          continue;
        }
        final StayDetails details = result.items.first;
        final CartItem refreshedSnapshot = CartItem.fromStayDetails(
          details: details,
          arrivalDate: dates.arrival,
          departureDate: dates.departure,
          nights: item.effectiveNights,
          adults: item.adults,
          roomQty: item.roomQty,
          timestampMs: item.addedAtMs,
        );

        final CheckoutStaySummary refreshedSummary = summary.withRefreshedRate(
          subtotal: refreshedSnapshot.totalForSelectedRooms,
          taxes: refreshedSnapshot.excludedChargesForSelectedRooms ?? 0.0,
          currencyCode: refreshedSnapshot.currencyCode,
        );
        if (refreshedSummary.hasRateChange) {
          anyRateUpdated = true;
        }
        updatedSummaries.add(refreshedSummary);
      } on Exception {
        anyRecheckFailed = true;
        updatedSummaries.add(summary);
      }
    }

    final CheckoutRateStatus nextRateStatus = anyRateUpdated
        ? CheckoutRateStatus.rateUpdated
        : (anyRecheckFailed
            ? CheckoutRateStatus.unavailableOffline
            : CheckoutRateStatus.verifiedUnchanged);

    emit(
      state.copyWith(
        stays: updatedSummaries,
        rateStatus: nextRateStatus,
      ),
    );
  }

  ({DateTime arrival, DateTime departure, int nights}) _normalizeTripDates(
    DateTime? rawArrival,
    DateTime? rawDeparture,
  ) {
    final DateTime today = _now();
    final DateTime defaultArrival =
        DateTime(today.year, today.month, today.day).add(
      const Duration(days: 1),
    );
    final DateTime arrival = rawArrival != null
        ? DateTime(rawArrival.year, rawArrival.month, rawArrival.day)
        : defaultArrival;
    DateTime departure = rawDeparture != null
        ? DateTime(rawDeparture.year, rawDeparture.month, rawDeparture.day)
        : arrival.add(const Duration(days: 3));
    if (!departure.isAfter(arrival)) {
      departure = arrival.add(const Duration(days: 3));
    }
    final int nights = departure.difference(arrival).inDays;
    return (
      arrival: arrival,
      departure: departure,
      nights: nights < 1 ? 1 : nights,
    );
  }

  static String _formatIsoDate(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
