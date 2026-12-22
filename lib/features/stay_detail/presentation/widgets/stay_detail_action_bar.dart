import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';

/// Unified borderless tonal action strip hosting Wishlist/Saved, Checkout,
/// and Share controls in a single horizontal row.
class StayDetailActionBar extends StatelessWidget {
  /// Creates a [StayDetailActionBar].
  const StayDetailActionBar({
    required this.isSaved,
    required this.onCheckoutTap,
    required this.onShareTap,
    this.onWishlistTap,
    super.key,
  });

  /// Whether the stay is currently saved in the wishlist.
  final bool isSaved;

  /// Optional wishlist toggle callback; omitted when `null`.
  final VoidCallback? onWishlistTap;

  /// Callback invoked when the user taps Checkout.
  final VoidCallback onCheckoutTap;

  /// Callback invoked when the user taps Share.
  final VoidCallback onShareTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: <Widget>[
          if (onWishlistTap != null)
            Expanded(
              child: _ActionBarItem(
                icon: isSaved
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                iconColor: isSaved ? scheme.error : scheme.primary,
                label: isSaved
                    ? l10n.detailActionSaved
                    : l10n.detailActionWishlist,
                onTap: onWishlistTap!,
              ),
            ),
          Expanded(
            child: _ActionBarItem(
              icon: Icons.shopping_bag_outlined,
              iconColor: scheme.primary,
              label: l10n.detailActionCheckout,
              onTap: onCheckoutTap,
            ),
          ),
          Expanded(
            child: _ActionBarItem(
              icon: Icons.share_outlined,
              iconColor: scheme.primary,
              label: l10n.detailActionShare,
              onTap: onShareTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBarItem extends StatelessWidget {
  const _ActionBarItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppConstants.minTapTargetSize,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 22, color: iconColor),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
