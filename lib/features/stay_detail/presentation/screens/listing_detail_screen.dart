import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/extensions/app_glass_theme.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_section_widgets.dart';
import 'package:wanderstay/features/saved/presentation/utils/saved_toggle_helper.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_state.dart';
import 'package:wanderstay/features/stay_detail/domain/entities/stay_details.dart';
import 'package:wanderstay/features/stay_detail/presentation/bloc/stay_detail_bloc.dart';
import 'package:wanderstay/features/stay_detail/presentation/bloc/stay_detail_event.dart';
import 'package:wanderstay/features/stay_detail/presentation/bloc/stay_detail_state.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_body_content.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_bottom_bar.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_gallery.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_states.dart';

/// Phase 5 property detail screen (`/explore/listing/:id`) backed by Booking.com
/// `getHotelDetails` via [StayDetailBloc].
///
/// Receives the tapped card's `stayId`, optional [listing] preview, and the
/// Explore/Search date & guest selection so the API request matches the user's
/// chosen trip dates without rendering an editable date picker here.
class ListingDetailScreen extends StatefulWidget {
  /// Creates a [ListingDetailScreen].
  const ListingDetailScreen({
    required this.stayId,
    this.listing,
    this.arrivalDate,
    this.departureDate,
    this.adults = 1,
    this.roomQty = 1,
    this.heroTag,
    this.detailBloc,
    this.savedStaysCubit,
    super.key,
  });

  /// Target Booking.com `hotel_id`.
  final String stayId;

  /// Optional list-card preview used while loading and as fallback metadata.
  final StayListing? listing;

  /// Check-in date forwarded from Explore/Section/Search (`null` uses default).
  final DateTime? arrivalDate;

  /// Check-out date forwarded from Explore/Section/Search (`null` uses default).
  final DateTime? departureDate;

  /// Adult guest count forwarded to `getHotelDetails`.
  final int adults;

  /// Room quantity forwarded to `getHotelDetails`.
  final int roomQty;

  /// Optional [Hero] tag matching the tapped card's cover photo.
  final String? heroTag;

  /// Optional BLoC override for isolated widget tests.
  final StayDetailBloc? detailBloc;

  /// Optional saved-stays cubit override for isolated widget tests.
  final SavedStaysCubit? savedStaysCubit;

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  late final StayDetailBloc _detailBloc;
  late final bool _ownsBloc;
  late final PageController _galleryController;
  late final ValueNotifier<int> _galleryIndexNotifier;

  @override
  void initState() {
    super.initState();
    _galleryController = PageController();
    _galleryIndexNotifier = ValueNotifier<int>(0);

    final StayDetailBloc? override = widget.detailBloc;
    if (override != null) {
      _detailBloc = override;
      _ownsBloc = false;
    } else {
      _detailBloc = Injection.getIt<StayDetailBloc>();
      _ownsBloc = true;
    }

    _detailBloc.add(
      StayDetailStarted(
        stayId: widget.stayId,
        previewListing: widget.listing,
        arrivalDate: widget.arrivalDate,
        departureDate: widget.departureDate,
        adults: widget.adults,
        roomQty: widget.roomQty,
      ),
    );
  }

  @override
  void dispose() {
    _galleryController.dispose();
    _galleryIndexNotifier.dispose();
    if (_ownsBloc) {
      _detailBloc.close();
    }
    super.dispose();
  }

  double _resolveHeroHeight(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    if (context.isShortViewport) {
      return math.max(180.0, size.height * 0.44);
    }
    if (!context.isCompactLayout) {
      return math.min(380.0, size.height * 0.38);
    }
    return math.max(220.0, math.min(300.0, size.height * 0.34));
  }

  @override
  Widget build(BuildContext context) {
    final Widget screenContent = BlocProvider<StayDetailBloc>.value(
      value: _detailBloc,
      child: Builder(
        builder: (BuildContext context) {
          final AppLocalizations l10n = AppLocalization.of(context);
          final double heroHeight = _resolveHeroHeight(context);

          return BlocBuilder<StayDetailBloc, StayDetailState>(
            builder: (BuildContext context, StayDetailState state) {
              final StayDetails? details = state.details;
              final ColorScheme scheme = context.colorScheme;
              final SavedStaysCubit? savedCubit =
                  widget.savedStaysCubit ?? _tryReadSavedCubit(context);

              return Scaffold(
                appBar: _buildAppBar(context, l10n, scheme, state),
                body: _buildBody(context, l10n, state, heroHeight, savedCubit),
                bottomNavigationBar:
                    state.status == StayDetailStatus.loaded && details != null
                        ? StayDetailBottomBar(
                            details: details,
                            roomQty: state.roomQty,
                            onBookTap: () => context.showSuccessToast(
                              l10n.detailBookingComingSoon,
                            ),
                          )
                        : null,
              );
            },
          );
        },
      ),
    );

    final SavedStaysCubit? overrideSaved = widget.savedStaysCubit;
    if (overrideSaved != null) {
      return BlocProvider<SavedStaysCubit>.value(
        value: overrideSaved,
        child: screenContent,
      );
    }
    return screenContent;
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    StayDetailState state,
  ) {
    return AppBar(
      backgroundColor: context.glassTheme.glassElevatedSurface,
      surfaceTintColor: Colors.transparent,
      titleSpacing: AppConstants.itemSpacing,
      leadingWidth: 64,
      leading: Center(
        child: IconButton(
          tooltip: l10n.detailGoBack,
          onPressed: () => context.appNavigator.pop(),
          style: IconButton.styleFrom(
            backgroundColor: scheme.surfaceContainerLow,
            foregroundColor: scheme.onSurface,
            fixedSize: const Size(40, 40),
            minimumSize: const Size(40, 40),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
          icon: const Icon(Icons.arrow_back_rounded, size: 22),
        ),
      ),
      title: Text(
        state.displayTitle ?? l10n.listingDetailStubTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(
          height: AppConstants.dividerSpace,
          thickness: AppConstants.dividerThickness,
          color: scheme.outlineVariant,
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    StayDetailState state,
    double heroHeight,
    SavedStaysCubit? savedCubit,
  ) {
    return switch (state.status) {
      StayDetailStatus.unavailable => StayDetailUnavailableView(
          stayName: state.displayTitle,
          onGoBack: () => context.appNavigator.pop(),
        ),
      StayDetailStatus.failure => ExploreFullScreenErrorView(
          errorKey: state.errorKey ?? ExploreErrorKey.unknown,
          retryAfterSeconds: state.rateLimitRetryAfterSeconds,
          onRetry: () => _detailBloc.add(const StayDetailRetried()),
          secondaryLabel: l10n.detailGoBack,
          onSecondaryTap: () => context.appNavigator.pop(),
        ),
      StayDetailStatus.initial ||
      StayDetailStatus.loading ||
      StayDetailStatus.loaded =>
        _buildScrollContent(context, l10n, state, heroHeight, savedCubit),
    };
  }

  Widget _buildScrollContent(
    BuildContext context,
    AppLocalizations l10n,
    StayDetailState state,
    double heroHeight,
    SavedStaysCubit? savedCubit,
  ) {
    final StayDetails? details = state.details;
    final List<String> heroPhotos = details != null
        ? details.photoUrls
        : (state.previewListing?.coverPhotoUrl.isNotEmpty == true
            ? <String>[state.previewListing!.coverPhotoUrl]
            : const <String>[]);
    final double contentMaxWidth = context.isMedium && !context.isShortViewport
        ? 720.0
        : AppConstants.detailMaxContentWidth;

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: contentMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              StayDetailGallery(
                photoUrls: heroPhotos,
                pageController: _galleryController,
                pageIndexNotifier: _galleryIndexNotifier,
                height: heroHeight,
                heroTag: widget.heroTag,
              ),
              if (state.status == StayDetailStatus.loaded && details != null)
                _buildBodyWithWishlist(
                  context,
                  l10n,
                  details,
                  state.roomQty,
                  savedCubit,
                )
              else
                StayDetailLoadingShimmer(
                  heroHeight: heroHeight,
                  includeHero: false,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBodyWithWishlist(
    BuildContext context,
    AppLocalizations l10n,
    StayDetails details,
    int roomQty,
    SavedStaysCubit? savedCubit,
  ) {
    Future<void> shareStay() async {
      final String summary = '${details.name} — ${details.fullAddress}';
      await Clipboard.setData(ClipboardData(text: summary));
      if (!context.mounted) return;
      context.showSuccess(l10n.detailShareCopied);
    }

    void handleRoomQtyChanged(int nextQty) {
      _detailBloc.add(StayDetailRoomQtyChanged(nextQty));
    }

    if (savedCubit == null) {
      return StayDetailBodyContent(
        details: details,
        roomQty: roomQty,
        onRoomQtyChanged: handleRoomQtyChanged,
        onLocationTap: () => context.showSuccessToast(l10n.detailMapComingSoon),
        onCheckoutTap: () =>
            context.showSuccessToast(l10n.detailBookingComingSoon),
        onShareTap: shareStay,
      );
    }

    return BlocBuilder<SavedStaysCubit, SavedStaysState>(
      bloc: savedCubit,
      builder: (BuildContext context, SavedStaysState savedState) {
        final StayListing favoriteTarget = details.toStayListing();
        final bool isSaved = savedState.isSaved(favoriteTarget.id);
        return StayDetailBodyContent(
          details: details,
          roomQty: roomQty,
          onRoomQtyChanged: handleRoomQtyChanged,
          isSaved: isSaved,
          onWishlistTap: () =>
              toggleSavedWithFeedback(context, savedCubit, favoriteTarget),
          onCheckoutTap: () =>
              context.showSuccessToast(l10n.detailBookingComingSoon),
          onShareTap: shareStay,
          onLocationTap: () =>
              context.showSuccessToast(l10n.detailMapComingSoon),
        );
      },
    );
  }

  SavedStaysCubit? _tryReadSavedCubit(BuildContext context) {
    try {
      return context.read<SavedStaysCubit>();
    } on ProviderNotFoundException {
      return null;
    }
  }
}
