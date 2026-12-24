import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';

/// Adaptive modal sheet/dialog displaying full cancellation details and property
/// policies when the user taps `"Policy"` on a [CartItemCard].
class CartPolicySheet extends StatelessWidget {
  /// Creates a [CartPolicySheet].
  const CartPolicySheet({
    required this.stayName,
    required this.policies,
    this.isDialog = false,
    super.key,
  });

  /// Property name shown in the header.
  final String stayName;

  /// Bullet points extracted from cancellation & hotel important info.
  final List<String> policies;

  /// Renders a close icon button in the header when presented as a tablet dialog.
  final bool isDialog;

  /// Opens [CartPolicySheet] as a bottom sheet on phones/short viewports and
  /// as a centered Material 3 dialog on tablets/desktops.
  static Future<void> show(BuildContext context, CartItem item) {
    final List<String> bullets = <String>[
      if (item.cancellationSummary.trim().isNotEmpty)
        item.cancellationSummary.trim(),
      ...item.policyNotes.where(
        (String note) =>
            note.trim().isNotEmpty &&
            note.trim() != item.cancellationSummary.trim(),
      ),
    ];

    if (!context.isCompactLayout) {
      return showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) => Dialog(
          backgroundColor: dialogContext.colorScheme.surfaceContainerHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.bottomSheetRadius),
            side: BorderSide(
              color: dialogContext.colorScheme.outlineVariant,
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.filterSheetMaxWidth,
              maxHeight: 520.0,
            ),
            child: CartPolicySheet(
              stayName: item.listing.name,
              policies: bullets,
              isDialog: true,
            ),
          ),
        ),
      );
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(
        maxWidth: AppConstants.filterSheetMaxWidth,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.bottomSheetRadius),
        ),
      ),
      builder: (_) => CartPolicySheet(
        stayName: item.listing.name,
        policies: bullets,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppConstants.pagePadding,
        isDialog ? AppConstants.pagePadding : AppConstants.itemSpacing,
        AppConstants.pagePadding,
        AppConstants.pagePadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.cartPoliciesSheetTitle,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (isDialog)
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            stayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppConstants.sectionSpacing),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: policies.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int index) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Icon(
                        Icons.circle,
                        size: 7,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        policies[index],
                        style: textTheme.bodyMedium?.copyWith(height: 1.4),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
