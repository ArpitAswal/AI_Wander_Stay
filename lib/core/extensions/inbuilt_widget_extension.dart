import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../shared/models/image_view_model.dart';
import '../../shared/widgets/image_view.dart';

import '../constants/app_dimens.dart';
import 'media_query_extension.dart';

/// Extension methods on [BuildContext] for creating themed, reusable widgets.
///
/// These eliminate boilerplate by providing consistent styling from the theme,
/// replacing inline widget builders scattered across screens.
extension WidgetExtensions on BuildContext {
  // ============================================================================
  // TEXT FIELDS
  // ============================================================================

  /// Creates a themed [TextFormField] with consistent border styling.
  ///
  /// Uses [Theme.of(context)] for all colors and text styles.
  /// Supports validation, prefix icons, and keyboard types.
  Widget themedTextField({
    required TextEditingController controller,
    String? label,
    Widget? prefixIcon,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    void Function(String)? onSubmitted,
    int? maxLength,
    int? maxLines = 1,
    bool obscureText = false,
    Widget? suffixIcon,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
    bool enabled = true,
    bool read = false,
    String? errorText,
    InputBorder? border,
    EdgeInsets? contentPad,
    ScrollController? scrollController,
    ScrollPhysics? scrollPhysics,
    FocusNode? focus,
    TextInputAction inputAction = TextInputAction.done,
    Color? fillColor,
    TextStyle? inputTextStyle,
  }) {
    final theme = Theme.of(this);
    return TextFormField(
      controller: controller,
      focusNode: focus,
      scrollController: scrollController,
      scrollPhysics: scrollPhysics,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      maxLength: maxLength,
      maxLines: maxLines,
      obscureText: obscureText,
      enabled: enabled,
      readOnly: read,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      textInputAction: inputAction,
      onFieldSubmitted: onSubmitted,
      style: inputTextStyle ?? theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        counterText: maxLength != null ? null : '',
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        fillColor: fillColor,
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        errorBorder: border,
        focusedErrorBorder: border,
        contentPadding: contentPad,
      ),
    );
  }

  // ============================================================================
  // BUTTONS
  // ============================================================================

  /// Creates a full-width themed [ElevatedButton] with optional loading state.
  ///
  /// Primary action button — uses theme primary color.
  Widget themedElevatedButton({
    required String label,
    required VoidCallback? onPressed,
    bool isLoading = false,
    IconData? icon,
    double? height,
    double? width,
    EdgeInsets? padding,
    FaIconData? faIcon,
    Alignment? align,
    Color? background,
    Color? foreground,
    String? imgIcon,
    Color? imgColor,
    OutlinedBorder? shapeBorder,
    TextStyle? textStyle,
  }) {
    final theme = Theme.of(this);

    return SizedBox(
      width: width ?? double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style:
            (padding != null ||
                align != null ||
                background != null ||
                foreground != null ||
                shapeBorder != null)
            ? theme.elevatedButtonTheme.style?.copyWith(
                alignment: align,
                padding: WidgetStatePropertyAll(padding),
                backgroundColor: WidgetStatePropertyAll(background),
                foregroundColor: WidgetStatePropertyAll(foreground),
                shape: WidgetStatePropertyAll(shapeBorder),
              )
            : theme.elevatedButtonTheme.style,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon),
              const SizedBox(width: 8),
            ] else if (faIcon != null) ...[
              FaIcon(faIcon),
              const SizedBox(width: 8),
            ] else if (imgIcon != null) ...[
              ImageView(
                image: ImageViewData.asset(imgIcon),
                height: isTablet ? 32 : 28,
                width: isTablet ? 32 : 28,
                color: imgColor,
              ),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              overflow: TextOverflow.ellipsis,
              style:
                  textStyle ??
                  theme.textTheme.labelLarge?.copyWith(color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }

  /// Creates a full-width themed [OutlinedButton].
  ///
  /// Secondary action button — uses theme primary color outline.
  Widget themedOutlinedButton({
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    double? height,
    double? width,
    Color? foreground,
    Color? background,
    OutlinedBorder? shapeBorder,
    EdgeInsets? padding,
    Alignment? align,
  }) {
    final theme = Theme.of(this);

    return SizedBox(
      width: width ?? double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style:
            (padding != null ||
                align != null ||
                background != null ||
                foreground != null ||
                shapeBorder != null)
            ? theme.outlinedButtonTheme.style?.copyWith(
                alignment: align,
                padding: WidgetStatePropertyAll(padding),
                backgroundColor: WidgetStatePropertyAll(background),
                foregroundColor: WidgetStatePropertyAll(foreground),
                shape: WidgetStatePropertyAll(shapeBorder),
              )
            : theme.outlinedButtonTheme.style,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon), const SizedBox(width: 8)],
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Creates a full-width danger/destructive button (e.g., Sign Out, Delete).
  ///
  /// Uses error color palette.
  Widget themedDangerButton({
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    Color? iconColor,
    double? iconSize,
    double? height,
    double? width,
    TextStyle? btnTextStyle,
    BorderRadius? borderRadius,
  }) {
    height = isTablet ? 62 : 44;
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: width ?? double.infinity,
        height: height,
        decoration: BoxDecoration(
          borderRadius: borderRadius ?? BorderRadius.circular(14),
          color: colorScheme.error,
        ),
        padding: EdgeInsets.zero,
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: iconSize ?? (isTablet ? 32 : 21),
                color: iconColor ?? Colors.white,
              ),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style:
                  btnTextStyle ??
                  theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  /// Creates a themed button for tab switching or segmented control.
  ///
  /// [isSelected] - Toggles between Elevated (selected) and Outlined (unselected) styles.
  Widget themedTabButton({
    required String label,
    required bool isSelected,
    required VoidCallback onPressed,
  }) {
    final theme = Theme.of(this);
    final borderRadius = BorderRadius.circular(isTablet ? 36 : 24);

    if (isSelected) {
      return ElevatedButton(
        onPressed: onPressed,
        style: theme.elevatedButtonTheme.style?.copyWith(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: 4),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: borderRadius),
          ),
        ),
        child: Text(label),
      );
    } else {
      return OutlinedButton(
        onPressed: onPressed,
        style: theme.outlinedButtonTheme.style?.copyWith(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: 4),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: borderRadius),
          ),
        ),
        child: Text(label),
      );
    }
  }

  Widget sizedBoxSpace({double width = 0.0, double height = 0.0}) {
    return SizedBox(height: height, width: width);
  }

  /// Shows a localized rationale dialog explaining why location permission is needed.
  void showRationaleDialog({
    required String title,
    required String content,
    required String confirmLabel,
    required String cancelLabel,
    required VoidCallback onConfirm,
    required VoidCallback onCancel,
    BorderRadius? borderRadius,
    Color? backgroundColor,
  }) {
    showDialog(
      context: this,
      barrierDismissible: false,
      builder: (dialogContext) {
        final theme = Theme.of(this);
        return Dialog(
          backgroundColor: backgroundColor ?? theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius ?? BorderRadius.circular(16.0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 24.0,
                  horizontal: 16.0,
                ),
                child: Column(
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.labelLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppDimens.spacingSmall),
                    Text(
                      content,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1.0,
                thickness: 1.0,
                color: theme.colorScheme.outline,
              ),
              IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.of(dialogContext).pop();
                          onCancel();
                        },
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(16.0),
                        ),
                        child: Container(
                          height: 52.0,
                          alignment: Alignment.center,
                          child: Text(
                            cancelLabel,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      ),
                    ),
                    VerticalDivider(
                      width: 1.0,
                      thickness: 1.0,
                      color: theme.colorScheme.outline,
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.of(dialogContext).pop();
                          onConfirm();
                        },
                        borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(16.0),
                        ),
                        child: Container(
                          height: 52.0,
                          alignment: Alignment.center,
                          child: Text(
                            confirmLabel,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: dialogContext.isDark
                                  ? theme.colorScheme.primaryContainer
                                  : theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void showCustomBottomSheet({
    required BuildContext context,
    required VoidCallback allowAction,
    required String allowLabel,
    required String title,
    String? subtitle,
    String? cancelLabel,
    VoidCallback? cancelAction,
    TextStyle? btnTextStyle,
    Color? backgroundColor,
    ShapeBorder? bottomSheetShape,
    String? iconAsset,
    bool isDismissible = true,
    bool isEnableDrag = true,
  }) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isDismissible: isDismissible,
      enableDrag: isEnableDrag,
      backgroundColor: backgroundColor ?? context.colorScheme.surface,
      elevation: 0,
      shape:
          bottomSheetShape ??
          RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(context.screenWidth * 0.08),
              topRight: Radius.circular(context.screenWidth * 0.08),
            ),
          ),
      constraints: BoxConstraints(
        maxHeight: context.screenHeight * 0.5,
        maxWidth: context.screenWidth,
      ),
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppDimens.paddingLarge,
                AppDimens.paddingMedium,
                AppDimens.paddingLarge,
                MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (iconAsset != null) ...[
                        ImageView(
                          image: ImageViewData.asset(iconAsset),
                          width: context.screenWidth * 0.08,
                          height: context.screenWidth * 0.08,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        ),
                        const SizedBox(width: AppDimens.paddingMedium),
                      ],
                      Expanded(
                        child: Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.start,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  if (subtitle != null) ...[
                    const SizedBox(height: AppDimens.paddingSmall),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ],
                  const SizedBox(height: AppDimens.paddingMedium),
                  context.themedDangerButton(
                    label: allowLabel,
                    onPressed: allowAction,
                    borderRadius: BorderRadius.circular(
                      context.screenWidth * 0.2,
                    ),
                  ),
                  if (cancelLabel != null && cancelAction != null) ...[
                    Center(
                      child: TextButton(
                        onPressed: cancelAction,
                        child: Text(
                          cancelLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
