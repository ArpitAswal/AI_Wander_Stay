import 'package:flutter/widgets.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';

/// Shared helper that toggles a stay's saved status via [SavedStaysCubit] and
/// shows the matching localized confirmation toast.
Future<void> toggleSavedWithFeedback(
  BuildContext context,
  SavedStaysCubit? cubit,
  StayListing listing,
) async {
  if (cubit == null) return;
  final AppLocalizations l10n = AppLocalization.of(context);
  final bool saved = await cubit.toggleSaved(listing);
  if (!context.mounted) return;
  context.showSuccessToast(
    saved ? l10n.exploreSaveToggleAdded : l10n.exploreSaveToggleRemoved,
  );
}
