import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';

/// Material 3 modal bottom sheet presenting categorized Razorpay-supported
/// payment channels (`Recommended UPI`, `Cards`, `Wallets`, `Pay Later`,
/// `Netbanking`) styled with WanderStay's theme.
class RazorpayPaymentMethodSheet extends StatelessWidget {
  /// Creates a [RazorpayPaymentMethodSheet].
  const RazorpayPaymentMethodSheet({
    required this.formattedTotal,
    super.key,
  });

  /// Localized formatted payable amount displayed in the sheet header.
  final String formattedTotal;

  /// Opens the payment method selector and returns the chosen [RazorpayPaymentMethod].
  static Future<RazorpayPaymentMethod?> show(
    BuildContext context, {
    required String formattedTotal,
  }) {
    return showModalBottomSheet<RazorpayPaymentMethod>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (BuildContext sheetContext) {
        return RazorpayPaymentMethodSheet(formattedTotal: formattedTotal);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (BuildContext context, ScrollController scrollController) {
        return Column(
          children: <Widget>[
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: <Widget>[
                  IconButton(
                    tooltip: l10n.detailGoBack,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      l10n.paymentBillTotalHeader(formattedTotal),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            Expanded(
              child: ListView(
                controller: scrollController,
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.all(AppConstants.sectionSpacing),
                children: <Widget>[
                  _CategoryCard(
                    title: l10n.paymentSheetCategoryRecommended,
                    options: <_MethodOption>[
                      _MethodOption(
                        method: RazorpayPaymentMethod.googlePayUpi,
                        title: l10n.paymentMethodGooglePayTitle,
                        icon: Icons.account_balance_wallet_rounded,
                        useChevron: true,
                      ),
                      _MethodOption(
                        method: RazorpayPaymentMethod.paytmUpi,
                        title: l10n.paymentMethodPaytmTitle,
                        icon: Icons.qr_code_2_rounded,
                        useChevron: true,
                      ),
                      _MethodOption(
                        method: RazorpayPaymentMethod.phonePeUpi,
                        title: l10n.paymentMethodPhonePeTitle,
                        icon: Icons.currency_rupee_rounded,
                        useChevron: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _CategoryCard(
                    title: l10n.paymentSheetCategoryCards,
                    options: <_MethodOption>[
                      _MethodOption(
                        method: RazorpayPaymentMethod.card,
                        title: l10n.paymentMethodCardTitle,
                        subtitle: l10n.paymentMethodCardSubtitle,
                        icon: Icons.credit_card_rounded,
                        actionLabel: l10n.paymentSheetActionPay,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _CategoryCard(
                    title: l10n.paymentSheetCategoryWallets,
                    options: <_MethodOption>[
                      _MethodOption(
                        method: RazorpayPaymentMethod.amazonPayWallet,
                        title: l10n.paymentMethodAmazonPayTitle,
                        subtitle: l10n.paymentMethodAmazonPaySubtitle,
                        icon: Icons.wallet_rounded,
                        actionLabel: l10n.paymentSheetActionPay,
                      ),
                      _MethodOption(
                        method: RazorpayPaymentMethod.mobikwikWallet,
                        title: l10n.paymentMethodMobikwikTitle,
                        icon: Icons.account_balance_wallet_outlined,
                        useChevron: true,
                      ),
                      _MethodOption(
                        method: RazorpayPaymentMethod.freechargeWallet,
                        title: l10n.paymentMethodFreechargeTitle,
                        icon: Icons.bolt_rounded,
                        useChevron: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _CategoryCard(
                    title: l10n.paymentSheetCategoryPayLater,
                    options: <_MethodOption>[
                      _MethodOption(
                        method: RazorpayPaymentMethod.lazyPay,
                        title: l10n.paymentMethodLazyPayTitle,
                        subtitle: l10n.paymentMethodLazyPaySubtitle,
                        icon: Icons.schedule_rounded,
                        actionLabel: l10n.paymentSheetActionPay,
                      ),
                      _MethodOption(
                        method: RazorpayPaymentMethod.simpl,
                        title: l10n.paymentMethodSimplTitle,
                        icon: Icons.timelapse_rounded,
                        useChevron: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _CategoryCard(
                    title: l10n.paymentSheetCategoryNetbanking,
                    options: <_MethodOption>[
                      _MethodOption(
                        method: RazorpayPaymentMethod.netbanking,
                        title: l10n.paymentMethodNetbankingTitle,
                        subtitle: l10n.paymentMethodNetbankingSubtitle,
                        icon: Icons.account_balance_rounded,
                        actionLabel: l10n.paymentSheetActionPay,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

final class _MethodOption {
  const _MethodOption({
    required this.method,
    required this.title,
    required this.icon,
    this.subtitle,
    this.actionLabel,
    this.useChevron = false,
  });

  final RazorpayPaymentMethod method;
  final String title;
  final String? subtitle;
  final IconData icon;
  final String? actionLabel;
  final bool useChevron;
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.options,
  });

  final String title;
  final List<_MethodOption> options;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            title,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          for (int i = 0; i < options.length; i++) ...<Widget>[
            if (i > 0)
              Divider(
                height: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.45),
              ),
            _PaymentMethodRow(option: options[i]),
          ],
        ],
      ),
    );
  }
}

class _PaymentMethodRow extends StatelessWidget {
  const _PaymentMethodRow({
    required this.option,
  });

  final _MethodOption option;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context).pop(option.method),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppConstants.minTapTargetSize + 8,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Icon(
                  option.icon,
                  size: 20,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      option.title,
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (option.subtitle != null &&
                        option.subtitle!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        option.subtitle!,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (option.useChevron)
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                )
              else if (option.actionLabel != null)
                Text(
                  option.actionLabel!,
                  style: textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
