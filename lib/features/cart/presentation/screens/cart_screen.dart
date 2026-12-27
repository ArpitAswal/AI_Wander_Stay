import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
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
import 'package:wanderstay/features/booking/domain/entities/checkout_models.dart';
import 'package:wanderstay/features/cart/domain/entities/cart_item.dart';
import 'package:wanderstay/features/cart/presentation/viewmodels/cart_cubit.dart';
import 'package:wanderstay/features/cart/presentation/viewmodels/cart_state.dart';
import 'package:wanderstay/features/cart/presentation/widgets/cart_bottom_bar.dart';
import 'package:wanderstay/features/cart/presentation/widgets/cart_item_card.dart';
import 'package:wanderstay/features/cart/presentation/widgets/cart_states.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_feed_result.dart';

/// Adaptive Cart screen listing stays saved in `users/{uid}/cart/{hotelId}`.
///
/// Behavior:
/// - **Guests**: shows [CartGuestView] (`"Sign in to see your cart"`) pushing
///   `/auth?from=/cart` so login returns straight back to Cart.
/// - **Signed-in users**: renders live Firestore cart items via [CartCubit],
///   supporting per-item removal (with `AppConfirmDialog`), clear-all cart,
///   room quantity steppers, and per-stay Checkout.
class CartScreen extends StatelessWidget {
  /// Creates a [CartScreen].
  const CartScreen({
    this.cartCubit,
    this.sessionCubit,
    super.key,
  });

  /// Optional override for isolated widget tests.
  final CartCubit? cartCubit;

  /// Optional override for isolated widget tests.
  final SessionCubit? sessionCubit;

  /// Resolves Material 3 adaptive grid column counts:
  /// - `1` on Compact (`< 600dp`) or Short Viewports (`<= 550dp`),
  /// - `2` across Medium, Expanded, and Desktop containers constrained to
  ///   `AppConstants.detailMaxContentWidth` (`1120.0`) so cart cards stay wide
  ///   without wrapping titles or leaving empty 3rd columns.
  int _resolveColumns(BuildContext context) {
    if (context.isCompactLayout) return 1;
    return 2;
  }

  T? _tryRead<T extends StateStreamableSource<Object?>>(BuildContext context) {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _openSignIn(BuildContext context) {
    context.appNavigator.push<void>(
      AppRouteNames.auth,
      queryParameters: const <String, String>{
        AppRoutes.fromQueryParam: AppRoutes.cart,
      },
    );
  }

  void _openStayDetail(BuildContext context, CartItem item) {
    final String heroTag = 'stay_hero_cart_${item.id}';
    final DateTime? parsedArrival = DateTime.tryParse(item.arrivalDate);
    final DateTime? parsedDeparture = DateTime.tryParse(item.departureDate);

    context.appNavigator.push<void>(
      AppRouteNames.listingDetail,
      pathParameters: <String, String>{'id': item.hotelId},
      queryParameters: <String, String>{
        'arrival': item.arrivalDate,
        'departure': item.departureDate,
        'adults': '${item.adults}',
        'roomQty': '${item.roomQty}',
      },
      payload: ListingDetailArgs(
        stayId: item.hotelId,
        listing: item.listing,
        arrivalDate: parsedArrival,
        departureDate: parsedDeparture,
        adults: item.adults,
        roomQty: item.roomQty,
        heroTag: heroTag,
      ),
    );
  }

  Future<void> _confirmRemoveItem(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    CartCubit cubit,
    CartItem item,
  ) async {
    final bool confirmed = await AppConfirmDialog.show(
      context,
      routeName: 'removeCartItemDialog',
      title: l10n.cartRemoveDialogTitle,
      message: l10n.cartRemoveDialogMessage(item.listing.name),
      confirmLabel: l10n.savedRemoveDialogConfirm,
      cancelLabel: l10n.cancel,
      confirmBackgroundColor: scheme.error,
      confirmForegroundColor: scheme.onError,
    );
    if (!confirmed || !context.mounted) return;
    await cubit.removeItem(item.id);
    if (!context.mounted) return;
    context.showSuccessToast(l10n.cartItemRemovedToast);
  }

  Future<void> _confirmClearCart(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    CartCubit cubit,
  ) async {
    final bool confirmed = await AppConfirmDialog.show(
      context,
      routeName: 'clearCartDialog',
      title: l10n.cartClearDialogTitle,
      message: l10n.cartClearDialogMessage,
      confirmLabel: l10n.wishlistClearDialogConfirm,
      cancelLabel: l10n.cancel,
      confirmBackgroundColor: scheme.error,
      confirmForegroundColor: scheme.onError,
    );
    if (!confirmed || !context.mounted) return;
    await cubit.clearCart();
    if (!context.mounted) return;
    context.showSuccessToast(l10n.cartClearedToast);
  }

  Widget _buildCartCard(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    CartCubit cubit,
    CartItem item,
  ) {
    return CartItemCard(
      item: item,
      heroTag: 'stay_hero_cart_${item.id}',
      onTap: () => _openStayDetail(context, item),
      onRemoveTap: () => _confirmRemoveItem(
        context,
        l10n,
        scheme,
        cubit,
        item,
      ),
      onRoomQtyChanged: (int qty) => cubit.updateRoomQty(item.id, qty),
    );
  }

  String _resolveSyncErrorMessage(
    AppLocalizations l10n,
    CartSyncErrorKey key,
  ) {
    return switch (key) {
      CartSyncErrorKey.permissionDenied => l10n.cartSyncErrorPermission,
      CartSyncErrorKey.offline => l10n.cartSyncErrorOffline,
      CartSyncErrorKey.unknown => l10n.cartSyncErrorGeneric,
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
    final TextStyle? pageHeadingStyle =
        (context.isCompact ? textTheme.headlineSmall : textTheme.headlineMedium)
            ?.copyWith(
      fontWeight: FontWeight.w700,
    );

    final CartCubit? activeCartCubit =
        cartCubit ?? _tryRead<CartCubit>(context);
    final SessionCubit? activeSessionCubit =
        sessionCubit ?? _tryRead<SessionCubit>(context);

    Widget buildBody(bool isGuest) {
      if (isGuest || activeCartCubit == null) {
        return Scaffold(
          appBar: _CartTopBar(
            title: l10n.cartTitle,
            titleStyle: pageHeadingStyle,
            horizontalPadding: horizontalPadding,
            backTooltip: l10n.detailGoBack,
          ),
          body: SafeArea(
            child: CartGuestView(
              onSignInTap: () => _openSignIn(context),
            ),
          ),
        );
      }

      return BlocBuilder<CartCubit, CartState>(
        bloc: activeCartCubit,
        builder: (BuildContext context, CartState state) {
          final CartSyncErrorKey? syncError = state.syncErrorKey;
          final bool showClear = !state.isLoading && state.items.isNotEmpty;

          return PopScope(
            canPop: ModalRoute.of(context)?.canPop ?? false,
            onPopInvokedWithResult: (bool didPop, Object? _) {
              if (didPop) return;
              if (GoRouter.maybeOf(context) != null) {
                context.appNavigator.go(AppRouteNames.explore);
              }
            },
            child: Scaffold(
              appBar: _CartTopBar(
                title: l10n.cartTitle,
                titleStyle: pageHeadingStyle,
                horizontalPadding: horizontalPadding,
                backTooltip: l10n.detailGoBack,
                clearAction: showClear
                    ? IconButton(
                        tooltip: l10n.cartClearAllTooltip,
                        constraints: const BoxConstraints.tightFor(
                          width: AppConstants.minTapTargetSize,
                          height: AppConstants.minTapTargetSize,
                        ),
                        iconSize: AppConstants.defaultIconSize * 1.5,
                        onPressed: () => _confirmClearCart(
                          context,
                          l10n,
                          scheme,
                          activeCartCubit,
                        ),
                        icon: Image.asset(
                          AppAssets.clearCartLogo,
                          width: AppConstants.defaultIconSize * 1.5,
                          height: AppConstants.defaultIconSize * 1.5,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.delete_sweep_outlined,
                            color: scheme.error,
                          ),
                        ),
                      )
                    : null,
              ),
              body: SafeArea(
                // Center within `detailMaxContentWidth` so tablet/desktop grids align
                // symmetrically with `CartBottomBar` edges.
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppConstants.detailMaxContentWidth,
                    ),
                    child: CustomScrollView(
                      slivers: <Widget>[
                        if (state.isOfflineCache || syncError != null)
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              AppConstants.itemSpacing,
                              horizontalPadding,
                              0,
                            ),
                            sliver: SliverList.list(
                              children: <Widget>[
                                if (state.isOfflineCache)
                                  const CartOfflineBanner(),
                                if (syncError != null) ...<Widget>[
                                  if (state.isOfflineCache)
                                    const SizedBox(
                                        height: AppConstants.itemSpacing),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.errorContainer,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        Icon(
                                          Icons.error_outline_rounded,
                                          size: 18,
                                          color: scheme.onErrorContainer,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            _resolveSyncErrorMessage(
                                                l10n, syncError),
                                            style:
                                                textTheme.bodySmall?.copyWith(
                                              color: scheme.onErrorContainer,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        if (state.isLoading && state.items.isEmpty)
                          SliverPadding(
                            padding: EdgeInsets.all(horizontalPadding),
                            sliver: SliverToBoxAdapter(
                              child: CartLoadingSkeleton(columns: columns),
                            ),
                          )
                        else if (state.items.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: CartEmptyView(
                              onExploreTap: () => context.appNavigator
                                  .go(AppRouteNames.explore),
                            ),
                          )
                        else if (columns <= 1)
                          SliverPadding(
                            padding: EdgeInsets.symmetric(
                              horizontal: horizontalPadding,
                              vertical: 12,
                            ),
                            sliver: SliverList.separated(
                              itemCount: state.items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (BuildContext context, int index) =>
                                  _buildCartCard(
                                context,
                                l10n,
                                scheme,
                                activeCartCubit,
                                state.items[index],
                              ),
                            ),
                          )
                        else
                          // Pair items into intrinsic-height rows (matching
                          // Stitch `items-start` grid) so tall 2-line titles or
                          // Hindi 1.3x fonts never clip or add dead blank space.
                          SliverPadding(
                            padding: EdgeInsets.all(horizontalPadding),
                            sliver: SliverList.separated(
                              itemCount:
                                  (state.items.length + columns - 1) ~/ columns,
                              separatorBuilder: (_, __) => const SizedBox(
                                  height: AppConstants.sectionSpacing),
                              itemBuilder:
                                  (BuildContext context, int rowIndex) {
                                final int start = rowIndex * columns;
                                return Row(
                                  key: ValueKey<String>(
                                    'cart_grid_row_${rowIndex}_cols_$columns',
                                  ),
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    for (int col = 0;
                                        col < columns;
                                        col++) ...<Widget>[
                                      if (col > 0)
                                        const SizedBox(
                                          width: AppConstants.sectionSpacing,
                                        ),
                                      Expanded(
                                        child: start + col < state.items.length
                                            ? _buildCartCard(
                                                context,
                                                l10n,
                                                scheme,
                                                activeCartCubit,
                                                state.items[start + col],
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ],
                                  ],
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              bottomNavigationBar: !state.isLoading && state.items.isNotEmpty
                  ? CartBottomBar(
                      items: state.items,
                      onCheckoutTap: () => context.appNavigator.push<void>(
                        AppRouteNames.cartCheckout,
                        payload: CheckoutArgs(
                          source: CheckoutSource.cart,
                          cartItems: state.items,
                        ),
                      ),
                    )
                  : null,
            ),
          );
        },
      );
    }

    if (activeSessionCubit == null) {
      return buildBody(true);
    }

    return BlocSelector<SessionCubit, SessionState, bool>(
      bloc: activeSessionCubit,
      selector: (SessionState state) => state.tier == AuthTier.guest,
      builder: (BuildContext context, bool isGuest) => buildBody(isGuest),
    );
  }
}

/// Top bar aligned to [AppConstants.detailMaxContentWidth] so the back button,
/// `"Cart"` heading, and clear-cart action align vertically with the card grid
/// and `CartBottomBar` on large tablet/desktop windows.
class _CartTopBar extends StatelessWidget implements PreferredSizeWidget {
  const _CartTopBar({
    required this.title,
    required this.titleStyle,
    required this.horizontalPadding,
    required this.backTooltip,
    this.clearAction,
  });

  final String title;
  final TextStyle? titleStyle;
  final double horizontalPadding;
  final String backTooltip;
  final Widget? clearAction;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool canPop = ModalRoute.of(context)?.canPop ?? false;
    final bool showBack = canPop || GoRouter.maybeOf(context) != null;

    return Material(
      color: scheme.surface,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.detailMaxContentWidth,
            ),
            child: SizedBox(
              height: kToolbarHeight,
              child: Padding(
                padding: EdgeInsets.only(
                  left: horizontalPadding,
                  right:
                      (horizontalPadding - 6.0).clamp(0.0, horizontalPadding),
                ),
                child: Row(
                  children: <Widget>[
                    if (showBack) ...<Widget>[
                      IconButton(
                        tooltip: backTooltip,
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
                      const SizedBox(width: AppConstants.itemSpacing),
                    ],
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle,
                      ),
                    ),
                    if (clearAction != null) clearAction!,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
