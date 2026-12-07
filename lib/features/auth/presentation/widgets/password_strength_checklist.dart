import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/auth/domain/rules/password_policy.dart';

/// Live password strength checklist driven by [passwordController] via
/// [ValueListenableBuilder] so typing never rebuilds the parent form tree.
class PasswordStrengthChecklist extends StatelessWidget {
  /// Creates a [PasswordStrengthChecklist] observing [passwordController].
  const PasswordStrengthChecklist({
    required this.passwordController,
    super.key,
  });

  /// Controller whose text is evaluated against [PasswordPolicy].
  final TextEditingController passwordController;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: passwordController,
      builder: (BuildContext context, TextEditingValue value, Widget? _) {
        final PasswordEvaluation eval = PasswordPolicy.evaluate(value.text);
        final List<(String, bool)> rules = <(String, bool)>[
          (l10n.passwordRuleMinLength, eval.hasMinLength),
          (l10n.passwordRuleLowercase, eval.hasLowercase),
          (l10n.passwordRuleUppercase, eval.hasUppercase),
          (l10n.passwordRuleDigit, eval.hasDigit),
          (l10n.passwordRuleSpecial, eval.hasSpecialChar),
        ];

        return Wrap(
          spacing: AppConstants.itemSpacing,
          runSpacing: AppConstants.itemSpacing / 2,
          children: rules
              .map(
                ((String label, bool met) item) => _RuleChip(
                  label: item.$1,
                  met: item.$2,
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({
    required this.label,
    required this.met,
  });

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final Color color = met ? scheme.tertiary : scheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          met ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: context.textTheme.labelMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}
