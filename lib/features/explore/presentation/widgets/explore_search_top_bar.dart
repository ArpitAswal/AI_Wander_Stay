import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/shared_widgets/app_text_field.dart';

/// Top search header for `ExploreSearchScreen` containing:
/// - Back button + Hero-shared destination [AppTextField]
class ExploreSearchTopBar extends StatelessWidget {
  /// Creates an [ExploreSearchTopBar].
  const ExploreSearchTopBar({
    required this.controller,
    required this.focusNode,
    required this.onBackTap,
    required this.onQueryChanged,
    required this.onSubmitted,
    required this.onClearTap,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onBackTap;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClearTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final bool compactSpacing = context.isShortViewport;

    return Container(
      color: scheme.surface,
      padding: EdgeInsets.only(
        top: compactSpacing ? 4 : AppConstants.itemSpacing,
        bottom: AppConstants.itemSpacing,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.itemSpacing,
        ),
        child: Row(
          children: <Widget>[
            IconButton(
              onPressed: onBackTap,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              constraints: const BoxConstraints.tightFor(
                width: AppConstants.minTapTargetSize,
                height: AppConstants.minTapTargetSize,
              ),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Hero(
                tag: AppConstants.exploreSearchHeroTag,
                flightShuttleBuilder: (
                  BuildContext _,
                  Animation<double> __,
                  HeroFlightDirection ___,
                  BuildContext ____,
                  BuildContext toHeroContext,
                ) =>
                    Material(
                  type: MaterialType.transparency,
                  child: toHeroContext.widget,
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (
                      BuildContext context,
                      TextEditingValue value,
                      Widget? _,
                    ) {
                      return AppTextField(
                        controller: controller,
                        focusNode: focusNode,
                        autofocus: false,
                        labelText: '',
                        hintText: l10n.searchDestinationHint,
                        textInputAction: TextInputAction.search,
                        borderRadius: 28,
                        filled: true,
                        fillColor: scheme.surfaceContainerLowest,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: scheme.primary,
                        ),
                        suffixIcon: value.text.isNotEmpty
                            ? IconButton(
                                onPressed: onClearTap,
                                tooltip: l10n.searchClearTooltip,
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                        validator: (_) => null,
                        onChanged: onQueryChanged,
                        onFieldSubmitted: onSubmitted,
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppConstants.itemSpacing),
          ],
        ),
      ),
    );
  }
}
