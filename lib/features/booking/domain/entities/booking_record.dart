import 'package:equatable/equatable.dart';
import 'package:wanderstay/features/booking/domain/entities/checkout_models.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';
import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';

/// Lifecycle status of a persisted stay booking.
enum BookingStatus {
  /// Payment succeeded and booking is confirmed.
  confirmed,
}

/// Installed UPI payment application discovered on Android or iOS and surfaced
/// inside the unified `UPI Pay` section.
final class InstalledUpiApp extends Equatable {
  /// Creates an [InstalledUpiApp].
  const InstalledUpiApp({
    required this.id,
    required this.label,
  });

  /// Canonical Google Pay entry.
  static const InstalledUpiApp googlePay =
      InstalledUpiApp(id: 'gpay', label: 'Google Pay');

  /// Canonical PhonePe entry.
  static const InstalledUpiApp phonePe =
      InstalledUpiApp(id: 'phonepe', label: 'PhonePe');

  /// Canonical Paytm entry.
  static const InstalledUpiApp paytm =
      InstalledUpiApp(id: 'paytm', label: 'Paytm');

  /// Canonical BHIM entry.
  static const InstalledUpiApp bhim =
      InstalledUpiApp(id: 'bhim', label: 'BHIM');

  /// Canonical CRED entry.
  static const InstalledUpiApp cred =
      InstalledUpiApp(id: 'cred', label: 'CRED');

  /// Canonical Amazon Pay entry.
  static const InstalledUpiApp amazonPay =
      InstalledUpiApp(id: 'amazonpay', label: 'Amazon Pay');

  static const List<InstalledUpiApp> _knownApps = <InstalledUpiApp>[
    googlePay,
    phonePe,
    paytm,
    bhim,
    cred,
    amazonPay,
  ];

  /// Native platform channel identifier or Android package name.
  final String id;

  /// Human-readable app name shown inside `UPI Pay`.
  final String label;

  /// Parses either a `{id, name}` native payload map or a legacy string ID.
  static InstalledUpiApp? fromPlatform(Object? raw) {
    if (raw is Map<dynamic, dynamic>) {
      final String id = (raw['id'] as String? ?? '').trim();
      final String name = (raw['name'] as String? ?? '').trim();
      if (id.isEmpty && name.isEmpty) return null;
      return InstalledUpiApp(
        id: id.isNotEmpty ? id : name.toLowerCase(),
        label: name.isNotEmpty ? name : id,
      );
    }
    if (raw is String) {
      final String normalized = raw.trim().toLowerCase();
      for (final InstalledUpiApp app in _knownApps) {
        if (app.id == normalized) return app;
      }
    }
    return null;
  }

  @override
  List<Object?> get props => <Object?>[id, label];
}

/// Payment methods supported by Razorpay Checkout and displayed in WanderStay's
/// payment selector bottom sheet.
enum RazorpayPaymentMethod {
  /// Unified UPI payment channel (`upi`), covering Google Pay, PhonePe, Paytm, BHIM & all UPI apps.
  upi(channel: 'upi', displayLabel: 'UPI Pay'),

  /// Visa, Mastercard, or RuPay Credit/Debit card.
  card(channel: 'card', displayLabel: 'Credit or Debit Card'),

  /// Amazon Pay wallet.
  amazonPayWallet(channel: 'wallet', displayLabel: 'Amazon Pay'),

  /// Mobikwik wallet.
  mobikwikWallet(channel: 'wallet', displayLabel: 'Mobikwik'),

  /// Freecharge wallet.
  freechargeWallet(channel: 'wallet', displayLabel: 'Freecharge'),

  /// LazyPay Buy Now Pay Later.
  lazyPay(channel: 'paylater', displayLabel: 'LazyPay'),

  /// Simpl Pay Later.
  simpl(channel: 'paylater', displayLabel: 'Simpl'),

  /// Netbanking across major Indian banks.
  netbanking(channel: 'netbanking', displayLabel: 'Netbanking');

  const RazorpayPaymentMethod({
    required this.channel,
    required this.displayLabel,
  });

  /// Razorpay Checkout `method` key (`upi`, `card`, `wallet`, `paylater`, `netbanking`).
  final String channel;

  /// Human-readable method name stored on confirmation & trip metadata.
  final String displayLabel;
}

/// Fine-grained processing stages emitted by [PaymentService] so UI overlays
/// reflect backend order creation, Razorpay Checkout, and server verification.
enum PaymentStage {
  /// Calling Vercel/Render backend to create a Razorpay `order_id`.
  creatingOrder,

  /// Opening / awaiting Razorpay Checkout UI callback.
  authorizing,

  /// Calling Vercel/Render backend to verify `{orderId, paymentId, signature}`.
  verifying,
}

/// Result returned by `PaymentService.processPayment` from Razorpay Checkout.
final class PaymentAttemptResult extends Equatable {
  /// Creates a [PaymentAttemptResult].
  const PaymentAttemptResult({
    required this.succeeded,
    required this.attemptId,
    this.paymentId,
    this.orderId,
    this.signature,
    this.methodLabel,
    this.errorCode,
    this.errorMessage,
    this.isCancelled = false,
    this.isMissingKey = false,
    this.isMissingBackendUrl = false,
  });

  /// `true` when Razorpay payment succeeded AND backend signature verified.
  final bool succeeded;

  /// Unique attempt ID bound to this payment execution.
  final String attemptId;

  /// Razorpay `paymentId` (`pay_...`) on success.
  final String? paymentId;

  /// Razorpay `orderId` (`order_...`) created by the payment backend.
  final String? orderId;

  /// Razorpay HMAC signature verified by the payment backend.
  final String? signature;

  /// Selected payment method display label (e.g. `Google Pay UPI`).
  final String? methodLabel;

  /// Razorpay error code when [succeeded] is `false`.
  final int? errorCode;

  /// Gateway or server verification error message when [succeeded] is `false`.
  final String? errorMessage;

  /// `true` when the guest dismissed/cancelled Razorpay Checkout.
  final bool isCancelled;

  /// `true` when `RAZORPAY_KEY_ID` was omitted from `--dart-define-from-file=.env`.
  final bool isMissingKey;

  /// `true` when `PAYMENT_API_BASE_URL` was omitted from build configuration.
  final bool isMissingBackendUrl;

  @override
  List<Object?> get props => <Object?>[
        succeeded,
        attemptId,
        paymentId,
        orderId,
        signature,
        methodLabel,
        errorCode,
        errorMessage,
        isCancelled,
        isMissingKey,
        isMissingBackendUrl,
      ];
}

/// Immutable confirmed stay booking stored at
/// `WanderStay/data/users/{uid}/bookings/{bookingId}` (and locally when queued
/// for post-payment reconciliation).
///
/// Stores only a masked reference to the guest's Booking Profile (`guestName`,
/// `guestEmail`, `guestPhone`, `govtIdMasked`); raw Govt ID and raw PIN never
/// enter booking documents.
final class BookingRecord extends Equatable {
  /// Creates a [BookingRecord].
  const BookingRecord({
    required this.id,
    required this.uid,
    required this.attemptId,
    required this.stayId,
    required this.stayName,
    required this.coverPhotoUrl,
    required this.city,
    required this.country,
    required this.roomName,
    required this.bedSummary,
    required this.policyText,
    required this.arrivalDate,
    required this.departureDate,
    required this.nights,
    required this.roomQty,
    required this.adults,
    required this.subtotalAmount,
    required this.taxesAmount,
    required this.totalAmount,
    required this.currencyCode,
    required this.status,
    required this.createdAtMs,
    required this.checkinProfileId,
    required this.guestName,
    required this.guestEmail,
    required this.guestPhone,
    required this.govtIdMasked,
    this.paymentMethod = '',
    this.paymentId = '',
    this.orderId = '',
    this.isForeignVisitor = false,
    this.isPendingSync = false,
  });

  /// Builds a deterministic [BookingRecord] from a checked-out stay item,
  /// [attemptId], and active masked [profile].
  factory BookingRecord.fromCheckoutStay({
    required String uid,
    required String attemptId,
    required int index,
    required CheckoutStaySummary stay,
    required CheckinProfile profile,
    required int createdAtMs,
    String paymentMethod = '',
    String paymentId = '',
    String orderId = '',
  }) {
    final CartItem item = stay.item;
    final String policyText = item.policyNotes.isNotEmpty
        ? item.policyNotes.join(' · ')
        : item.cancellationSummary.trim();

    return BookingRecord(
      id: '${attemptId}_$index',
      uid: uid,
      attemptId: attemptId,
      stayId: item.hotelId,
      stayName: item.listing.name,
      coverPhotoUrl: item.listing.coverPhotoUrl,
      city: item.listing.city,
      country: item.listing.country,
      roomName: item.roomName,
      bedSummary: item.bedSummary,
      policyText: policyText,
      arrivalDate: item.arrivalDate,
      departureDate: item.departureDate,
      nights: item.effectiveNights,
      roomQty: item.roomQty,
      adults: item.adults,
      subtotalAmount: stay.effectiveSubtotal,
      taxesAmount: stay.effectiveTaxes,
      totalAmount: stay.effectiveTotal,
      currencyCode: stay.currencyCode,
      status: BookingStatus.confirmed,
      createdAtMs: createdAtMs,
      checkinProfileId: profile.id,
      guestName: profile.fullName,
      guestEmail: profile.email,
      guestPhone: profile.phone,
      govtIdMasked: profile.govtIdMasked,
      paymentMethod: paymentMethod,
      paymentId: paymentId,
      orderId: orderId,
      isForeignVisitor: profile.isForeignVisitor,
    );
  }

  /// Unique booking document ID (`${attemptId}_$index`).
  final String id;

  /// Owner Firebase Auth UID.
  final String uid;

  /// Idempotency payment attempt ID preventing duplicate bookings on retry.
  final String attemptId;

  /// Property `hotel_id`.
  final String stayId;

  /// Snapshot stay title.
  final String stayName;

  /// Snapshot cover image URL.
  final String coverPhotoUrl;

  /// Snapshot city.
  final String city;

  /// Snapshot country.
  final String country;

  /// Snapshot selected room name.
  final String roomName;

  /// Snapshot bed configuration summary.
  final String bedSummary;

  /// Snapshot cancellation / property policy text.
  final String policyText;

  /// ISO `YYYY-MM-DD` arrival date.
  final String arrivalDate;

  /// ISO `YYYY-MM-DD` departure date.
  final String departureDate;

  /// Stay duration in nights.
  final int nights;

  /// Booked room count.
  final int roomQty;

  /// Adult guest count.
  final int adults;

  /// Room subtotal in [currencyCode].
  final double subtotalAmount;

  /// Taxes & excluded charges in [currencyCode].
  final double taxesAmount;

  /// Grand total paid in [currencyCode].
  final double totalAmount;

  /// ISO currency code (`USD`, `INR`, etc.).
  final String currencyCode;

  /// Confirmed status (`confirmed`).
  final BookingStatus status;

  /// UTC epoch milliseconds when confirmed.
  final int createdAtMs;

  /// Referenced Booking Profile document ID.
  final String checkinProfileId;

  /// Masked Booking Profile guest name.
  final String guestName;

  /// Masked Booking Profile email.
  final String guestEmail;

  /// Masked Booking Profile phone number.
  final String guestPhone;

  /// Masked Government ID (`XXXX XXXX 9012`, empty for foreign visitor).
  final String govtIdMasked;

  /// Payment method label used during Razorpay Checkout (e.g. `Google Pay UPI`).
  final String paymentMethod;

  /// Razorpay payment reference (`pay_...`), when available.
  final String paymentId;

  /// Razorpay Order reference (`order_...`), when created via payment backend.
  final String orderId;

  /// Whether visitor passport check applies at property check-in.
  final bool isForeignVisitor;

  /// `true` when loaded from local pending reconciliation queue.
  final bool isPendingSync;

  /// Returns an updated copy with [isPendingSync] overridden.
  BookingRecord copyWith({bool? isPendingSync}) {
    return BookingRecord(
      id: id,
      uid: uid,
      attemptId: attemptId,
      stayId: stayId,
      stayName: stayName,
      coverPhotoUrl: coverPhotoUrl,
      city: city,
      country: country,
      roomName: roomName,
      bedSummary: bedSummary,
      policyText: policyText,
      arrivalDate: arrivalDate,
      departureDate: departureDate,
      nights: nights,
      roomQty: roomQty,
      adults: adults,
      subtotalAmount: subtotalAmount,
      taxesAmount: taxesAmount,
      totalAmount: totalAmount,
      currencyCode: currencyCode,
      status: status,
      createdAtMs: createdAtMs,
      checkinProfileId: checkinProfileId,
      guestName: guestName,
      guestEmail: guestEmail,
      guestPhone: guestPhone,
      govtIdMasked: govtIdMasked,
      paymentMethod: paymentMethod,
      paymentId: paymentId,
      orderId: orderId,
      isForeignVisitor: isForeignVisitor,
      isPendingSync: isPendingSync ?? this.isPendingSync,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        uid,
        attemptId,
        stayId,
        stayName,
        coverPhotoUrl,
        city,
        country,
        roomName,
        bedSummary,
        policyText,
        arrivalDate,
        departureDate,
        nights,
        roomQty,
        adults,
        subtotalAmount,
        taxesAmount,
        totalAmount,
        currencyCode,
        status,
        createdAtMs,
        checkinProfileId,
        guestName,
        guestEmail,
        guestPhone,
        govtIdMasked,
        paymentMethod,
        paymentId,
        orderId,
        isForeignVisitor,
        isPendingSync,
      ];
}

/// Snapshot emitted by `BookingRepository.watchBookings` carrying cloud metadata.
final class BookingSyncSnapshot extends Equatable {
  /// Creates a [BookingSyncSnapshot].
  const BookingSyncSnapshot({
    required this.bookings,
    this.isFromCache = false,
    this.hasPendingWrites = false,
  });

  /// Confirmed bookings ordered newest-first (`createdAtMs` descending).
  final List<BookingRecord> bookings;

  /// `true` when Firestore served the snapshot from its offline cache.
  final bool isFromCache;

  /// `true` when Firestore has unacknowledged local writes.
  final bool hasPendingWrites;

  @override
  List<Object?> get props => <Object?>[bookings, isFromCache, hasPendingWrites];
}
