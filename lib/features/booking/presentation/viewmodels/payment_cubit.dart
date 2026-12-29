import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';
import 'package:wanderstay/features/booking/domain/entities/checkout_models.dart';
import 'package:wanderstay/features/booking/domain/repositories/booking_repository.dart';
import 'package:wanderstay/features/booking/domain/services/payment_service.dart';
import 'package:wanderstay/features/booking/presentation/viewmodels/payment_state.dart';
import 'package:wanderstay/features/booking/presentation/viewmodels/trips_cubit.dart';
import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';
import 'package:wanderstay/features/checkin_profile/presentation/viewmodels/checkin_profile_cubit.dart';

/// Route-scoped [Cubit] orchestrating idempotent Razorpay order creation,
/// Checkout authorization, server HMAC verification, live Booking Profile
/// validation, atomic Firestore booking + cart removal batching, and local
/// pending fallback on save failure.
class PaymentCubit extends Cubit<PaymentState> {
  /// Creates a [PaymentCubit].
  PaymentCubit({
    required PaymentService paymentService,
    required BookingRepository bookingRepository,
    SessionCubit? sessionCubit,
    CheckinProfileCubit? checkinProfileCubit,
    TripsCubit? tripsCubit,
    DateTime Function()? now,
  })  : _paymentService = paymentService,
        _bookingRepository = bookingRepository,
        _sessionCubit = sessionCubit,
        _checkinProfileCubit = checkinProfileCubit,
        _tripsCubit = tripsCubit,
        _now = now ?? DateTime.now,
        super(const PaymentState());

  final PaymentService _paymentService;
  final BookingRepository _bookingRepository;
  final SessionCubit? _sessionCubit;
  final CheckinProfileCubit? _checkinProfileCubit;
  final TripsCubit? _tripsCubit;
  final DateTime Function() _now;
  int _attemptCounter = 0;

  /// Creates an order, launches Razorpay Checkout for [method], verifies the
  /// payment signature on the backend, and persists bookings atomically.
  Future<void> submitPayment({
    required CheckoutPaymentArgs args,
    required RazorpayPaymentMethod method,
    required int amountMinorUnits,
    required String currencyCode,
    required String stayDescription,
    String? themeHexColor,
  }) async {
    if (state.isProcessing || state.isSuccess) return;

    final String uid = _sessionCubit?.state.user?.uid.trim() ?? '';
    final CheckinProfile? verifiedProfile = _verifyBookingProfile(args);
    if (uid.isEmpty || verifiedProfile == null) {
      emit(state.copyWith(status: PaymentStatus.missingProfile));
      return;
    }

    // Generate one fresh attemptId per new payment try; failed/cancelled tries
    // clear attemptId so retries start cleanly while post-payment save retries
    // reuse the paid ID.
    final int timestampMs = _now().toUtc().millisecondsSinceEpoch;
    final String attemptId =
        state.attemptId ?? 'att_${timestampMs}_${++_attemptCounter}';

    emit(
      state.copyWith(
        selectedMethod: method,
        status: PaymentStatus.processing,
        processingPhase: PaymentProcessingPhase.creatingOrder,
        attemptId: attemptId,
        clearPaymentId: true,
        clearOrderId: true,
        clearFailure: true,
      ),
    );

    final PaymentAttemptResult result = await _paymentService.processPayment(
      attemptId: attemptId,
      amountMinorUnits: amountMinorUnits,
      currencyCode: currencyCode,
      stayDescription: stayDescription,
      guestName: verifiedProfile.fullName,
      guestEmail: verifiedProfile.email,
      guestPhone: verifiedProfile.phone,
      method: method,
      themeHexColor: themeHexColor,
      onStageChanged: (PaymentStage stage) {
        if (isClosed) return;
        final PaymentProcessingPhase nextPhase = switch (stage) {
          PaymentStage.creatingOrder => PaymentProcessingPhase.creatingOrder,
          PaymentStage.authorizing => PaymentProcessingPhase.authorizing,
          PaymentStage.verifying => PaymentProcessingPhase.verifying,
        };
        if (state.isProcessing && state.processingPhase != nextPhase) {
          emit(state.copyWith(processingPhase: nextPhase));
        }
      },
    );

    if (isClosed) return;

    if (!result.succeeded) {
      emit(
        state.copyWith(
          status: PaymentStatus.failed,
          clearAttemptId: true,
          failureMessage: result.errorMessage,
          failureWasCancelled: result.isCancelled,
          failureWasMissingKey: result.isMissingKey,
          failureWasMissingBackendUrl: result.isMissingBackendUrl,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: PaymentStatus.processing,
        processingPhase: PaymentProcessingPhase.confirming,
        paymentId: result.paymentId,
        orderId: result.orderId,
      ),
    );

    final String methodLabel = result.methodLabel?.trim().isNotEmpty == true
        ? result.methodLabel!.trim()
        : method.displayLabel;
    final String paymentId = result.paymentId?.trim() ?? '';
    final String orderId = result.orderId?.trim() ?? '';

    final List<BookingRecord> records = <BookingRecord>[
      for (int i = 0; i < args.stays.length; i++)
        BookingRecord.fromCheckoutStay(
          uid: uid,
          attemptId: attemptId,
          index: i,
          stay: args.stays[i],
          profile: verifiedProfile,
          createdAtMs: timestampMs,
          paymentMethod: methodLabel,
          paymentId: paymentId,
          orderId: orderId,
        ),
    ];
    final List<String> cartDocIds = args.stays
        .map((CheckoutStaySummary s) => s.item.id)
        .toList(growable: false);

    final ({bool savedToCloud, List<BookingRecord> bookings}) outcome =
        await _bookingRepository.commitConfirmedBookings(
      uid: uid,
      attemptId: attemptId,
      bookings: records,
      cartDocIdsToRemove: cartDocIds,
    );

    if (isClosed) return;

    _tripsCubit?.recordCommittedBookings(
      outcome.bookings,
      savedToCloud: outcome.savedToCloud,
    );

    emit(
      state.copyWith(
        status: outcome.savedToCloud
            ? PaymentStatus.confirmed
            : PaymentStatus.confirmedPendingSync,
        confirmedBookings: outcome.bookings,
      ),
    );
  }

  CheckinProfile? _verifyBookingProfile(CheckoutPaymentArgs args) {
    final CheckinProfileCubit? checkinCubit = _checkinProfileCubit;
    if (checkinCubit != null) {
      final List<CheckinProfile> profiles = checkinCubit.state.profiles;
      if (profiles.isEmpty) return null;

      final String? targetId = args.checkinProfileId?.trim();
      CheckinProfile? matched;
      if (targetId != null && targetId.isNotEmpty) {
        for (final CheckinProfile p in profiles) {
          if (p.id == targetId) {
            matched = p;
            break;
          }
        }
      } else {
        matched = checkinCubit.state.activeProfile;
      }

      if (matched == null || !_isProfileValid(matched)) return null;
      return matched;
    }

    // Fallback when launched in isolated route tests without CheckinProfileCubit.
    final String name = args.guestName.trim();
    final String email = args.guestEmail.trim();
    final String phone = args.guestPhone.trim();
    if (name.isEmpty || email.isEmpty || phone.isEmpty) return null;
    return CheckinProfile(
      id: args.checkinProfileId ?? 'profile_fallback',
      uid: _sessionCubit?.state.user?.uid ?? '',
      fullName: name,
      email: email,
      phone: phone,
      govtIdMasked: args.govtIdMasked ?? '',
      govtIdHash: '',
      checkinPinHash: args.checkinPinHash ?? '',
      isForeignVisitor: args.isForeignVisitor,
      hasCheckinPin: (args.checkinPinHash ?? '').isNotEmpty,
      createdAtMs: 0,
      updatedAtMs: 0,
    );
  }

  static bool _isProfileValid(CheckinProfile profile) {
    return profile.fullName.trim().isNotEmpty &&
        profile.email.trim().isNotEmpty &&
        profile.phone.trim().isNotEmpty &&
        profile.hasCheckinPin &&
        (profile.isForeignVisitor || profile.govtIdMasked.trim().isNotEmpty);
  }
}
