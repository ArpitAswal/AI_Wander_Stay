import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';

/// Legal links section (`Terms of Service`, `Privacy Policy`) on `ProfileScreen`.
class ProfileLegalCard extends StatelessWidget {
  /// Creates a [ProfileLegalCard].
  const ProfileLegalCard({
    required this.l10n,
    required this.onOpenLegal,
    super.key,
  });

  /// Localized strings bundle.
  final AppLocalizations l10n;

  /// Invoked when tapping Terms of Service or Privacy Policy.
  final ValueChanged<LegalDocument> onOpenLegal;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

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
            l10n.profileSectionLegal.toUpperCase(),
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
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(l10n.termsTitle),
                trailing: Icon(
                  Icons.chevron_right,
                  color: scheme.onSurfaceVariant,
                ),
                onTap: () => onOpenLegal(LegalDocument.terms),
              ),
              const Divider(height: AppConstants.dividerSpace),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(l10n.privacyTitle),
                trailing: Icon(
                  Icons.chevron_right,
                  color: scheme.onSurfaceVariant,
                ),
                onTap: () => onOpenLegal(LegalDocument.privacy),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dynamic semantic app version label loaded cleanly from native bundle info.
class ProfileVersionFooter extends StatefulWidget {
  /// Creates a [ProfileVersionFooter].
  const ProfileVersionFooter({
    this.packageInfoLoader,
    super.key,
  });

  /// Optional loader override for isolated widget tests.
  final Future<PackageInfo> Function()? packageInfoLoader;

  @override
  State<ProfileVersionFooter> createState() => _ProfileVersionFooterState();
}

class _ProfileVersionFooterState extends State<ProfileVersionFooter> {
  late final Future<String?> _versionFuture;

  @override
  void initState() {
    super.initState();
    _versionFuture = _loadVersion();
  }

  Future<String?> _loadVersion() async {
    try {
      final PackageInfo info =
          await (widget.packageInfoLoader ?? PackageInfo.fromPlatform)();
      final String trimmed = info.version.trim();
      return trimmed.isEmpty ? null : trimmed;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;

    return FutureBuilder<String?>(
      future: _versionFuture,
      builder: (BuildContext context, AsyncSnapshot<String?> snapshot) {
        final String? version = snapshot.data;
        if (version == null || version.isEmpty) {
          return const SizedBox.shrink();
        }
        return Text(
          l10n.appVersionLabel(version),
          textAlign: TextAlign.center,
          style: context.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        );
      },
    );
  }
}
