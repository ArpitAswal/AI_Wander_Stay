import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/utils/price_formatter.dart';
import 'package:wanderstay/features/booking/domain/entities/checkout_models.dart';
import 'package:wanderstay/features/booking/presentation/widgets/checkout_price_breakdown.dart';

/// Placeholder UI route navigated to once guest details and checkout summary
/// are validated (`Payment` gateway processing + confirmation arrive next).
class BookingPaymentScreen extends StatelessWidget {
  /// Creates a [BookingPaymentScreen].
  const BookingPaymentScreen({
    this.paymentArgs,
    super.key,
  });

  /// Validated checkout summary and guest contact passed from `CheckoutScreen`.
  final CheckoutPaymentArgs? paymentArgs;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final CheckoutPaymentArgs? args = paymentArgs;

    final String? formattedTotal = args != null && args.stays.isNotEmpty
        ? PriceFormatter.formatDisplayAmount(
            context,
            CheckoutPriceBreakdown.computeTotals(context, args.stays)
                .grandTotal,
          )
        : null;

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
        title: Text(
          l10n.checkoutPaymentTitle,
          style: (context.isCompact
                  ? textTheme.headlineSmall
                  : textTheme.headlineMedium)
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.pagePadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Container(
                padding: const EdgeInsets.all(AppConstants.pagePadding),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.lock_outline_rounded,
                        size: 30,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.checkoutPaymentStubHeadline,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.checkoutPaymentStubSubtitle,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (formattedTotal != null) ...<Widget>[
                      const SizedBox(height: 16),
                      Text(
                        formattedTotal,
                        style: textTheme.headlineSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.cartStaysWithTaxesSummary(args!.stays.length),
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (args != null &&
                        args.guestName.isNotEmpty &&
                        args.guestPhone.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      Text(
                        l10n.checkoutPaymentGuestSummary(
                          args.guestName,
                          args.guestPhone,
                        ),
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    context.themedOutlinedButton(
                      label: l10n.checkoutPaymentBackButton,
                      onPressed: () {
                        if (context.appNavigator.canPop) {
                          context.appNavigator.pop();
                        } else {
                          context.appNavigator.go(AppRouteNames.explore);
                        }
                      },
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
