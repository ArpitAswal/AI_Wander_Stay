import 'package:flutter_test/flutter_test.dart';
import 'package:wanderstay/core/localization/generated/app_localizations_en.dart';
import 'package:wanderstay/core/utils/app_validators.dart';

void main() {
  final AppLocalizationsEn l10n = AppLocalizationsEn();

  group('AppValidators', () {
    test('requiredField validates blank and whitespace-only strings', () {
      expect(AppValidators.requiredField(null, message: 'Req'), 'Req');
      expect(AppValidators.requiredField('   ', message: 'Req'), 'Req');
      expect(AppValidators.requiredField('Alex', message: 'Req'), isNull);
    });

    test('fullName returns localized error when empty', () {
      expect(AppValidators.fullName('', l10n), l10n.nameRequiredError);
      expect(AppValidators.fullName('Alex Morgan', l10n), isNull);
    });

    test('email validates missing and malformed addresses', () {
      expect(AppValidators.email('', l10n), l10n.emailRequiredError);
      expect(AppValidators.email('bad-email', l10n), l10n.emailInvalidError);
      expect(AppValidators.email('alex@example.com', l10n), isNull);
    });

    test(
        'password enforces PasswordPolicy by default and supports required-only mode',
        () {
      expect(AppValidators.password('weak', l10n), l10n.passwordInvalidError);
      expect(AppValidators.password('Passw0rd!', l10n), isNull);

      expect(
        AppValidators.password('', l10n, requirePolicy: false),
        l10n.passwordRequiredError,
      );
      expect(
        AppValidators.password('   ', l10n, requirePolicy: false),
        isNull,
      );
      expect(
        AppValidators.password('anypass', l10n, requirePolicy: false),
        isNull,
      );
    });
  });
}
