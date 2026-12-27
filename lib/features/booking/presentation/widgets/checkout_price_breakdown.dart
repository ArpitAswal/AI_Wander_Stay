import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/utils/price_formatter.dart';
import 'package:wanderstay/features/booking/domain/entities/checkout_models.dart';

/// Card summarizing total rooms, nights, room subtotal, and taxes & charges
/// on `CheckoutScreen`.
class CheckoutPriceBreakdown extends StatelessWidget {
  /// Creates a [CheckoutPriceBreakdown].
  const CheckoutPriceBreakdown({
    required this.stays,
    required this.rateStatus,
    super.key,
  });

  /// Active checkout stay summaries.
  final List<CheckoutStaySummary> stays;

  /// Latest rate-check status (displays a notice only if rates changed or
  /// live verification was unavailable offline).
  final CheckoutRateStatus rateStatus;

  /// Computes rounded display subtotal, taxes, and grand total consistently
  /// across `CheckoutPriceBreakdown` and the bottom sticky bar.
  static ({double subtotal, double taxes, double grandTotal}) computeTotals(
    BuildContext context,
    List<CheckoutStaySummary> stays,
  ) {
    double subtotal = 0.0;
    double taxes = 0.0;
    double grandTotal = 0.0;
    for (final CheckoutStaySummary stay in stays) {
      final double displaySub = PriceFormatter.convertAmount(
        context,
        amount: stay.effectiveSubtotal,
        sourceCurrency: stay.currencyCode,
      ).roundToDouble();
      final double displayTax = PriceFormatter.convertAmount(
        context,
        amount: stay.effectiveTaxes,
        sourceCurrency: stay.currencyCode,
      ).roundToDouble();
      final double displayTotal = PriceFormatter.convertAmount(
        context,
        amount: stay.effectiveTotal,
        sourceCurrency: stay.currencyCode,
      ).roundToDouble();
      subtotal += displaySub;
      taxes += displayTax;
      grandTotal += displayTotal;
    }
    return (subtotal: subtotal, taxes: taxes, grandTotal: grandTotal);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    final ({double subtotal, double taxes, double grandTotal}) totals =
        computeTotals(context, stays);
    final int totalRooms = stays.fold<int>(
      0,
      (int sum, CheckoutStaySummary stay) => sum + stay.item.roomQty,
    );
    final int totalNights = stays.fold<int>(
      0,
      (int sum, CheckoutStaySummary stay) => sum + stay.item.nights,
    );
    final String formattedSubtotal =
        PriceFormatter.formatDisplayAmount(context, totals.subtotal);
    final String formattedTaxes =
        PriceFormatter.formatDisplayAmount(context, totals.taxes);
    final String formattedGrandTotal =
        PriceFormatter.formatDisplayAmount(context, totals.grandTotal);

    final Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          l10n.checkoutPriceSummaryTitle,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (rateStatus == CheckoutRateStatus.rateUpdated ||
            rateStatus == CheckoutRateStatus.unavailableOffline) ...<Widget>[
          const SizedBox(height: 8),
          _RateChangeNotice(
            rateStatus: rateStatus,
            formattedGrandTotal: formattedGrandTotal,
          ),
        ],
        const SizedBox(height: 12),
        _PriceLineRow(
          label: l10n.checkoutRoomsLabel,
          value: l10n.detailRoomCountBadge(totalRooms),
        ),
        const SizedBox(height: 8),
        _PriceLineRow(
          label: l10n.checkoutNightsLabel,
          value: l10n.checkoutNightsValue(totalNights),
        ),
        const SizedBox(height: 8),
        _PriceLineRow(
          label: l10n.checkoutSubtotalLabel,
          value: formattedSubtotal,
        ),
        if (totals.taxes > 0) ...<Widget>[
          const SizedBox(height: 8),
          _PriceLineRow(
            label: l10n.checkoutTaxesLabel,
            value: formattedTaxes,
          ),
        ],
      ],
    );

    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: content,
    );
  }
}

class _RateChangeNotice extends StatelessWidget {
  const _RateChangeNotice({
    required this.rateStatus,
    required this.formattedGrandTotal,
  });

  final CheckoutRateStatus rateStatus;
  final String formattedGrandTotal;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    if (rateStatus == CheckoutRateStatus.rateUpdated) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.info_outline_rounded,
              size: 16,
              color: scheme.onPrimaryContainer,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.checkoutPriceUpdatedBanner(formattedGrandTotal),
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Text(
      l10n.checkoutPriceRecheckOfflineNote,
      style: textTheme.bodySmall?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}

class _PriceLineRow extends StatelessWidget {
  const _PriceLineRow({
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
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const <FontFeature>[
              FontFeature.tabularFigures(),
            ],
          ),
        ),
      ],
    );
  }
}
