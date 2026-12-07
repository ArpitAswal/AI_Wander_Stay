import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// App-wide Material 3 text input widget backed by [TextFormField].
///
/// Works both inside a [Form] (with validation/autovalidation) and as a
/// standalone field (such as search bars). Inherits `AppTheme.inputDecorationTheme`
/// by default and merges any per-call [decoration] or decoration property
/// overrides cleanly on top.
class AppTextField extends StatefulWidget {
  /// Creates an [AppTextField].
  const AppTextField({
    required this.controller,
    required this.labelText,
    required this.validator,
    this.initialValue,
    this.focusNode,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.done,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.textAlign = TextAlign.start,
    this.readOnly = false,
    this.enabled = true,
    this.autofocus = false,
    this.obscureText = false,
    this.isPassword = false,
    this.autocorrect,
    this.enableSuggestions,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.inputFormatters,
    this.autovalidateMode,
    this.scrollPadding = const EdgeInsets.only(
      bottom: AppConstants.minTapTargetSize * 2.5,
    ),
    this.style,
    this.labelStyle,
    this.hintStyle,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.filled,
    this.fillColor,
    this.contentPadding,
    this.borderRadius,
    this.decoration,
    this.onChanged,
    this.onTap,
    this.onTapOutside,
    this.onFieldSubmitted,
    this.onEditingComplete,
    this.onSaved,
    super.key,
  });

  /// Optional controller managed by the parent widget.
  final TextEditingController controller;

  /// Initial text value when [controller] is omitted.
  final String? initialValue;

  /// Optional focus node for programmatic focus control.
  final FocusNode? focusNode;

  /// Soft keyboard layout (email, numeric, phone, etc.).
  final TextInputType keyboardType;

  /// Soft keyboard action button (`next`, `done`, `search`, etc.).
  final TextInputAction textInputAction;

  /// Platform autofill hints (`AutofillHints.email`, etc.).
  final Iterable<String>? autofillHints;

  /// Automatic capitalization strategy.
  final TextCapitalization textCapitalization;

  /// Horizontal text alignment inside the input.
  final TextAlign textAlign;

  /// Prevents text editing while keeping the field interactive/selectable.
  final bool readOnly;

  /// Whether the field accepts user interaction.
  final bool enabled;

  /// Requests focus automatically when first inserted into the tree.
  final bool autofocus;

  /// Obscures entered characters manually (overridden when [isPassword] is true).
  final bool obscureText;

  /// Enables obscured password entry with an automatic visibility toggle button.
  final bool isPassword;

  /// Overrides automatic correction behavior (defaults to `!isPassword`).
  final bool? autocorrect;

  /// Overrides keyboard suggestion behavior (defaults to `!isPassword`).
  final bool? enableSuggestions;

  /// Maximum visible lines (`1` automatically when password/obscured).
  final int? maxLines;

  /// Minimum visible lines when expanding vertically.
  final int? minLines;

  /// Maximum allowed characters.
  final int? maxLength;

  /// Optional input formatters applied as text changes.
  final List<TextInputFormatter>? inputFormatters;

  /// Validation timing inside an enclosing [Form].
  final AutovalidateMode? autovalidateMode;

  /// Viewport margin maintained around the focused field above soft keyboards.
  final EdgeInsets scrollPadding;

  /// Custom input text style (defaults to `context.textTheme.bodyLarge`).
  final TextStyle? style;

  /// Optional override for `InputDecoration.labelStyle` (defaults to `AppTheme`).
  final TextStyle? labelStyle;

  /// Optional override for `InputDecoration.hintStyle` (defaults to `AppTheme`).
  final TextStyle? hintStyle;

  /// Floating label text.
  final String labelText;

  /// Placeholder hint text shown when empty.
  final String? hintText;

  /// Supporting helper text shown below the input.
  final String? helperText;

  /// Explicit validation/server error text shown below the input.
  final String? errorText;

  /// Optional leading icon/widget inside the field.
  final Widget? prefixIcon;

  /// Optional trailing icon/widget (replaces the password toggle if provided).
  final Widget? suffixIcon;

  /// Optional override for `InputDecoration.filled`.
  final bool? filled;

  /// Optional override for `InputDecoration.fillColor`.
  final Color? fillColor;

  /// Optional override for `InputDecoration.contentPadding`.
  final EdgeInsetsGeometry? contentPadding;

  /// Optional corner radius override applied to the resting outline border.
  final double? borderRadius;

  /// Full custom [InputDecoration] merged with `ThemeData.inputDecorationTheme`.
  final InputDecoration? decoration;

  /// Form field validator callback.
  final String? Function(String?) validator;

  /// Called whenever the field text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the field is tapped.
  final VoidCallback? onTap;

  /// Called when the user taps outside the input region.
  final TapRegionCallback? onTapOutside;

  /// Called when the user submits via the keyboard action button.
  final ValueChanged<String>? onFieldSubmitted;

  /// Called when editing finishes.
  final VoidCallback? onEditingComplete;

  /// Called when an enclosing [FormState] saves this field.
  final FormFieldSetter<String>? onSaved;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscurePassword = true;

  bool get _isObscured =>
      widget.isPassword ? _obscurePassword : widget.obscureText;

  InputDecoration _buildDecoration(BuildContext context) {
    final InputDecorationThemeData themeDefaults =
        context.theme.inputDecorationTheme;
    final InputDecoration base = (widget.decoration ?? const InputDecoration())
        .applyDefaults(themeDefaults);

    final Widget? resolvedSuffix = widget.suffixIcon ??
        base.suffixIcon ??
        (widget.isPassword
            ? IconButton(
                onPressed: widget.enabled
                    ? () => setState(() => _obscurePassword = !_obscurePassword)
                    : null,
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              )
            : null);

    OutlineInputBorder? radiusOverrideBorder;
    if (widget.borderRadius != null &&
        themeDefaults.border is OutlineInputBorder) {
      final OutlineInputBorder baseBorder =
          themeDefaults.border! as OutlineInputBorder;
      radiusOverrideBorder = baseBorder.copyWith(
        borderRadius: BorderRadius.circular(widget.borderRadius!),
      );
    }

    return base.copyWith(
      labelText: widget.labelText,
      hintText: widget.hintText ?? base.hintText,
      labelStyle: widget.labelStyle ?? base.labelStyle,
      hintStyle: widget.hintStyle ?? base.hintStyle,
      helperText: widget.helperText ?? base.helperText,
      errorText: widget.errorText ?? base.errorText,
      prefixIcon: widget.prefixIcon ?? base.prefixIcon,
      suffixIcon: resolvedSuffix,
      filled: widget.filled ?? base.filled,
      fillColor: widget.fillColor ?? base.fillColor,
      contentPadding: widget.contentPadding ?? base.contentPadding,
      border: widget.decoration?.border ?? radiusOverrideBorder,
      enabledBorder: widget.decoration?.enabledBorder ??
          (widget.borderRadius != null &&
                  themeDefaults.enabledBorder is OutlineInputBorder
              ? (themeDefaults.enabledBorder! as OutlineInputBorder).copyWith(
                  borderRadius: BorderRadius.circular(widget.borderRadius!),
                )
              : null),
      focusedBorder: widget.decoration?.focusedBorder ??
          (widget.borderRadius != null &&
                  themeDefaults.focusedBorder is OutlineInputBorder
              ? (themeDefaults.focusedBorder! as OutlineInputBorder).copyWith(
                  borderRadius: BorderRadius.circular(widget.borderRadius!),
                )
              : null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool effectiveAutocorrect = widget.autocorrect ?? !widget.isPassword;
    final bool effectiveSuggestions =
        widget.enableSuggestions ?? !widget.isPassword;

    return TextFormField(
      controller: widget.controller,
      initialValue: widget.initialValue,
      focusNode: widget.focusNode,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      textCapitalization: widget.textCapitalization,
      textAlign: widget.textAlign,
      readOnly: widget.readOnly,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      obscureText: _isObscured,
      autocorrect: effectiveAutocorrect,
      enableSuggestions: effectiveSuggestions,
      maxLines: _isObscured ? 1 : widget.maxLines,
      minLines: _isObscured ? null : widget.minLines,
      maxLength: widget.maxLength,
      inputFormatters: widget.inputFormatters,
      autovalidateMode: widget.autovalidateMode,
      scrollPadding: widget.scrollPadding,
      style: widget.style ??
          context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.primary, fontWeight: FontWeight.w600),
      decoration: _buildDecoration(context),
      validator: widget.validator,
      onChanged: widget.onChanged,
      onTap: widget.onTap,
      onTapOutside: widget.onTapOutside,
      onFieldSubmitted: widget.onFieldSubmitted,
      onEditingComplete: widget.onEditingComplete,
      onSaved: widget.onSaved,
    );
  }
}
