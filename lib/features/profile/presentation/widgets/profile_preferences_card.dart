import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';

/// Device-level preferences card displaying theme selection (`SegmentedButton`)
/// and language selector (bottom-sheet trigger) on `ProfileScreen`.
class ProfilePreferencesCard extends StatelessWidget {
  /// Creates a [ProfilePreferencesCard].
  const ProfilePreferencesCard({
    required this.l10n,
    required this.themeMode,
    required this.locale,
    required this.onThemeModeChanged,
    required this.onLanguageTap,
    this.showBiometricToggle = false,
    this.biometricEnabled = false,
    this.isBiometricBusy = false,
    this.onBiometricChanged,
    super.key,
  });

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Active device theme mode preference.
  final ThemeMode themeMode;

  /// Active locale override (`null` means follow device locale).
  final Locale? locale;

  /// Invoked immediately when the user switches the segmented theme control.
  final ValueChanged<ThemeMode> onThemeModeChanged;

  /// Invoked when tapping the language row to open the selection bottom sheet.
  final VoidCallback onLanguageTap;

  /// Whether to show the Biometric Sign-In toggle inside Preferences.
  final bool showBiometricToggle;

  /// Current opt-in value for Biometric Sign-In.
  final bool biometricEnabled;

  /// Disables switch interaction while verifying credentials or biometrics.
  final bool isBiometricBusy;

  /// Invoked when the user toggles Biometric Sign-In.
  final ValueChanged<bool>? onBiometricChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final Locale effectiveLocale = locale ?? Localizations.localeOf(context);
    final String activeLanguageLabel =
        AppLocalization.localeDisplayName(effectiveLocale);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppConstants.itemSpacing / 2,
            bottom: AppConstants.itemSpacing,
          ),
          child: Text(
            l10n.profileSectionPreferences.toUpperCase(),
            style: context.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(AppConstants.sectionSpacing),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.palette_outlined,
                          size: 20,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppConstants.itemSpacing * 1.5),
                        Text(
                          l10n.profileThemeLabel,
                          style: context.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.itemSpacing * 1.5),
                    SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: <ButtonSegment<ThemeMode>>[
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          icon: const Icon(
                            Icons.brightness_auto_outlined,
                            size: 18,
                          ),
                          label: Text(
                            l10n.themeOptionAuto,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          icon: const Icon(
                            Icons.light_mode_outlined,
                            size: 18,
                          ),
                          label: Text(
                            l10n.themeOptionLight,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          icon: const Icon(
                            Icons.dark_mode_outlined,
                            size: 18,
                          ),
                          label: Text(
                            l10n.themeOptionDark,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      selected: <ThemeMode>{themeMode},
                      onSelectionChanged: (Set<ThemeMode> selection) {
                        if (selection.isNotEmpty) {
                          onThemeModeChanged(selection.first);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const Divider(height: AppConstants.dividerSpace),
              ListTile(
                leading: const Icon(Icons.language_outlined),
                title: Text(l10n.profileLanguageLabel),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      activeLanguageLabel,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: AppConstants.itemSpacing / 2),
                    Icon(
                      Icons.chevron_right,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
                onTap: onLanguageTap,
              ),
              if (showBiometricToggle) ...<Widget>[
                const Divider(height: AppConstants.dividerSpace),
                SwitchListTile.adaptive(
                  secondary: const Icon(Icons.fingerprint_rounded),
                  title: Text(l10n.biometricSignInToggleTitle),
                  subtitle: Text(l10n.biometricSignInToggleSubtitle),
                  value: biometricEnabled,
                  onChanged: isBiometricBusy ? null : onBiometricChanged,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Modal bottom sheet allowing users to select System (`Auto`), `English`, or
/// `हिन्दी` with width constraints on tablets.
class ProfileLanguageBottomSheet extends StatelessWidget {
  /// Creates a [ProfileLanguageBottomSheet].
  const ProfileLanguageBottomSheet({
    required this.selectedLocale,
    required this.deviceLocaleLabel,
    required this.l10n,
    required this.onLocaleSelected,
    super.key,
  });

  /// Currently selected locale override (`null` = Auto).
  final Locale? selectedLocale;

  /// Human-readable native name for the resolved active/device locale.
  final String deviceLocaleLabel;

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Called when the user selects any radio option.
  final ValueChanged<Locale?> onLocaleSelected;

  static const double _sheetMaxWidth = 480.0;

  /// Presents the language bottom sheet constrained nicely on larger screens.
  static Future<void> show(
    BuildContext context, {
    required Locale? selectedLocale,
    required ValueChanged<Locale?> onLocaleSelected,
  }) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final Locale deviceLocale = View.of(context).platformDispatcher.locale;
    final Locale resolvedDeviceLocale =
        deviceLocale.languageCode == AppLocalization.hindi.languageCode
            ? AppLocalization.hindi
            : AppLocalization.english;
    final String deviceLabel =
        AppLocalization.localeDisplayName(resolvedDeviceLocale);

    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: _sheetMaxWidth),
      builder: (BuildContext sheetContext) {
        return ProfileLanguageBottomSheet(
          selectedLocale: selectedLocale,
          deviceLocaleLabel: deviceLabel,
          l10n: l10n,
          onLocaleSelected: (Locale? picked) {
            onLocaleSelected(picked);
            Navigator.of(sheetContext).pop();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Locale? normalizedGroup = switch (selectedLocale?.languageCode) {
      'en' => AppLocalization.english,
      'hi' => AppLocalization.hindi,
      _ => null,
    };

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppConstants.sectionSpacing),
        child: RadioGroup<Locale?>(
          groupValue: normalizedGroup,
          onChanged: onLocaleSelected,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.pagePadding,
                  vertical: AppConstants.itemSpacing,
                ),
                child: Text(
                  l10n.languageSheetTitle,
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              RadioListTile<Locale?>(
                value: null,
                title: Text(l10n.languageAutoTitle),
                subtitle: Text(l10n.languageAutoSubtitle(deviceLocaleLabel)),
              ),
              const RadioListTile<Locale?>(
                value: AppLocalization.english,
                title: Text('English'),
              ),
              const RadioListTile<Locale?>(
                value: AppLocalization.hindi,
                title: Text('हिन्दी'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
