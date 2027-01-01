import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/booking/data/services/upi_app_detector_service.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';

/// Material 3 modal bottom sheet presenting categorized Razorpay-supported
/// payment channels (`UPI Pay` with device-detected installed UPI apps, `Cards`,
/// `Wallets`, `Pay Later`, `Netbanking`) styled with WanderStay's theme.
class RazorpayPaymentMethodSheet extends StatefulWidget {
  /// Creates a [RazorpayPaymentMethodSheet].
  const RazorpayPaymentMethodSheet({
    required this.formattedTotal,
    this.gatewayAmountInr = 0,
    this.installedUpiLoader,
    super.key,
  });

  /// Localized formatted payable amount displayed in the sheet header.
  final String formattedTotal;

  /// Converted INR settlement amount used to enforce NPCI's ₹1,00,000 UPI cap.
  final double gatewayAmountInr;

  /// Optional override returning installed UPI apps (defaults to native
  /// `UpiAppDetectorService`).
  final Future<List<InstalledUpiApp>> Function()? installedUpiLoader;

  /// NPCI standard single-transaction UPI cap in INR.
  static const double maxUpiLimitInr = 100000.0;

  /// Opens the payment method selector and returns the chosen [RazorpayPaymentMethod].
  static Future<RazorpayPaymentMethod?> show(
    BuildContext context, {
    required String formattedTotal,
    double gatewayAmountInr = 0,
    Future<List<InstalledUpiApp>> Function()? installedUpiLoader,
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
        return RazorpayPaymentMethodSheet(
          formattedTotal: formattedTotal,
          gatewayAmountInr: gatewayAmountInr,
          installedUpiLoader: installedUpiLoader,
        );
      },
    );
  }

  @override
  State<RazorpayPaymentMethodSheet> createState() =>
      _RazorpayPaymentMethodSheetState();
}

class _RazorpayPaymentMethodSheetState
    extends State<RazorpayPaymentMethodSheet> {
  List<InstalledUpiApp> _installedUpiApps = const <InstalledUpiApp>[];

  @override
  void initState() {
    super.initState();
    unawaited(_loadInstalledUpiApps());
  }

  Future<void> _loadInstalledUpiApps() async {
    final Future<List<InstalledUpiApp>> Function() loader =
        widget.installedUpiLoader ??
            (Injection.getIt.isRegistered<UpiAppDetectorService>()
                ? Injection.getIt<UpiAppDetectorService>().getInstalledUpiApps
                : const UpiAppDetectorService().getInstalledUpiApps);
    final List<InstalledUpiApp> apps = await loader();
    if (!mounted) return;
    setState(() {
      _installedUpiApps = apps;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    final bool upiExceedsLimit =
        widget.gatewayAmountInr > RazorpayPaymentMethodSheet.maxUpiLimitInr;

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
                      l10n.paymentBillTotalHeader(widget.formattedTotal),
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
                  _UpiPayCard(
                    title: l10n.paymentSheetCategoryUpi,
                    rowTitle: l10n.paymentMethodUpiPayTitle,
                    fallbackSubtitle: l10n.paymentMethodUpiPaySubtitle,
                    installedLabel: l10n.paymentUpiInstalledLabel,
                    limitNotice: upiExceedsLimit
                        ? l10n.paymentUpiLimitExceededNote(
                            widget.formattedTotal.trimLeft().startsWith('₹')
                                ? '₹1,00,000+'
                                : '${widget.formattedTotal} (limit ₹1,00,000)',
                          )
                        : null,
                    installedApps: _installedUpiApps,
                    onSelectUpi: upiExceedsLimit
                        ? null
                        : () => Navigator.of(context)
                            .pop(RazorpayPaymentMethod.upi),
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
                        useChevron: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _CategoryCard(
                    title: l10n.paymentSheetCategoryWallets,
                    options: <_MethodOption>[
                      _MethodOption(
                        method: RazorpayPaymentMethod.wallet,
                        title: l10n.paymentMethodWalletsTitle,
                        subtitle: l10n.paymentMethodWalletsSubtitle,
                        icon: Icons.account_balance_wallet_outlined,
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
                  const SizedBox(height: 14),
                  _PayOnDeliveryCard(
                    title: l10n.paymentSheetCategoryPayOnDelivery,
                    rowTitle: l10n.paymentMethodPayOnDeliveryTitle,
                    notice: l10n.paymentMethodPayOnDeliveryUnavailableNote,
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

class _PayOnDeliveryCard extends StatelessWidget {
  const _PayOnDeliveryCard({
    required this.title,
    required this.rowTitle,
    required this.notice,
  });

  final String title;
  final String rowTitle;
  final String notice;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Row(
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
                  Icons.payments_outlined,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  rowTitle,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: scheme.errorContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              notice,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onErrorContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpiPayCard extends StatefulWidget {
  const _UpiPayCard({
    required this.title,
    required this.rowTitle,
    required this.fallbackSubtitle,
    required this.installedLabel,
    required this.installedApps,
    required this.onSelectUpi,
    this.limitNotice,
  });

  final String title;
  final String rowTitle;
  final String fallbackSubtitle;
  final String installedLabel;
  final String? limitNotice;
  final List<InstalledUpiApp> installedApps;
  final VoidCallback? onSelectUpi;

  @override
  State<_UpiPayCard> createState() => _UpiPayCardState();
}

class _UpiPayCardState extends State<_UpiPayCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final bool enabled = widget.onSelectUpi != null;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            widget.title,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: enabled ? null : scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: widget.onSelectUpi,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppConstants.minTapTargetSize + 8,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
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
                        Icons.qr_code_scanner_rounded,
                        size: 20,
                        color:
                            enabled ? scheme.primary : scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            widget.rowTitle,
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: enabled ? null : scheme.onSurfaceVariant,
                            ),
                          ),
                          if (widget.installedApps.isEmpty &&
                              enabled) ...<Widget>[
                            const SizedBox(height: 2),
                            Text(
                              widget.fallbackSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (enabled) ...<Widget>[
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (widget.limitNotice != null) ...<Widget>[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: scheme.secondary.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: scheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.limitNotice!,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (widget.installedApps.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Divider(height: 1, color: scheme.outlineVariant),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        widget.installedLabel,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.expand_more_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_isExpanded) ...<Widget>[
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final InstalledUpiApp app in widget.installedApps)
                    ActionChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _buildUpiAvatar(app, scheme),
                          const SizedBox(width: 8),
                          Text(app.label),
                        ],
                      ),
                      backgroundColor: scheme.surfaceContainerHighest,
                      side: BorderSide(color: scheme.outlineVariant),
                      onPressed: widget.onSelectUpi,
                    ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildUpiAvatar(InstalledUpiApp app, ColorScheme scheme) {
    final String? asset = _logoAssetForUpiApp(app);
    if (asset != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.asset(
          asset,
          width: 24,
          height: 24,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Icon(
            _iconForUpiApp(app),
            size: 18,
            color: scheme.primary,
          ),
        ),
      );
    }
    return Icon(
      _iconForUpiApp(app),
      size: 16,
      color: scheme.primary,
    );
  }

  String? _logoAssetForUpiApp(InstalledUpiApp app) {
    final String id = app.id.toLowerCase();
    final String label = app.label.toLowerCase();
    if (id == 'gpay' || label.contains('google pay')) {
      return AppAssets.upiGpayLogo;
    }
    if (id == 'phonepe' || label.contains('phonepe')) {
      return AppAssets.upiPhonePeLogo;
    }
    if (id == 'paytm' || label.contains('paytm')) {
      return AppAssets.upiPaytmLogo;
    }
    if (id == 'amazonpay' || label.contains('amazon')) {
      return AppAssets.upiAmazonLogo;
    }
    if (id.contains('axis') || label.contains('axis')) {
      return AppAssets.upiAxisLogo;
    }
    if (id.contains('sbi') || label.contains('sbi')) {
      return AppAssets.upiSbiLogo;
    }
    return null;
  }

  IconData _iconForUpiApp(InstalledUpiApp app) {
    return switch (app.id.toLowerCase()) {
      'gpay' => Icons.account_balance_wallet_rounded,
      'phonepe' => Icons.currency_rupee_rounded,
      'paytm' => Icons.qr_code_2_rounded,
      'bhim' => Icons.account_balance_rounded,
      'cred' => Icons.shield_outlined,
      'amazonpay' => Icons.wallet_rounded,
      _ => Icons.account_balance_outlined,
    };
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
