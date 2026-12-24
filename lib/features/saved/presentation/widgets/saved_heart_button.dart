import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/extensions/app_glass_theme.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/presentation/utils/saved_toggle_helper.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_state.dart';

/// Scoped selector watching ONLY whether [stayId] is saved in
/// `SavedStaysCubit`, guaranteeing toggling one stay rebuilds only its own
/// heart widget instead of the surrounding list/screen.
class SavedHeartScope extends StatelessWidget {
  /// Creates a [SavedHeartScope].
  const SavedHeartScope({
    required this.stayId,
    required this.builder,
    this.cubit,
    super.key,
  });

  /// Booking.com `hotel_id` watched in `SavedStaysCubit`.
  final String stayId;

  /// Optional explicit cubit override for isolated widget tests.
  final SavedStaysCubit? cubit;

  /// Builds the heart UI given the scoped `isSaved` boolean and active cubit.
  final Widget Function(
    BuildContext context,
    bool isSaved,
    SavedStaysCubit? activeCubit,
  ) builder;

  SavedStaysCubit? _resolveCubit(BuildContext context) {
    if (cubit != null) return cubit;
    try {
      return context.read<SavedStaysCubit>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final SavedStaysCubit? activeCubit = _resolveCubit(context);
    if (activeCubit == null) {
      return builder(context, false, null);
    }

    return BlocSelector<SavedStaysCubit, SavedStaysState, bool>(
      bloc: activeCubit,
      selector: (SavedStaysState state) => state.isSaved(stayId),
      builder: (BuildContext context, bool isSaved) =>
          builder(context, isSaved, activeCubit),
    );
  }
}

/// Shared single-source-of-truth circular `48dp` heart button used across
/// Explore cards, Search results, Section screens, and Saved cards.
class SavedHeartButton extends StatelessWidget {
  /// Creates a [SavedHeartButton].
  const SavedHeartButton({
    required this.listing,
    this.cubit,
    super.key,
  });

  /// Stay snapshot saved when the heart is tapped.
  final StayListing listing;

  /// Optional explicit cubit override for isolated widget tests.
  final SavedStaysCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final AppGlassTheme glass = context.glassTheme;

    return SavedHeartScope(
      stayId: listing.id,
      cubit: cubit,
      builder: (
        BuildContext context,
        bool isSaved,
        SavedStaysCubit? activeCubit,
      ) {
        return Semantics(
          button: true,
          toggled: isSaved,
          label: isSaved
              ? l10n.exploreSaveSemanticRemove(listing.name)
              : l10n.exploreSaveSemanticAdd(listing.name),
          child: InkResponse(
            onTap: activeCubit == null
                ? null
                : () => toggleSavedWithFeedback(context, activeCubit, listing),
            radius: 24,
            child: SizedBox(
              width: AppConstants.minTapTargetSize,
              height: AppConstants.minTapTargetSize,
              child: Center(
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: glass.glassElevatedSurface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isSaved
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isSaved
                        ? (Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFFEF4444)
                            : scheme.error)
                        : scheme.onSurface,
                    size: 19,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
