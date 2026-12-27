import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';

/// Empty-state prompt card shown on `CheckoutScreen` (and `CheckinProfilesScreen`)
/// before the user has saved their first Check-in & Official ID profile.
///
/// Mirrors the clean card hierarchy requested for first-time checkout:
/// badge icon, eyebrow title, bold action headline, muted helper subtitle, and
/// outlined `+ Add Check-in Details` pill button.
class CheckinEmptyGateCard extends StatelessWidget {
  /// Creates a [CheckinEmptyGateCard].
  const CheckinEmptyGateCard({
    required this.onAddTap,
    super.key,
  });

  /// Invoked when the user taps `+ Add Check-in Details`.
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final bool isTablet = !context.isCompactLayout;
    final double padding = AppConstants.cardPadding + (isTablet ? 12 : 8);
    final double badgeSize = isTablet ? 56 : 48;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: badgeSize,
                height: badgeSize,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.badge_outlined,
                  size: isTablet ? 26 : 24,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: AppConstants.sectionSpacing),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      l10n.checkinDetailsTitle,
                      style: textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.checkinEmptyHeadline,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.checkinEmptySubtitle,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.pagePadding + 4),
          context.themedOutlinedButton(
            onPressed: onAddTap,
            icon: Icon(
              Icons.add_rounded,
              size: 20,
              color: scheme.primary,
            ),
            label: l10n.checkinAddButton,
            side: BorderSide(color: scheme.primary.withValues(alpha: 0.45)),
            borderRadius: 28,
            minimumSize: const Size.fromHeight(AppConstants.minTapTargetSize),
          ),
        ],
      ),
    );
  }
}

/// Summary card rendering one saved [CheckinProfile] with masked Govt ID, PIN
/// status badge, residency indicator, and context-appropriate actions:
/// - **Checkout**: read-only with optional `Alternate` toggle when 2 profiles
///   exist (never shows Edit on Checkout).
/// - **Profile (`CheckinProfilesScreen`)**: shows `Edit` and `Delete` actions.
class CheckinProfileCard extends StatelessWidget {
  /// Creates a [CheckinProfileCard].
  const CheckinProfileCard({
    required this.profile,
    this.profileIndex,
    this.showAlternateButton = false,
    this.showBadges = true,
    this.onAlternateTap,
    this.onEditTap,
    this.onDeleteTap,
    this.footerNote,
    super.key,
  });

  /// Persisted non-secret profile metadata + masked Govt ID.
  final CheckinProfile profile;

  /// Optional 1-based slot number (`1` or `2`) shown in Profile management.
  final int? profileIndex;

  /// Whether to render the `Alternate` switch button (Checkout with 2 profiles).
  final bool showAlternateButton;

  /// Whether to show residency and PIN status chips (enabled in Profile,
  /// omitted on Checkout for a cleaner summary).
  final bool showBadges;

  /// Callback switching between the 1st and 2nd profile on Checkout.
  final VoidCallback? onAlternateTap;

  /// Callback opening edit form from `CheckinProfilesScreen` (`null` on Checkout).
  final VoidCallback? onEditTap;

  /// Callback prompting delete confirmation on `CheckinProfilesScreen`.
  final VoidCallback? onDeleteTap;

  /// Optional helper caption displayed at the bottom of the card.
  final String? footerNote;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    final String headerLabel = profileIndex != null
        ? l10n.checkinProfileNumber(profileIndex!)
        : l10n.checkinDetailsTitle;

    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.badge_outlined,
                  size: 18,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  headerLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (showAlternateButton && onAlternateTap != null)
                context.themedOutlinedButton(
                  onPressed: onAlternateTap,
                  icon: Icon(
                    Icons.swap_horiz_rounded,
                    size: 18,
                    color: scheme.primary,
                  ),
                  label: l10n.checkinAlternateButton,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  minimumSize: const Size(0, 36),
                  borderRadius: 20,
                  side: BorderSide(
                    color: scheme.primary.withValues(alpha: 0.45),
                  ),
                )
              else if (onEditTap != null || onDeleteTap != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (onEditTap != null)
                      IconButton(
                        tooltip: l10n.checkinFormEditTitle,
                        onPressed: onEditTap,
                        icon: Icon(
                          Icons.edit_outlined,
                          size: 20,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    if (onDeleteTap != null)
                      IconButton(
                        tooltip: l10n.checkinDeleteDialogTitle,
                        onPressed: onDeleteTap,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: scheme.error,
                        ),
                      ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            profile.fullName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          _DetailLine(
            icon: Icons.email_outlined,
            text: profile.email,
            scheme: scheme,
            textTheme: textTheme,
          ),
          const SizedBox(height: 4),
          _DetailLine(
            icon: Icons.phone_outlined,
            text: profile.phone,
            scheme: scheme,
            textTheme: textTheme,
          ),
          if (profile.govtIdMasked.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            _DetailLine(
              icon: Icons.credit_card_outlined,
              text: profile.govtIdMasked,
              scheme: scheme,
              textTheme: textTheme,
            ),
          ],
          if (showBadges) ...<Widget>[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                _InfoChip(
                  icon: profile.isForeignVisitor
                      ? Icons.public_outlined
                      : Icons.verified_outlined,
                  label: profile.isForeignVisitor
                      ? l10n.checkinForeignVisitorBadge
                      : l10n.checkinResidentIndiaBadge,
                  backgroundColor: profile.isForeignVisitor
                      ? scheme.secondaryContainer
                      : scheme.surfaceContainerHighest,
                  foregroundColor: profile.isForeignVisitor
                      ? scheme.onSecondaryContainer
                      : scheme.onSurfaceVariant,
                ),
                if (profile.hasCheckinPin)
                  _InfoChip(
                    icon: Icons.pin_outlined,
                    label: l10n.checkinPinSetBadge,
                    backgroundColor: scheme.primaryContainer.withValues(
                      alpha: 0.65,
                    ),
                    foregroundColor: scheme.onPrimaryContainer,
                  ),
              ],
            ),
          ],
          if (footerNote != null && footerNote!.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    footerNote!,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.text,
    required this.scheme,
    required this.textTheme,
  });

  final IconData icon;
  final String text;
  final ColorScheme scheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: foregroundColor),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelSmall?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
