import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// A reusable badge widget that displays a rating score mapped from a 10-point scale
/// to a 5-point scale, applying dynamic status colors based on the rating value.
class RatingBadge extends StatelessWidget {
  /// The raw rating score (typically out of 10.0).
  final double rawRating;

  /// Optional padding for the badge container.
  final EdgeInsetsGeometry padding;

  /// Optional text style override for the rating text.
  final TextStyle? textStyle;

  /// Optional size for the star icon.
  final double? iconSize;

  const RatingBadge({
    super.key,
    required this.rawRating,
    this.padding = const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
    this.textStyle,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Convert raw 10-point scale rating to a 5-point scale
    final convertedRating = rawRating / 2.0;

    // Determine color coding based on the converted rating (out of 5.0)
    Color backgroundColor;

    if (convertedRating >= 4.0) {
      backgroundColor = isDark
          ? AppColors.darkSuccess.withValues(alpha: 0.2)
          : AppColors.lightSuccess;
    } else if (convertedRating >= 3.0) {
      backgroundColor = isDark
          ? AppColors.darkWarning.withValues(alpha: 0.2)
          : AppColors.lightWarning;
    } else {
      backgroundColor = isDark
          ? AppColors.darkError.withValues(alpha: 0.2)
          : AppColors.lightError;
    }

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            convertedRating.toStringAsFixed(1),
            style:
                textStyle ??
                theme.textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  height: 1.0,
                ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.star,
            size: iconSize ?? theme.textTheme.titleSmall?.fontSize,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}
