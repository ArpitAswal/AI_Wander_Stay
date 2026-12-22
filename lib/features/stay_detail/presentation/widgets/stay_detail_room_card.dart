import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_status_tag.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_tonal_card.dart';

/// Borderless tonal card displaying a single room option's title, capacity,
/// size, cancellation badge, bed summary, and description.
class StayDetailRoomCard extends StatelessWidget {
  /// Creates a [StayDetailRoomCard].
  const StayDetailRoomCard({
    required this.room,
    this.isLast = false,
    super.key,
  });

  /// Room option details parsed from `getHotelDetails`.
  final StayRoomOption room;

  /// Suppresses trailing bottom margin when this is the final card.
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    return StayDetailTonalCard(
      margin: isLast ? EdgeInsets.zero : const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            room.name,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          _buildRoomBadges(l10n, scheme),
          if (room.bedSummary.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            _buildBedRow(scheme, textTheme),
          ],
          if (room.description.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              room.description,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRoomBadges(AppLocalizations l10n, ColorScheme scheme) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: <Widget>[
        if (room.maxOccupancy > 0)
          StayDetailStatusTag(
            label: l10n.detailMaxGuests(room.maxOccupancy),
            backgroundColor: scheme.surfaceContainer,
            foregroundColor: scheme.onSurface,
            icon: Icons.group_outlined,
            fontWeight: FontWeight.w500,
          ),
        if (room.roomSizeM2 > 0)
          StayDetailStatusTag(
            label: l10n.detailRoomSize(room.roomSizeM2),
            backgroundColor: scheme.surfaceContainer,
            foregroundColor: scheme.onSurface,
            icon: Icons.square_foot_outlined,
            fontWeight: FontWeight.w500,
          ),
        StayDetailStatusTag(
          label: room.cancellationTitle.isNotEmpty
              ? room.cancellationTitle
              : (room.isRefundable
                  ? l10n.detailFreeCancellation
                  : l10n.detailNonRefundable),
          backgroundColor: room.isRefundable
              ? scheme.tertiaryContainer
              : scheme.surfaceContainer,
          foregroundColor: room.isRefundable
              ? scheme.onTertiaryContainer
              : scheme.onSurfaceVariant,
          icon: room.isRefundable
              ? Icons.check_circle_outline_rounded
              : Icons.cancel_outlined,
        ),
      ],
    );
  }

  Widget _buildBedRow(ColorScheme scheme, TextTheme textTheme) {
    return Row(
      children: <Widget>[
        Icon(Icons.bed_outlined, size: 18, color: scheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            room.bedSummary,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
