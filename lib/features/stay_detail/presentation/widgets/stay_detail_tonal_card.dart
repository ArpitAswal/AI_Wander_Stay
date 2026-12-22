import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// Borderless tonal surface card (`surfaceContainerLow`, radius `16`) shared
/// across Stay Detail sections (`Room quantity`, `Room & stay details`,
/// `Policies & important info`, and the action bar).
class StayDetailTonalCard extends StatelessWidget {
  /// Creates a [StayDetailTonalCard].
  const StayDetailTonalCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppConstants.sectionSpacing),
    this.margin = EdgeInsets.zero,
    this.borderRadius = 16.0,
    super.key,
  });

  /// Content rendered inside the tonal card.
  final Widget child;

  /// Inner padding around [child].
  final EdgeInsetsGeometry padding;

  /// Outer margin around the card container.
  final EdgeInsetsGeometry margin;

  /// Rounded corner radius.
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: child,
    );
  }
}
