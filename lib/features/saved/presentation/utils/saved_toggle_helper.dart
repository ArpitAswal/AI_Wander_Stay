import 'package:flutter/widgets.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/shared_widgets/app_confirm_dialog.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';

/// Shared helper that toggles a stay's saved status via [SavedStaysCubit] with
/// consistent confirmation dialog on removal across every screen and a
/// `"View"` toast action switching to the Saved tab when adding.
Future<void> toggleSavedWithFeedback(
  BuildContext context,
  SavedStaysCubit? cubit,
  StayListing listing,
) async {
  if (cubit == null) return;
  final AppLocalizations l10n = AppLocalization.of(context);

  if (cubit.state.isSaved(listing.id)) {
    final bool confirmed = await AppConfirmDialog.show(
      context,
      routeName: 'removeSavedStayDialog',
      title: l10n.savedRemoveDialogTitle,
      message: l10n.savedRemoveDialogMessage(listing.name),
      confirmLabel: l10n.savedRemoveDialogConfirm,
      cancelLabel: l10n.cancel,
      confirmBackgroundColor: context.colorScheme.error,
      confirmForegroundColor: context.colorScheme.onError,
    );
    if (!confirmed || !context.mounted) return;
    await cubit.removeStay(listing.id);
    if (!context.mounted) return;
    context.showSuccessToast(l10n.exploreSaveToggleRemoved);
    return;
  }

  await cubit.saveStay(listing);
  if (!context.mounted) return;
  context.showSuccess(
    l10n.exploreSaveToggleAdded,
    dur: const Duration(seconds: 3),
    actionLabel: l10n.savedActionView,
    onAction: () => context.appNavigator.go(AppRouteNames.saved),
  );
}
