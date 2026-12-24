import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// Reusable numeric quantity stepper row configurable by parent callers.
///
/// Supports an optional subtitle, customizable count badge formatting via
/// [displayValue], and an optional borderless tonal card container ([useTonalCard]).
class AppQuantityStepper extends StatelessWidget {
  /// Creates an [AppQuantityStepper].
  const AppQuantityStepper({
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.displayValue,
    this.minValue = 1,
    this.maxValue = 99,
    this.useTonalCard = true,
    this.cardColor,
    this.cardRadius = 16.0,
    this.padding = const EdgeInsets.all(AppConstants.sectionSpacing),
    this.labelStyle,
    this.valueMinWidth = 68.0,
    this.compactPill = false,
    super.key,
  });

  /// Primary row title (e.g. `"Room quantity"`).
  final String label;

  /// Optional supporting subtitle rendered beneath [label].
  final String? subtitle;

  /// Current numeric quantity.
  final int value;

  /// Formatted center value text; falls back to `'$value'` when omitted.
  final String? displayValue;

  /// Inclusive minimum quantity.
  final int minValue;

  /// Inclusive maximum quantity.
  final int maxValue;

  /// Callback invoked with the incremented or decremented quantity.
  final ValueChanged<int> onChanged;

  /// When `true`, wraps the row in a borderless tonal surface container.
  final bool useTonalCard;

  /// Optional background color override when [useTonalCard] is `true`.
  final Color? cardColor;

  /// Corner radius applied when [useTonalCard] is `true`.
  final double cardRadius;

  /// Inner padding applied when [useTonalCard] is `true`.
  final EdgeInsetsGeometry padding;

  /// Optional style override for [label].
  final TextStyle? labelStyle;

  /// Minimum width allocated for the center value readout.
  final double valueMinWidth;

  /// When `true`, renders the controls inside a compact Stitch-style rounded pill.
  final bool compactPill;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final bool canDecrement = value > minValue;
    final bool canIncrement = value < maxValue;

    final Widget controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _StepperCircleButton(
          icon: Icons.remove_rounded,
          enabled: canDecrement,
          compact: compactPill,
          onTap: canDecrement ? () => onChanged(value - 1) : null,
        ),
        ConstrainedBox(
          constraints: BoxConstraints(minWidth: valueMinWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              displayValue ?? '$value',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        _StepperCircleButton(
          icon: Icons.add_rounded,
          enabled: canIncrement,
          compact: compactPill,
          onTap: canIncrement ? () => onChanged(value + 1) : null,
        ),
      ],
    );

    final Widget row = Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: labelStyle ??
                    textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        if (compactPill)
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: controls,
          )
        else
          controls,
      ],
    );

    if (!useTonalCard) return row;

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: cardColor ?? scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(cardRadius),
      ),
      child: row,
    );
  }
}

class _StepperCircleButton extends StatelessWidget {
  const _StepperCircleButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.compact = false,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final double outerSize = compact ? 32.0 : AppConstants.minTapTargetSize;
    final double circleSize =
        compact ? 30.0 : AppConstants.minTapTargetSize * 0.75;
    final double iconSize = compact ? 17.0 : AppConstants.minTapTargetSize / 2;

    return SizedBox(
      width: outerSize,
      height: outerSize,
      child: Center(
        child: Material(
          color: compact
              ? scheme.surfaceContainerLow
              : scheme.surfaceContainerLowest,
          shape: CircleBorder(
            side: BorderSide(
              color: enabled
                  ? (compact ? scheme.outlineVariant : scheme.outline)
                  : scheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: circleSize,
              height: circleSize,
              child: Icon(
                icon,
                size: iconSize,
                color: enabled
                    ? scheme.onSurface
                    : scheme.onSurface.withValues(alpha: 0.35),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
