import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/presentation/utils/saved_toggle_helper.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';
import 'package:wanderstay/features/saved/presentation/widgets/saved_heart_button.dart';

/// Unified borderless tonal action strip hosting Wishlist/Saved, Checkout,
/// and Share controls in a single horizontal row.
///
/// When [favoriteTarget] is provided, the Wishlist tile uses [SavedHeartScope]
/// so toggling the heart rebuilds only that tile instead of the whole screen.
class StayDetailActionBar extends StatelessWidget {
  /// Creates a [StayDetailActionBar].
  const StayDetailActionBar({
    required this.onCheckoutTap,
    required this.onShareTap,
    this.favoriteTarget,
    this.savedStaysCubit,
    this.isSaved = false,
    this.onWishlistTap,
    super.key,
  });

  /// Snapshot used by [SavedHeartScope] for single-source-of-truth bookmarking.
  final StayListing? favoriteTarget;

  /// Optional explicit cubit override for isolated widget tests.
  final SavedStaysCubit? savedStaysCubit;

  /// Fallback saved flag when [favoriteTarget] is omitted in isolated tests.
  final bool isSaved;

  /// Fallback wishlist toggle callback when [favoriteTarget] is omitted.
  final VoidCallback? onWishlistTap;

  /// Callback invoked when the user taps Checkout.
  final VoidCallback onCheckoutTap;

  /// Callback invoked when the user taps Share.
  final VoidCallback onShareTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final StayListing? target = favoriteTarget;

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: <Widget>[
          if (target != null)
            Expanded(
              child: SavedHeartScope(
                stayId: target.id,
                cubit: savedStaysCubit,
                builder: (
                  BuildContext context,
                  bool scopedSaved,
                  SavedStaysCubit? activeCubit,
                ) {
                  return _ActionBarItem(
                    icon: scopedSaved
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    iconColor: scopedSaved
                        ? (Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFFEF4444)
                            : scheme.error)
                        : scheme.primary,
                    label: scopedSaved
                        ? l10n.detailActionSaved
                        : l10n.detailActionWishlist,
                    onTap: activeCubit == null
                        ? () {}
                        : () => toggleSavedWithFeedback(
                              context,
                              activeCubit,
                              target,
                            ),
                  );
                },
              ),
            )
          else if (onWishlistTap != null)
            Expanded(
              child: _ActionBarItem(
                icon: isSaved
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                iconColor: isSaved
                    ? (Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFFEF4444)
                        : scheme.error)
                    : scheme.primary,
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
