import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/utils/date_range_formatter.dart';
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
///   plus **`Ready to pay`** (opening Razorpay-supported payment categories) and
///   **`Explore stays`** (clearing stack back to Explore).
/// - **Processing state**: Locks Back (`PopScope(canPop: false)`) and displays
///   staged `LoadingOverlay` feedback until Razorpay & Firestore complete.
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
    final RazorpayPaymentMethod? selected =
        await RazorpayPaymentMethodSheet.show(
      context,
      formattedTotal: formattedTotal,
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
      amountMinorUnits: (grandTotal * 100).round(),
      currencyCode: currencyCode,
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
        listener: (BuildContext context, PaymentState state) {
          _syncOverlay(context, l10n, state);
          if (state.status == PaymentStatus.missingProfile) {
            context.showError(l10n.paymentMissingProfileError);
            if (context.appNavigator.canPop) {
              context.appNavigator.pop();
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

    final CheckoutStaySummary leadStay = args.stays.first;
    final String datesText = DateRangeFormatter.format(
      context,
      l10n,
      arrivalDate: leadStay.item.arrivalDate,
      departureDate: leadStay.item.departureDate,
    );
    final String stayText = args.stays.length == 1
        ? leadStay.item.listing.name
        : l10n.paymentMultiStayCount(args.stays.length);
    final int totalAdults = args.stays.fold<int>(
      0,
      (int sum, CheckoutStaySummary s) => sum + s.item.adults,
    );
    final int totalRooms = args.stays.fold<int>(
      0,
      (int sum, CheckoutStaySummary s) => sum + s.item.roomQty,
    );
    final String guestsText =
        '${l10n.detailMaxGuests(totalAdults)} · ${l10n.detailRoomCountBadge(totalRooms)}';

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
              if (state.status == PaymentStatus.failed) ...<Widget>[
                _FailureBanner(
                  message: _resolveFailureMessage(l10n, state),
                  backLabel: l10n.checkoutPaymentBackButton,
                  onBackTap: () => _goBackFromScreen(state),
                ),
                const SizedBox(height: AppConstants.sectionSpacing),
              ],
              _PaymentSummaryCardBox(
                isSuccess: isSuccess,
                isPendingSync: isPendingSync,
                title: headerTitle,
                subtitle: headerSubtitle,
                totalLabel: l10n.paymentTotalLabel,
                formattedTotal: formattedTotal,
                taxAndMethodLine: taxAndMethodLine,
                datesLabel: l10n.paymentColumnDates,
                datesValue: datesText,
                stayLabel: l10n.paymentColumnStay,
                stayValue: stayText,
                guestsLabel: l10n.paymentColumnGuests,
                guestsValue: guestsText,
                guestContact:
                    args.guestName.isNotEmpty && args.guestPhone.isNotEmpty
                        ? l10n.checkoutPaymentGuestSummary(
                            args.guestName,
                            args.guestPhone,
                          )
                        : null,
                referenceLabel: isSuccess &&
                        ((state.paymentId?.trim().isNotEmpty == true) ||
                            (state.attemptId?.trim().isNotEmpty == true))
                    ? l10n.bookingAttemptIdLabel(
                        (state.paymentId?.trim().isNotEmpty == true)
                            ? state.paymentId!
                            : state.attemptId!,
                      )
                    : null,
              ),
              const SizedBox(height: 20),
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

class _FailureBanner extends StatelessWidget {
  const _FailureBanner({
    required this.message,
    required this.backLabel,
    required this.onBackTap,
  });

  final String message;
  final String backLabel;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.error_outline_rounded,
                color: scheme.onErrorContainer,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onErrorContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: context.themedTextButton(
              label: backLabel,
              onPressed: onBackTap,
            ),
          ),
        ],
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
    required this.datesLabel,
    required this.datesValue,
    required this.stayLabel,
    required this.stayValue,
    required this.guestsLabel,
    required this.guestsValue,
    this.guestContact,
    this.referenceLabel,
  });

  final bool isSuccess;
  final bool isPendingSync;
  final String title;
  final String subtitle;
  final String totalLabel;
  final String formattedTotal;
  final String taxAndMethodLine;
  final String datesLabel;
  final String datesValue;
  final String stayLabel;
  final String stayValue;
  final String guestsLabel;
  final String guestsValue;
  final String? guestContact;
  final String? referenceLabel;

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
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: isPendingSync
                              ? scheme.secondaryContainer
                              : scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: scheme.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Icon(
                          statusIcon,
                          size: 24,
                          color: isPendingSync
                              ? scheme.onSecondaryContainer
                              : scheme.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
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
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    totalLabel,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formattedTotal,
                    style: textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    taxAndMethodLine,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (guestContact != null) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      guestContact!,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Divider(height: 1, color: scheme.outlineVariant),
                  const SizedBox(height: 16),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: _SummaryMetaColumn(
                            label: datesLabel,
                            value: datesValue,
                          ),
                        ),
                        VerticalDivider(
                          width: 20,
                          thickness: 1,
                          color: scheme.outlineVariant,
                        ),
                        Expanded(
                          child: _SummaryMetaColumn(
                            label: stayLabel,
                            value: stayValue,
                          ),
                        ),
                        VerticalDivider(
                          width: 20,
                          thickness: 1,
                          color: scheme.outlineVariant,
                        ),
                        Expanded(
                          child: _SummaryMetaColumn(
                            label: guestsLabel,
                            value: guestsValue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (referenceLabel != null) ...<Widget>[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        referenceLabel!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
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

class _SummaryMetaColumn extends StatelessWidget {
  const _SummaryMetaColumn({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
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
