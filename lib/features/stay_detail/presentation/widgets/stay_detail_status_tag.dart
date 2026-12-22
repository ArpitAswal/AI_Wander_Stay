import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// Compact pill status tag used for availability urgency, Genius deal badges,
/// and room metadata chips inside Stay Detail.
class StayDetailStatusTag extends StatelessWidget {
  /// Creates a [StayDetailStatusTag].
  const StayDetailStatusTag({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
    this.fontWeight = FontWeight.w600,
    super.key,
  });

  /// Localized label text.
  final String label;

  /// Pill fill color.
  final Color backgroundColor;

  /// Text and icon foreground color.
  final Color foregroundColor;

  /// Optional leading icon.
  final IconData? icon;

  /// Label font weight.
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 14, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: context.textTheme.labelSmall?.copyWith(
                color: foregroundColor,
                fontWeight: fontWeight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
