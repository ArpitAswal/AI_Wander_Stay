import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';

/// Outlined pill button displaying a bundled provider asset icon and label.
class SocialAuthButton extends StatelessWidget {
  /// Creates a [SocialAuthButton].
  const SocialAuthButton({
    required this.assetPath,
    required this.label,
    required this.onPressed,
    this.iconColor,
    super.key,
  });

  static const double _iconSize = 20.0;

  /// Image asset path rendered at the leading edge.
  final String assetPath;

  /// Localized button label.
  final String label;

  /// Tap callback (`null` renders disabled button state).
  final VoidCallback? onPressed;

  /// Optional color tint applied to monochrome provider icons.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return context.themedOutlinedButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Image.asset(
            assetPath,
            width: _iconSize,
            height: _iconSize,
            color: iconColor,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: AppConstants.itemSpacing * 1.25),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
