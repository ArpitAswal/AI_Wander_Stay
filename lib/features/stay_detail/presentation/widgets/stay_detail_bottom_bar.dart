import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/extensions/app_glass_theme.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/utils/price_formatter.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';

/// Sticky bottom bar anchored beneath `ListingDetailScreen` showing formatted
/// price details on the left and the `"Add stay"` primary button on the right.
class StayDetailBottomBar extends StatelessWidget {
  /// Creates a [StayDetailBottomBar].
  const StayDetailBottomBar({
    required this.details,
    required this.onBookTap,
    this.roomQty = 1,
    this.nights,
    super.key,
  });

  /// Loaded hotel details supplying price, currency, and availability state.
  final StayDetails details;

  /// Selected room quantity (`1 .. availableRooms`).
  final int roomQty;

  /// Trip night count from selected dates; falls back to [details.nights].
  final int? nights;

  /// Callback invoked when the user taps `"Add stay"`.
  final VoidCallback onBookTap;

  int get _effectiveNights {
    final int? n = nights;
    if (n != null && n >= 1) return n;
    return details.nights < 1 ? 1 : details.nights;
  }

  double _scaledExcludedTaxes(int safeRooms) {
    final double? excluded = details.excludedChargesAmount;
    if (excluded == null || excluded <= 0) return 0.0;
    final int baseNights = details.nights < 1 ? 1 : details.nights;
    return (excluded / baseNights) * _effectiveNights * safeRooms;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final AppGlassTheme glass = context.glassTheme;
    final int safeRooms = roomQty < 1 ? 1 : roomQty;

    final String primaryPriceText = _buildPrimaryPriceLabel(
      context,
      l10n,
      safeRooms,
    );
    final String? taxesText = _buildTaxesLabel(context, l10n, safeRooms);

    final double maxWidth = context.isMedium && !context.isShortViewport
        ? 720.0
        : AppConstants.detailMaxContentWidth;
    final double horizontalPadding = context.isCompactLayout
        ? AppConstants.sectionSpacing
        : AppConstants.pagePadding;

    return Material(
      color: glass.glassElevatedSurface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 12,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            primaryPriceText,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (taxesText != null) ...<Widget>[
                            const SizedBox(height: 2),
                            Text(
                              taxesText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppConstants.sectionSpacing),
                    context.themedElevatedButton(
                      label: details.isSoldOut
                          ? l10n.detailSoldOut
                          : l10n.detailBookStay,
                      onPressed: details.isSoldOut ? null : onBookTap,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _buildPrimaryPriceLabel(
    BuildContext context,
    AppLocalizations l10n,
    int safeRooms,
  ) {
    final int effectiveNights = _effectiveNights;
    final double basePerRoom = details.nightlyPrice > 0
        ? details.nightlyPrice * effectiveNights
        : details.totalPrice;
    final double totalWithTaxes =
        (basePerRoom * safeRooms) + _scaledExcludedTaxes(safeRooms);

    final String total = PriceFormatter.formatPrice(
      context,
      amount: totalWithTaxes,
      sourceCurrency: details.currencyCode,
    );
    return l10n.detailTotalForStayWithRooms(total, safeRooms, effectiveNights);
  }

  String? _buildTaxesLabel(
    BuildContext context,
    AppLocalizations l10n,
    int safeRooms,
  ) {
    final double taxes = _scaledExcludedTaxes(safeRooms);
    if (taxes <= 0) return null;
    final String formatted = PriceFormatter.formatPrice(
      context,
      amount: taxes,
      sourceCurrency: details.excludedChargesCurrency ?? details.currencyCode,
    );
    return l10n.cartTaxesIncluded(formatted);
  }
}
