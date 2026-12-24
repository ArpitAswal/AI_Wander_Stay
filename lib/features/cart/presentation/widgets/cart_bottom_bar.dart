import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/extensions/app_glass_theme.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/utils/price_formatter.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';

/// Sticky bottom bar anchored beneath `CartScreen` displaying the grand total
/// across all cart stays on the left and the `"Checkout"` action on the right,
/// mirroring `StayDetailBottomBar`.
class CartBottomBar extends StatelessWidget {
  /// Creates a [CartBottomBar].
  const CartBottomBar({
    required this.items,
    required this.onCheckoutTap,
    super.key,
  });

  /// Current cart items summed in the active display currency.
  final List<CartItem> items;

  /// Invoked when the user taps `"Checkout"`.
  final VoidCallback onCheckoutTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final AppGlassTheme glass = context.glassTheme;

    double grandTotal = 0.0;
    for (final CartItem item in items) {
      // Sum each item's rounded display price so "$350 + $1,049" always equals "$1,399".
      grandTotal += PriceFormatter.convertAmount(
        context,
        amount: item.totalWithTaxesForSelectedRooms,
        sourceCurrency: item.currencyCode,
      ).roundToDouble();
    }

    final String formattedGrandTotal =
        PriceFormatter.formatDisplayAmount(context, grandTotal);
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
            // Match `CartScreen`'s max-width envelope so `Total Prices` and
            // `Checkout` stay flush with the 2/3-column grid edges on tablets.
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.detailMaxContentWidth,
              ),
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
                            l10n.cartTotalPrices(formattedGrandTotal),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.cartStaysWithTaxesSummary(items.length),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppConstants.sectionSpacing),
                    context.themedElevatedButton(
                      label: l10n.cartProceedToCheckout,
                      onPressed: onCheckoutTap,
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
}
