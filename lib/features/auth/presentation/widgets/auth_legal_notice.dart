import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';

/// Shared consent copy linking `"Terms"` and `"Privacy Policy"` onto
/// `LegalDocumentScreen`, reused on `AuthGateCard` and `SignUpFormCard`.
class AuthLegalNotice extends StatelessWidget {
  /// Creates an [AuthLegalNotice].
  const AuthLegalNotice({
    required this.l10n,
    required this.termsRecognizer,
    required this.privacyRecognizer,
    super.key,
  });

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Tap recognizer opening Terms of Service.
  final TapGestureRecognizer termsRecognizer;

  /// Tap recognizer opening Privacy Policy.
  final TapGestureRecognizer privacyRecognizer;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextStyle linkStyle = TextStyle(
      color: scheme.primary,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
    );

    return Text.rich(
      TextSpan(
        style: context.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        children: <InlineSpan>[
          TextSpan(text: l10n.legalPrefix),
          TextSpan(
            text: l10n.termsOfService,
            style: linkStyle,
            recognizer: termsRecognizer,
          ),
          TextSpan(text: l10n.legalAnd),
          TextSpan(
            text: l10n.privacyPolicy,
            style: linkStyle,
            recognizer: privacyRecognizer,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
