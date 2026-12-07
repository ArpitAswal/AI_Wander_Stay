import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';

/// Displays bundled Terms of Service or Privacy Policy Markdown documents.
///
/// Pushed on `rootNavigatorKey` from [SignUpScreen] so underlying form input
/// and `SignUpCubit` state remain intact when the user pops back.
class LegalDocumentScreen extends StatefulWidget {
  /// Creates a [LegalDocumentScreen] for [document].
  const LegalDocumentScreen({
    required this.document,
    super.key,
  });

  /// Selected legal document (`terms` or `privacy`).
  final LegalDocument document;

  @override
  State<LegalDocumentScreen> createState() => _LegalDocumentScreenState();
}

class _LegalDocumentScreenState extends State<LegalDocumentScreen> {
  static const double _maxReadableWidth = 720.0;
  late final Future<String> _markdownFuture;

  @override
  void initState() {
    super.initState();
    _markdownFuture = rootBundle.loadString(widget.document.assetPath);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final String title = switch (widget.document) {
      LegalDocument.terms => l10n.termsTitle,
      LegalDocument.privacy => l10n.privacyTitle,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          onPressed: () {
            if (context.appNavigator.canPop) {
              context.appNavigator.pop();
            }
          },
          icon: const Icon(Icons.close),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<String>(
          future: _markdownFuture,
          builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.pagePadding),
                  child: Text(
                    'Unable to load document.',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.error,
                    ),
                  ),
                ),
              );
            }

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxReadableWidth),
                child: Markdown(
                  data: snapshot.data!,
                  padding: const EdgeInsets.all(AppConstants.pagePadding),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
