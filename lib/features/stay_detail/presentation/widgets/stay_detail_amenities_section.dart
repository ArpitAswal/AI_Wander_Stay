import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_section_header.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_icon_resolver.dart';

/// Expandable `"Amenities & highlights"` section capped initially at
/// [AppConstants.detailAmenitiesPreviewLimit] items with an inline `"Show all"`
/// / `"Show less"` toggle.
class StayDetailAmenitiesSection extends StatefulWidget {
  /// Creates a [StayDetailAmenitiesSection].
  const StayDetailAmenitiesSection({
    required this.amenities,
    super.key,
  });

  /// Deduplicated property highlights and popular amenities.
  final List<String> amenities;

  @override
  State<StayDetailAmenitiesSection> createState() =>
      _StayDetailAmenitiesSectionState();
}

class _StayDetailAmenitiesSectionState
    extends State<StayDetailAmenitiesSection> {
  late final ValueNotifier<bool> _expandedNotifier;

  @override
  void initState() {
    super.initState();
    _expandedNotifier = ValueNotifier<bool>(false);
  }

  @override
  void dispose() {
    _expandedNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final bool canExpand =
        widget.amenities.length > AppConstants.detailAmenitiesPreviewLimit;

    return ValueListenableBuilder<bool>(
      valueListenable: _expandedNotifier,
      builder: (BuildContext context, bool expanded, Widget? _) {
        final List<String> visible = expanded || !canExpand
            ? widget.amenities
            : widget.amenities
                .take(AppConstants.detailAmenitiesPreviewLimit)
                .toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppSectionHeader(
              title: l10n.detailAmenitiesHighlightsTitle,
              actionLabel: canExpand
                  ? (expanded
                      ? l10n.detailShowLessAmenities
                      : l10n.detailShowAllAmenities(widget.amenities.length))
                  : null,
              onActionTap:
                  canExpand ? () => _expandedNotifier.value = !expanded : null,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: AppConstants.itemSpacing,
              runSpacing: AppConstants.itemSpacing,
              children: visible
                  .map((String item) => _buildAmenityChip(context, item))
                  .toList(growable: false),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAmenityChip(BuildContext context, String label) {
    final ColorScheme scheme = context.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppConstants.chipRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            StayDetailIconResolver.amenityIcon(label),
            size: 17,
            color: scheme.tertiary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
