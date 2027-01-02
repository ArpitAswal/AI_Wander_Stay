import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/shared_widgets/app_confirm_dialog.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_state.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/domain/entities/saved_stay.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_state.dart';
import 'package:wanderstay/features/saved/presentation/widgets/saved_guest_banner.dart';
import 'package:wanderstay/features/saved/presentation/widgets/saved_states.dart';
import 'package:wanderstay/features/saved/presentation/widgets/saved_stay_card.dart';

/// Adaptive wishlist screen displayed inside the Saved tab of `AppShell`.
///
/// Reads exclusively from the app-wide [SavedStaysCubit] (zero API calls):
/// - **Phone / short viewport**: 1-column list.
/// - **Medium tablet (600–839dp)**: 2-column grid.
/// - **Expanded+ (≥840dp)**: 3-column grid.
class SavedScreen extends StatelessWidget {
  /// Creates the [SavedScreen].
  const SavedScreen({
    this.savedStaysCubit,
    this.sessionCubit,
    super.key,
  });

  /// Optional override for isolated widget tests.
  final SavedStaysCubit? savedStaysCubit;

  /// Optional override for isolated widget tests.
  final SessionCubit? sessionCubit;

  int _resolveColumns(BuildContext context) {
    if (context.isCompactLayout) return 1;
    if (context.usesMasterDetail) return 3;
    return 2;
  }

  /// Uses saved dates only if both exist and check-in is today or later;
  /// otherwise omits dates so `ListingDetailScreen` falls back to defaults.
  void _openStayDetail(BuildContext context, SavedStay entry) {
    final StayListing listing = entry.listing;
    final String heroTag = 'stay_hero_saved_${listing.id}';
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final DateTime? parsedCheckin = listing.checkinDate != null
        ? DateTime.tryParse(listing.checkinDate!)
        : null;
    final DateTime? parsedCheckout = listing.checkoutDate != null
        ? DateTime.tryParse(listing.checkoutDate!)
        : null;
    final bool hasValidFutureDates = parsedCheckin != null &&
        parsedCheckout != null &&
        !DateUtils.dateOnly(parsedCheckin).isBefore(today) &&
        parsedCheckout.isAfter(parsedCheckin);

    final Map<String, String> queryParams = <String, String>{
      if (hasValidFutureDates) ...<String, String>{
        'arrival': listing.checkinDate!,
        'departure': listing.checkoutDate!,
      },
    };

    context.appNavigator.push(
      AppRouteNames.listingDetail,
      pathParameters: <String, String>{'id': listing.id},
      queryParameters: queryParams,
      payload: ListingDetailArgs(
        stayId: listing.id,
        listing: listing,
        arrivalDate: hasValidFutureDates ? parsedCheckin : null,
        departureDate: hasValidFutureDates ? parsedCheckout : null,
        heroTag: heroTag,
      ),
    );
  }

  void _openSignInForSync(BuildContext context) {
    context.appNavigator.push(
      AppRouteNames.auth,
      queryParameters: const <String, String>{
        AppRoutes.fromQueryParam: AppRoutes.saved,
      },
    );
  }

  Future<void> _confirmClearWishlist(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    SavedStaysCubit cubit,
  ) async {
    final bool confirmed = await AppConfirmDialog.show(
      context,
      routeName: 'clearWishlistDialog',
      title: l10n.wishlistClearDialogTitle,
      message: l10n.wishlistClearDialogMessage,
      confirmLabel: l10n.wishlistClearDialogConfirm,
      cancelLabel: l10n.cancel,
      confirmBackgroundColor: scheme.error,
      confirmForegroundColor: scheme.onError,
    );
    if (!confirmed || !context.mounted) return;
    await cubit.clearAllWishlist();
    if (!context.mounted) return;
    context.showSuccessToast(l10n.wishlistClearedToast);
  }

  String _resolveSyncErrorMessage(
    AppLocalizations l10n,
    SavedSyncErrorKey key,
  ) {
    return switch (key) {
      SavedSyncErrorKey.permissionDenied => l10n.savedSyncErrorPermission,
      SavedSyncErrorKey.offline => l10n.savedSyncErrorOffline,
      SavedSyncErrorKey.unknown => l10n.savedSyncErrorGeneric,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final int columns = _resolveColumns(context);
    final double horizontalPadding = context.isCompactLayout
        ? AppConstants.sectionSpacing
        : AppConstants.pagePadding;

    final SavedStaysCubit? activeSavedCubit =
        savedStaysCubit ?? _tryRead<SavedStaysCubit>(context);
    final SessionCubit? activeSessionCubit =
        sessionCubit ?? _tryRead<SessionCubit>(context);

    Widget buildWithSession(bool isGuest) {
      if (activeSavedCubit == null) {
        return Scaffold(
          body: SafeArea(
            child: SavedEmptyView(
              onExploreTap: () =>
                  context.appNavigator.go(AppRouteNames.explore),
            ),
          ),
        );
      }

      return BlocConsumer<SavedStaysCubit, SavedStaysState>(
        bloc: activeSavedCubit,
        listenWhen: (SavedStaysState prev, SavedStaysState next) =>
            prev.syncErrorSequence != next.syncErrorSequence &&
            next.syncErrorKey != null,
        listener: (BuildContext listenerContext, SavedStaysState state) {
          final SavedSyncErrorKey key = state.syncErrorKey!;
          final String msg = _resolveSyncErrorMessage(
              AppLocalization.of(listenerContext), key);
          if (key == SavedSyncErrorKey.offline) {
            MessageUtils.showWarningToast(listenerContext, msg);
          } else {
            MessageUtils.showErrorToast(listenerContext, msg);
          }
        },
        builder: (BuildContext context, SavedStaysState state) {
          final int count = state.savedStays.length;

          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      AppConstants.sectionSpacing,
                      horizontalPadding,
                      12,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            l10n.savedTitle,
                            style: (context.isCompact
                                    ? textTheme.headlineSmall
                                    : textTheme.headlineMedium)
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (!state.isLoading && count > 0) ...<Widget>[
                          Text(
                            l10n.savedCount(count),
                            style: textTheme.titleMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _confirmClearWishlist(
                              context,
                              l10n,
                              scheme,
                              activeSavedCubit,
                            ),
                            constraints: const BoxConstraints.tightFor(
                              width: AppConstants.minTapTargetSize,
                              height: AppConstants.minTapTargetSize,
                            ),
                            iconSize: AppConstants.defaultIconSize * 1.5,
                            tooltip: l10n.wishlistClearAllTooltip,
                            icon: Image.asset(
                              AppAssets.deleteWishlistLogo,
                              width: AppConstants.defaultIconSize * 1.5,
                              height: AppConstants.defaultIconSize * 1.5,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.delete_outline_rounded,
                                color: scheme.error,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (isGuest && count > 0)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        0,
                        horizontalPadding,
                        12,
                      ),
                      child: SavedGuestBanner(
                        onLoginTap: () => _openSignInForSync(context),
                      ),
                    )
                  else if (state.isOfflineCache)
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        0,
                        horizontalPadding,
                        12,
                      ),
                      child: const SavedOfflineBanner(),
                    ),
                  Expanded(
                    child: _buildBodyContent(
                      context,
                      state,
                      columns: columns,
                      horizontalPadding: horizontalPadding,
                      activeSavedCubit: activeSavedCubit,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    if (activeSessionCubit == null) {
      return buildWithSession(true);
    }

    return BlocSelector<SessionCubit, SessionState, bool>(
      bloc: activeSessionCubit,
      selector: (SessionState state) => state.tier == AuthTier.guest,
      builder: (_, bool isGuest) => buildWithSession(isGuest),
    );
  }

  Widget _buildBodyContent(
    BuildContext context,
    SavedStaysState state, {
    required int columns,
    required double horizontalPadding,
    required SavedStaysCubit activeSavedCubit,
  }) {
    if (state.isLoading) {
      return SavedLoadingSkeleton(columns: columns);
    }

    if (state.savedStays.isEmpty) {
      return SavedEmptyView(
        onExploreTap: () => context.appNavigator.go(AppRouteNames.explore),
      );
    }

    final EdgeInsets listPadding = EdgeInsets.fromLTRB(
      horizontalPadding,
      4,
      horizontalPadding,
      AppConstants.pagePadding,
    );

    if (columns <= 1) {
      return ListView.separated(
        padding: listPadding,
        itemCount: state.savedStays.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) {
          final SavedStay entry = state.savedStays[index];
          return SavedStayCard(
            key: ValueKey<String>('saved_card_${entry.id}'),
            entry: entry,
            savedStaysCubit: activeSavedCubit,
            heroTag: 'stay_hero_saved_${entry.id}',
            onTap: () => _openStayDetail(context, entry),
          );
        },
      );
    }

    return GridView.builder(
      padding: listPadding,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        mainAxisExtent: 148,
      ),
      itemCount: state.savedStays.length,
      itemBuilder: (BuildContext context, int index) {
        final SavedStay entry = state.savedStays[index];
        return SavedStayCard(
          key: ValueKey<String>('saved_card_${entry.id}'),
          entry: entry,
          savedStaysCubit: activeSavedCubit,
          heroTag: 'stay_hero_saved_${entry.id}',
          onTap: () => _openStayDetail(context, entry),
        );
      },
    );
  }

  T? _tryRead<T extends Object>(BuildContext context) {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }
}
