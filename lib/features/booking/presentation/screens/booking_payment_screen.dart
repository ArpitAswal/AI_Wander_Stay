import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/utils/loading_overlay.dart';
import 'package:wanderstay/core/utils/price_formatter.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';
import 'package:wanderstay/features/booking/domain/entities/checkout_models.dart';
import 'package:wanderstay/features/booking/domain/repositories/booking_repository.dart';
import 'package:wanderstay/features/booking/domain/services/payment_service.dart';
import 'package:wanderstay/features/booking/presentation/viewmodels/payment_cubit.dart';
import 'package:wanderstay/features/booking/presentation/viewmodels/payment_state.dart';
import 'package:wanderstay/features/booking/presentation/viewmodels/trips_cubit.dart';
import 'package:wanderstay/features/booking/presentation/widgets/checkout_price_breakdown.dart';
import 'package:wanderstay/features/booking/presentation/widgets/razorpay_payment_method_sheet.dart';
import 'package:wanderstay/features/checkin_profile/presentation/viewmodels/checkin_profile_cubit.dart';

/// Verified-only Razorpay Payment & Booking Confirmation screen reached from
/// Checkout.
///
/// - **Initial state**: Renders one centered booking confirmation container box
///   (total, guest name/phone rows, stay count, and full stay names) plus
///   **`Confirm & Pay`** and **`Explore stays`**.
/// - **Processing state**: Locks Back (`PopScope(canPop: false)`) and displays
///   staged `LoadingOverlay` feedback until Razorpay & Firestore complete.
/// - **Failures**: Surfaces localized error feedback via `context.showError`
///   rather than an inline banner so the centered layout stays clean.
/// - **Confirmed state**: Updates the centered box with confirmed payment
///   details and shows **`View my trips`** (with Profile as root) and
///   **`Explore stays`**.
class BookingPaymentScreen extends StatefulWidget {
  /// Creates a [BookingPaymentScreen].
  const BookingPaymentScreen({
    this.paymentArgs,
    this.paymentCubit,
    super.key,
  });

  /// Validated checkout summary and guest contact passed from `CheckoutScreen`.
  final CheckoutPaymentArgs? paymentArgs;

  /// Optional explicit cubit override for widget tests.
  final PaymentCubit? paymentCubit;

  @override
  State<BookingPaymentScreen> createState() => _BookingPaymentScreenState();
}

class _BookingPaymentScreenState extends State<BookingPaymentScreen> {
  late final PaymentCubit _cubit;
  late final bool _ownsCubit;
  PaymentProcessingPhase? _shownOverlayPhase;

  @override
  void initState() {
    super.initState();
    final PaymentCubit? override = widget.paymentCubit;
    if (override != null) {
      _cubit = override;
      _ownsCubit = false;
    } else {
      _cubit = PaymentCubit(
        paymentService: Injection.getIt<PaymentService>(),
        bookingRepository: Injection.getIt<BookingRepository>(),
        sessionCubit: _tryRead<SessionCubit>(context),
        checkinProfileCubit: _tryRead<CheckinProfileCubit>(context),
        tripsCubit: _tryRead<TripsCubit>(context),
      );
      _ownsCubit = true;
    }
  }

  T? _tryRead<T extends StateStreamableSource<Object?>>(BuildContext context) {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _syncOverlay(
    BuildContext context,
    AppLocalizations l10n,
    PaymentState state,
  ) {
    if (!state.isProcessing) {
      if (_shownOverlayPhase != null) {
        _shownOverlayPhase = null;
        LoadingOverlay.hide();
      }
      return;
    }

    if (_shownOverlayPhase == state.processingPhase) return;
    if (_shownOverlayPhase != null) {
      LoadingOverlay.hide();
    }
    _shownOverlayPhase = state.processingPhase;
    final String message = switch (state.processingPhase) {
      PaymentProcessingPhase.creatingOrder => l10n.paymentCreatingOrderOverlay,
      PaymentProcessingPhase.authorizing => l10n.paymentProcessingOverlay,
      PaymentProcessingPhase.verifying => l10n.paymentVerifyingOverlay,
      PaymentProcessingPhase.confirming => l10n.paymentConfirmingOverlay,
    };
    LoadingOverlay.show(context, message: message);
  }

  void _goBackFromScreen(PaymentState state) {
    if (state.isProcessing) return;
    if (state.isSuccess) {
      context.appNavigator.go(AppRouteNames.explore);
      return;
    }
    if (context.appNavigator.canPop) {
      context.appNavigator.pop();
    } else {
      context.appNavigator.go(AppRouteNames.explore);
    }
  }

  void _goToTripsUnderProfile() {
    // Establish Profile tab as root so pressing Back from Trips returns to Profile.
    context.appNavigator.go(AppRouteNames.profile);
    unawaited(context.appNavigator.push<void>(AppRouteNames.trips));
  }

  Future<void> _openPaymentMethodSheet({
    required CheckoutPaymentArgs args,
    required String formattedTotal,
    required double grandTotal,
    required String currencyCode,
  }) async {
    // Razorpay standard Indian accounts settle INR cleanly across UPI/Cards/Netbanking;
    // convert non-INR display totals to INR before enforcing the UPI cap & opening sheet.
    final double gatewayAmount = currencyCode == 'INR'
        ? grandTotal
        : PriceFormatter.convertBetweenCurrencies(
            amount: grandTotal,
            fromCurrency: currencyCode,
            toCurrency: 'INR',
          );

    final RazorpayPaymentMethod? selected =
        await RazorpayPaymentMethodSheet.show(
      context,
      formattedTotal: formattedTotal,
      gatewayAmountInr: gatewayAmount,
    );
    if (!mounted || selected == null) return;

    final Color primary = context.colorScheme.primary;
    final String hexColor =
        '#${primary.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
    final String description = args.stays.length == 1
        ? args.stays.first.item.listing.name
        : AppLocalization.of(context).paymentMultiStayCount(args.stays.length);

    await _cubit.submitPayment(
      args: args,
      method: selected,
      amountMinorUnits: (gatewayAmount * 100).round(),
      currencyCode: 'INR',
      stayDescription: description,
      themeHexColor: hexColor,
    );
  }

  @override
  void dispose() {
    LoadingOverlay.hide();
    if (_ownsCubit) {
      unawaited(_cubit.close());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final CheckoutPaymentArgs? args = widget.paymentArgs;

    if (args == null || args.stays.isEmpty) {
      return _buildUnavailableFallback(context, l10n, textTheme);
    }

    final ({double subtotal, double taxes, double grandTotal}) totals =
        CheckoutPriceBreakdown.computeTotals(context, args.stays);
    final String currencyCode = PriceFormatter.resolveCurrencyCode(context);
    final String formattedTotal =
        PriceFormatter.formatDisplayAmount(context, totals.grandTotal);
    final String formattedTaxes =
        PriceFormatter.formatDisplayAmount(context, totals.taxes);

    return BlocProvider<PaymentCubit>.value(
      value: _cubit,
      child: BlocConsumer<PaymentCubit, PaymentState>(
        listenWhen: (PaymentState previous, PaymentState current) =>
            previous.status != current.status ||
            previous.processingPhase != current.processingPhase ||
            previous.failureMessage != current.failureMessage,
        listener: (BuildContext context, PaymentState state) {
          _syncOverlay(context, l10n, state);
          if (state.status == PaymentStatus.missingProfile) {
            context.showError(l10n.paymentMissingProfileError);
            if (context.appNavigator.canPop) {
              context.appNavigator.pop();
            }
            return;
          }
          if (state.status == PaymentStatus.failed) {
            context.showError(_resolveFailureMessage(l10n, state));
            return;
          }
          if (state.isSuccess) {
            final String bookingId = (state.orderId?.trim().isNotEmpty == true)
                ? state.orderId!.trim()
                : (state.attemptId?.trim() ?? '');
            if (bookingId.isNotEmpty) {
              context.showSuccess(
                l10n.bookingConfirmedToast(bookingId),
                boldText: bookingId,
                dur: const Duration(seconds: 5),
                actionIcon: Icons.copy_rounded,
                actionTooltip: l10n.bookingIdCopiedToast,
                onAction: () {
                  unawaited(Clipboard.setData(ClipboardData(text: bookingId)));
                  context.showSuccessToast(l10n.bookingIdCopiedToast);
                },
              );
            }
          }
        },
        builder: (BuildContext context, PaymentState state) {
          return PopScope(
            canPop: !state.isProcessing && !state.isSuccess,
            onPopInvokedWithResult: (bool didPop, Object? _) {
              if (!didPop && !state.isProcessing && state.isSuccess) {
                context.appNavigator.go(AppRouteNames.explore);
              }
            },
            child: Scaffold(
              appBar: AppBar(
                leading: state.isProcessing
                    ? null
                    : IconButton(
                        tooltip: l10n.detailGoBack,
                        onPressed: () => _goBackFromScreen(state),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                automaticallyImplyLeading: false,
                title: Text(
                  state.isSuccess
                      ? l10n.bookingConfirmedTitle
                      : l10n.checkoutPaymentTitle,
                  style: (context.isCompact
                          ? textTheme.headlineSmall
                          : textTheme.headlineMedium)
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              body: SafeArea(
                child: _buildCenteredPaymentBody(
                  context: context,
                  l10n: l10n,
                  scheme: scheme,
                  textTheme: textTheme,
                  args: args,
                  state: state,
                  formattedTotal: formattedTotal,
                  formattedTaxes: formattedTaxes,
                  grandTotal: totals.grandTotal,
                  currencyCode: currencyCode,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCenteredPaymentBody({
    required BuildContext context,
    required AppLocalizations l10n,
    required ColorScheme scheme,
    required TextTheme textTheme,
    required CheckoutPaymentArgs args,
    required PaymentState state,
    required String formattedTotal,
    required String formattedTaxes,
    required double grandTotal,
    required String currencyCode,
  }) {
    final bool isSuccess = state.isSuccess;
    final bool isPendingSync =
        state.status == PaymentStatus.confirmedPendingSync;
    final double horizontalPadding = context.isCompactLayout
        ? AppConstants.sectionSpacing
        : AppConstants.pagePadding;

    final List<String> stayNames = args.stays
        .map((CheckoutStaySummary s) => s.item.listing.name.trim())
        .where((String name) => name.isNotEmpty)
        .toList(growable: false);

    final String methodLabel = state.selectedMethod?.displayLabel ?? '';
    final String taxAndMethodLine = isSuccess && methodLabel.isNotEmpty
        ? l10n.paymentPaidWithMethod(formattedTaxes, methodLabel)
        : l10n.paymentTaxesIncludedLine(formattedTaxes);

    final String headerTitle = isPendingSync
        ? l10n.bookingPendingSyncTitle
        : (isSuccess ? l10n.bookingConfirmedTitle : l10n.paymentReviewTitle);
    final String headerSubtitle = isPendingSync
        ? l10n.bookingPendingSyncSubtitle
        : (isSuccess
            ? l10n.bookingConfirmedSubtitle
            : l10n.paymentReviewSubtitle);

    return Center(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.all(horizontalPadding),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _PaymentSummaryCardBox(
                isSuccess: isSuccess,
                isPendingSync: isPendingSync,
                title: headerTitle,
                subtitle: headerSubtitle,
                totalLabel: l10n.paymentTotalLabel,
                formattedTotal: formattedTotal,
                taxAndMethodLine: taxAndMethodLine,
                guestNameLabel: l10n.paymentGuestNameLabel,
                guestName: args.guestName.trim(),
                guestPhoneLabel: l10n.paymentGuestPhoneLabel,
                guestPhone: args.guestPhone.trim(),
                staysCountLabel: l10n.paymentStaysCountLabel,
                staysCountValue: l10n.paymentStayCountValue(args.stays.length),
                stayNames: stayNames,
              ),
              const SizedBox(height: 18),
              if (isSuccess) ...<Widget>[
                context.themedElevatedButton(
                  label: l10n.bookingViewTripsAction,
                  minimumSize: const Size.fromHeight(
                    AppConstants.minTapTargetSize,
                  ),
                  onPressed: _goToTripsUnderProfile,
                ),
                const SizedBox(height: 10),
                context.themedOutlinedButton(
                  label: l10n.bookingExploreAction,
                  minimumSize: const Size.fromHeight(
                    AppConstants.minTapTargetSize,
                  ),
                  onPressed: () =>
                      context.appNavigator.go(AppRouteNames.explore),
                ),
              ] else ...<Widget>[
                context.themedElevatedButton(
                  label: l10n.paymentReadyToPayButton,
                  minimumSize: const Size.fromHeight(
                    AppConstants.minTapTargetSize,
                  ),
                  onPressed: state.isProcessing
                      ? null
                      : () => _openPaymentMethodSheet(
                            args: args,
                            formattedTotal: formattedTotal,
                            grandTotal: grandTotal,
                            currencyCode: currencyCode,
                          ),
                ),
                const SizedBox(height: 10),
                context.themedOutlinedButton(
                  label: l10n.bookingExploreAction,
                  minimumSize: const Size.fromHeight(
                    AppConstants.minTapTargetSize,
                  ),
                  onPressed: state.isProcessing
                      ? null
                      : () => context.appNavigator.go(AppRouteNames.explore),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _resolveFailureMessage(AppLocalizations l10n, PaymentState state) {
    if (state.failureWasMissingKey) {
      return l10n.paymentMissingKeyError;
    }
    if (state.failureWasMissingBackendUrl) {
      return l10n.paymentMissingBackendUrlError;
    }
    if (state.failureWasCancelled) {
      return l10n.paymentCancelledMessage;
    }
    final String? custom = state.failureMessage?.trim();
    if (custom != null && custom.isNotEmpty) {
      if (custom.toLowerCase().contains('no_payment_methods')) {
        return l10n.paymentNoMethodsAvailableError;
      }
      return custom;
    }
    return l10n.paymentFailedMessage;
  }

  Widget _buildUnavailableFallback(
    BuildContext context,
    AppLocalizations l10n,
    TextTheme textTheme,
  ) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.detailGoBack,
          onPressed: () {
            if (context.appNavigator.canPop) {
              context.appNavigator.pop();
            } else {
              context.appNavigator.go(AppRouteNames.explore);
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(l10n.checkoutPaymentTitle),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                l10n.checkoutUnavailableTitle,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              context.themedElevatedButton(
                label: l10n.bookingExploreAction,
                onPressed: () => context.appNavigator.go(AppRouteNames.explore),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentSummaryCardBox extends StatelessWidget {
  const _PaymentSummaryCardBox({
    required this.isSuccess,
    required this.isPendingSync,
    required this.title,
    required this.subtitle,
    required this.totalLabel,
    required this.formattedTotal,
    required this.taxAndMethodLine,
    required this.guestNameLabel,
    required this.guestName,
    required this.guestPhoneLabel,
    required this.guestPhone,
    required this.staysCountLabel,
    required this.staysCountValue,
    required this.stayNames,
  });

  final bool isSuccess;
  final bool isPendingSync;
  final String title;
  final String subtitle;
  final String totalLabel;
  final String formattedTotal;
  final String taxAndMethodLine;
  final String guestNameLabel;
  final String guestName;
  final String guestPhoneLabel;
  final String guestPhone;
  final String staysCountLabel;
  final String staysCountValue;
  final List<String> stayNames;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    final IconData statusIcon = isPendingSync
        ? Icons.cloud_sync_outlined
        : (isSuccess
            ? Icons.check_circle_outline_rounded
            : Icons.receipt_long_rounded);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(
                painter: _CardConcentricArcsPainter(
                  color: scheme.outlineVariant.withValues(alpha: 0.25),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isPendingSync
                              ? scheme.secondaryContainer
                              : scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: scheme.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Icon(
                          statusIcon,
                          size: 22,
                          color: isPendingSync
                              ? scheme.onSecondaryContainer
                              : scheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              title,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    totalLabel,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formattedTotal,
                    style: textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    taxAndMethodLine,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: scheme.outlineVariant),
                  const SizedBox(height: 12),
                  if (guestName.isNotEmpty) ...<Widget>[
                    _SummaryKeyValueRow(
                      label: guestNameLabel,
                      value: guestName,
                    ),
                    const SizedBox(height: 6),
                  ],
                  if (guestPhone.isNotEmpty) ...<Widget>[
                    _SummaryKeyValueRow(
                      label: guestPhoneLabel,
                      value: guestPhone,
                    ),
                    const SizedBox(height: 6),
                  ],
                  _SummaryKeyValueRow(
                    label: staysCountLabel,
                    value: staysCountValue,
                  ),
                  if (stayNames.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 8),
                    for (int i = 0; i < stayNames.length; i++) ...<Widget>[
                      if (i > 0) const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.hotel_outlined,
                              size: 16,
                              color: scheme.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              stayNames[i],
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryKeyValueRow extends StatelessWidget {
  const _SummaryKeyValueRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '$label:',
          style: textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _CardConcentricArcsPainter extends CustomPainter {
  const _CardConcentricArcsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final Offset center = Offset(size.width * 0.92, size.height * 0.25);
    for (final double radius in <double>[70, 120, 175]) {
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_CardConcentricArcsPainter oldDelegate) =>
      oldDelegate.color != color;
}
