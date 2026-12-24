import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/extensions/app_glass_theme.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_deep_link.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/services/share_service.dart';
import 'package:wanderstay/core/utils/status_message.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';
import 'package:wanderstay/features/cart/presentation/viewmodels/cart_cubit.dart';
import 'package:wanderstay/features/cart/presentation/widgets/cart_guest_sign_in_sheet.dart';
import 'package:wanderstay/features/cart/presentation/widgets/cart_icon_badge.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/explore/presentation/widgets/explore_section_widgets.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';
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
    this.cartCubit,
    this.sessionCubit,
    this.shareService,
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

  /// Optional cart cubit override for isolated widget tests.
  final CartCubit? cartCubit;

  /// Optional session cubit override for isolated widget tests.
  final SessionCubit? sessionCubit;

  /// Optional native share service override for isolated widget tests.
  final ShareService? shareService;

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  late final StayDetailBloc _detailBloc;
  late final bool _ownsBloc;
  late final PageController _galleryController;
  late final ValueNotifier<int> _galleryIndexNotifier;
  bool _isSharing = false;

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
                  widget.savedStaysCubit ?? _tryRead<SavedStaysCubit>(context);
              final CartCubit? activeCartCubit =
                  widget.cartCubit ?? _tryRead<CartCubit>(context);
              final SessionCubit? activeSessionCubit =
                  widget.sessionCubit ?? _tryRead<SessionCubit>(context);

              return Scaffold(
                appBar: _buildAppBar(
                  context,
                  l10n,
                  scheme,
                  state,
                  activeCartCubit,
                  activeSessionCubit,
                ),
                body: _buildBody(
                  context,
                  l10n,
                  state,
                  heroHeight,
                  savedCubit,
                  activeCartCubit,
                  activeSessionCubit,
                ),
                bottomNavigationBar:
                    state.status == StayDetailStatus.loaded && details != null
                        ? StayDetailBottomBar(
                            details: details,
                            roomQty: state.roomQty,
                            nights: state.nights,
                            onBookTap: () => _handleAddToCartTap(
                              context,
                              l10n,
                              state,
                              details,
                              activeCartCubit,
                              activeSessionCubit,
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
    CartCubit? activeCartCubit,
    SessionCubit? activeSessionCubit,
  ) {
    return AppBar(
      backgroundColor: context.glassTheme.glassElevatedSurface,
      surfaceTintColor: Colors.transparent,
      titleSpacing: AppConstants.itemSpacing,
      leadingWidth: 64,
      leading: Center(
        child: IconButton(
          tooltip: l10n.detailGoBack,
          onPressed: () {
            if (context.appNavigator.canPop) {
              context.appNavigator.pop();
            } else {
              context.appNavigator.go(AppRouteNames.explore);
            }
          },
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
      actions: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.only(
            end: AppConstants.itemSpacing,
          ),
          child: CartIconBadge(
            cartCubit: activeCartCubit,
            sessionCubit: activeSessionCubit,
          ),
        ),
      ],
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
    CartCubit? activeCartCubit,
    SessionCubit? activeSessionCubit,
  ) {
    return switch (state.status) {
      StayDetailStatus.unavailable => StayDetailUnavailableView(
          stayName: state.displayTitle,
          onGoBack: () {
            if (context.appNavigator.canPop) {
              context.appNavigator.pop();
            } else {
              context.appNavigator.go(AppRouteNames.explore);
            }
          },
        ),
      StayDetailStatus.failure => ExploreFullScreenErrorView(
          errorKey: state.errorKey ?? ExploreErrorKey.unknown,
          retryAfterSeconds: state.rateLimitRetryAfterSeconds,
          onRetry: () => _detailBloc.add(const StayDetailRetried()),
          secondaryLabel: l10n.detailGoBack,
          onSecondaryTap: () {
            if (context.appNavigator.canPop) {
              context.appNavigator.pop();
            } else {
              context.appNavigator.go(AppRouteNames.explore);
            }
          },
        ),
      StayDetailStatus.initial ||
      StayDetailStatus.loading ||
      StayDetailStatus.loaded =>
        _buildScrollContent(
          context,
          l10n,
          state,
          heroHeight,
          savedCubit,
          activeCartCubit,
          activeSessionCubit,
        ),
    };
  }

  Widget _buildScrollContent(
    BuildContext context,
    AppLocalizations l10n,
    StayDetailState state,
    double heroHeight,
    SavedStaysCubit? savedCubit,
    CartCubit? activeCartCubit,
    SessionCubit? activeSessionCubit,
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
                  state,
                  savedCubit,
                  activeCartCubit,
                  activeSessionCubit,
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
    StayDetailState detailState,
    SavedStaysCubit? savedCubit,
    CartCubit? activeCartCubit,
    SessionCubit? activeSessionCubit,
  ) {
    Future<void> shareStay() async {
      if (_isSharing) return;
      _isSharing = true;

      final Uri shareUri = AppDeepLink.buildStayShareUri(
        stayId: details.hotelId,
        arrivalDate: detailState.arrivalDate,
        departureDate: detailState.departureDate,
        adults: detailState.adults,
        roomQty: detailState.roomQty,
        category: details.category,
      );
      final String location = <String>[
        details.city.trim(),
        details.country.trim(),
      ].where((String part) => part.isNotEmpty).join(', ');
      final String message = l10n.detailShareMessage(
        details.name,
        location.isNotEmpty ? location : details.fullAddress,
        shareUri.toString(),
      );
      final String primaryPhotoUrl = details.photoUrls
          .map((String url) => url.trim())
          .firstWhere((String url) => url.isNotEmpty, orElse: () => '');

      final RenderObject? renderObject = context.findRenderObject();
      final Rect? shareOrigin =
          renderObject is RenderBox && renderObject.hasSize
              ? renderObject.localToGlobal(Offset.zero) & renderObject.size
              : null;

      final ShareService activeShareService = widget.shareService ??
          (Injection.getIt.isRegistered<ShareService>()
              ? Injection.getIt<ShareService>()
              : SharePlusServiceImpl());

      try {
        await activeShareService.shareContent(
          text: message,
          subject: details.name,
          title: details.name,
          imageUrl: primaryPhotoUrl.isEmpty ? null : primaryPhotoUrl,
          sharePositionOrigin: shareOrigin,
        );
      } catch (_) {
        if (!context.mounted) return;
        context.showErrorToast(l10n.detailShareFailed);
      } finally {
        _isSharing = false;
      }
    }

    void handleRoomQtyChanged(int nextQty) {
      _detailBloc.add(StayDetailRoomQtyChanged(nextQty));
    }

    return StayDetailBodyContent(
      details: details,
      favoriteTarget: savedCubit == null ? null : details.toStayListing(),
      savedStaysCubit: savedCubit,
      roomQty: detailState.roomQty,
      onRoomQtyChanged: handleRoomQtyChanged,
      onCheckoutTap: () => _handleCheckoutTap(
        context,
        l10n,
        detailState,
        details,
        activeCartCubit,
        activeSessionCubit,
      ),
      onShareTap: shareStay,
      onLocationTap: () => context.showSuccessToast(l10n.detailMapComingSoon),
    );
  }

  Future<void> _handleAddToCartTap(
    BuildContext context,
    AppLocalizations l10n,
    StayDetailState state,
    StayDetails details,
    CartCubit? activeCartCubit,
    SessionCubit? activeSessionCubit,
  ) async {
    final bool isGuest =
        (activeSessionCubit?.state.tier ?? AuthTier.guest) == AuthTier.guest;
    if (isGuest) {
      await CartGuestSignInSheet.show(
        context,
        returnLocation: _detailReturnPath(details.hotelId, state),
      );
      return;
    }

    if (activeCartCubit == null) {
      context.showSuccessToast(l10n.detailBookingComingSoon);
      return;
    }

    final CartItem nextItem = _buildCartItem(state, details);
    final CartItem? existing = activeCartCubit.state.itemForTrip(
      hotelId: nextItem.hotelId,
      arrivalDate: nextItem.arrivalDate,
      departureDate: nextItem.departureDate,
    );
    if (existing != null) {
      final bool unchanged = existing.roomQty == nextItem.roomQty &&
          existing.adults == nextItem.adults;
      if (unchanged) {
        context.showSuccess(
          l10n.detailAlreadyInCartToast,
          dur: const Duration(seconds: 3),
          actionLabel: l10n.savedActionView,
          onAction: () => context.appNavigator.push<void>(AppRouteNames.cart),
        );
        return;
      }
    }

    final bool added = await activeCartCubit.addToCart(nextItem);
    if (!context.mounted) return;
    if (!added) {
      await CartGuestSignInSheet.show(
        context,
        returnLocation: _detailReturnPath(details.hotelId, state),
      );
      return;
    }

    context.showSuccess(
      existing != null
          ? l10n.detailUpdatedCartToast
          : l10n.detailAddedToCartToast,
      dur: const Duration(seconds: 3),
      actionLabel: l10n.savedActionView,
      onAction: () => context.appNavigator.push<void>(AppRouteNames.cart),
    );
  }

  Future<void> _handleCheckoutTap(
    BuildContext context,
    AppLocalizations l10n,
    StayDetailState state,
    StayDetails details,
    CartCubit? activeCartCubit,
    SessionCubit? activeSessionCubit,
  ) async {
    final bool isGuest =
        (activeSessionCubit?.state.tier ?? AuthTier.guest) == AuthTier.guest;
    if (isGuest) {
      await CartGuestSignInSheet.show(
        context,
        returnLocation: _detailReturnPath(details.hotelId, state),
      );
      return;
    }

    // Add to cart automatically if absent for the selected trip dates so
    // Checkout & Cart stay in sync without overwriting different dates.
    if (activeCartCubit != null) {
      final CartItem checkoutItem = _buildCartItem(state, details);
      final CartItem? existing = activeCartCubit.state.itemForTrip(
        hotelId: checkoutItem.hotelId,
        arrivalDate: checkoutItem.arrivalDate,
        departureDate: checkoutItem.departureDate,
      );
      if (existing == null || existing.roomQty != checkoutItem.roomQty) {
        await activeCartCubit.addToCart(checkoutItem);
        if (!context.mounted) return;
      }
    }
    context.showSuccessToast(l10n.detailBookingComingSoon);
  }

  String _detailReturnPath(String hotelId, StayDetailState state) {
    final Uri uri = AppDeepLink.buildStayShareUri(
      stayId: hotelId,
      arrivalDate: state.arrivalDate,
      departureDate: state.departureDate,
      adults: state.adults,
      roomQty: state.roomQty,
    );
    return uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
  }

  CartItem _buildCartItem(StayDetailState state, StayDetails details) {
    final int nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final StayRoomOption? primaryRoom =
        details.rooms.isNotEmpty ? details.rooms.first : null;
    final String cancelSummary = primaryRoom != null &&
            primaryRoom.cancellationDescription.trim().isNotEmpty
        ? primaryRoom.cancellationDescription.trim()
        : (primaryRoom?.cancellationTitle.trim() ?? '');

    final List<String> policies = <String>[
      if (cancelSummary.isNotEmpty) cancelSummary,
      ...details.importantInfo.where(
        (String info) => info.trim().isNotEmpty && info.trim() != cancelSummary,
      ),
    ];

    final int baseNights = details.nights < 1 ? 1 : details.nights;
    final double? scaledExcluded = details.excludedChargesAmount != null &&
            details.excludedChargesAmount! > 0
        ? (details.excludedChargesAmount! / baseNights) * state.nights
        : null;

    return CartItem(
      listing: details.toStayListing(),
      arrivalDate: _formatIsoDate(state.arrivalDate),
      departureDate: _formatIsoDate(state.departureDate),
      nights: state.nights,
      adults: state.adults < 1 ? 1 : state.adults,
      roomQty: state.roomQty < 1 ? 1 : state.roomQty,
      availableRooms:
          details.availableRooms > 0 ? details.availableRooms : null,
      nightlyPrice: details.nightlyPrice,
      totalPrice: details.totalPrice,
      excludedChargesAmount: scaledExcluded,
      roomName: primaryRoom?.name ?? '',
      bedSummary: primaryRoom?.bedSummary ?? '',
      maxOccupancyPerRoom:
          (primaryRoom?.maxOccupancy ?? 2) < 1 ? 2 : primaryRoom!.maxOccupancy,
      cancellationSummary: cancelSummary,
      policyNotes: List<String>.unmodifiable(policies),
      addedAtMs: nowMs,
      updatedAtMs: nowMs,
    );
  }

  static String _formatIsoDate(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  T? _tryRead<T extends StateStreamableSource<Object?>>(BuildContext context) {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }
}
