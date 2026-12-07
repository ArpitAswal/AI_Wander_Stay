import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';

/// Reusable Material 3 form field for authentication inputs with autofill
/// support, optional password visibility toggle, and external server error text.
class AuthTextField extends StatefulWidget {
  /// Creates an [AuthTextField].
  const AuthTextField({
    required this.controller,
    required this.labelText,
    required this.prefixIcon,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.isPassword = false,
    this.enabled = true,
    this.errorText,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    super.key,
  });

  /// Text controller managed by the parent screen.
  final TextEditingController controller;

  /// Floating label text.
  final String labelText;

  /// Leading icon identifying the input type.
  final IconData prefixIcon;

  /// Optional focus node used to jump to the first invalid field.
  final FocusNode? focusNode;

  /// Keyboard type (email, name, etc.).
  final TextInputType? keyboardType;

  /// Soft keyboard action button.
  final TextInputAction? textInputAction;

  /// OS autofill hints (`AutofillHints.name`, `email`, `newPassword`, etc.).
  final Iterable<String>? autofillHints;

  /// Capitalization behavior for the input.
  final TextCapitalization textCapitalization;

  /// Enables password masking and a show/hide visibility toggle button.
  final bool isPassword;

  /// Whether user input is currently enabled.
  final bool enabled;

  /// Server-returned error text displayed beneath the field.
  final String? errorText;

  /// Local synchronous validator invoked by `FormState.validate()`.
  final String? Function(String?)? validator;

  /// Invoked when the text value changes.
  final ValueChanged<String>? onChanged;

  /// Invoked when the user submits via the keyboard action.
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      textCapitalization: widget.textCapitalization,
      obscureText: widget.isPassword && _obscurePassword,
      autocorrect: !widget.isPassword,
      enableSuggestions: !widget.isPassword,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      decoration: InputDecoration(
        labelText: widget.labelText,
        errorText: widget.errorText,
        prefixIcon: Icon(widget.prefixIcon),
        suffixIcon: widget.isPassword
            ? IconButton(
                onPressed: widget.enabled
                    ? () => setState(() => _obscurePassword = !_obscurePassword)
                    : null,
                constraints: const BoxConstraints(
                  minWidth: AppConstants.minTapTargetSize,
                  minHeight: AppConstants.minTapTargetSize,
                ),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              )
            : null,
      ),
    );
  }
}
