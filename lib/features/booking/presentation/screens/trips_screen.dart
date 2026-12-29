import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/enums/auth_enums.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/shared_widgets/app_network_image.dart';
import 'package:wanderstay/core/utils/date_range_formatter.dart';
import 'package:wanderstay/core/utils/price_formatter.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/booking/domain/entities/booking_record.dart';
import 'package:wanderstay/features/booking/presentation/viewmodels/trips_cubit.dart';
import 'package:wanderstay/features/booking/presentation/viewmodels/trips_state.dart';

/// Adaptive Trips screen opened from `Profile -> My trips` or Confirmation,
/// listing confirmed (and locally queued pending-sync) stay bookings.
class TripsScreen extends StatelessWidget {
  /// Creates a [TripsScreen].
  const TripsScreen({
    this.tripsCubit,
    super.key,
  });

  /// Optional override for isolated widget tests.
  final TripsCubit? tripsCubit;

  static const double _maxContentWidth = 960.0;

  T? _tryRead<T extends StateStreamableSource<Object?>>(BuildContext context) {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final sessionState = context.watch<SessionCubit>().state;
    final bool isGuest =
        sessionState.tier == AuthTier.guest || sessionState.user == null;
    final TripsCubit? effectiveCubit =
        tripsCubit ?? _tryRead<TripsCubit>(context);
    final double horizontalPadding = context.isCompactLayout
        ? AppConstants.sectionSpacing
        : AppConstants.pagePadding;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.detailGoBack,
          onPressed: () {
            if (context.appNavigator.canPop) {
              context.appNavigator.pop();
            } else {
              context.appNavigator.go(AppRouteNames.profile);
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          l10n.tripsTitle,
          style: (context.isCompact
                  ? textTheme.headlineSmall
                  : textTheme.headlineMedium)
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: isGuest
                ? _buildGuestView(context, l10n, scheme, textTheme)
                : (effectiveCubit == null
                    ? _buildEmptyView(context, l10n, scheme, textTheme)
                    : BlocBuilder<TripsCubit, TripsState>(
                        bloc: effectiveCubit,
                        builder: (BuildContext context, TripsState state) {
                          if (state.isLoading && state.bookings.isEmpty) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (state.bookings.isEmpty) {
                            return _buildEmptyView(
                              context,
                              l10n,
                              scheme,
                              textTheme,
                            );
                          }

                          final bool twoColumns = !context.isCompactLayout &&
                              state.bookings.length > 1;

                          return SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),
                            padding: EdgeInsets.all(horizontalPadding),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                if (state.hasPendingSync) ...<Widget>[
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: scheme.secondaryContainer,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        Icon(
                                          Icons.cloud_sync_outlined,
                                          size: 18,
                                          color: scheme.onSecondaryContainer,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            l10n.bookingPendingSyncSubtitle,
                                            style:
                                                textTheme.bodySmall?.copyWith(
                                              color:
                                                  scheme.onSecondaryContainer,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(
                                    height: AppConstants.sectionSpacing,
                                  ),
                                ],
                                if (twoColumns)
                                  LayoutBuilder(
                                    builder: (
                                      BuildContext context,
                                      BoxConstraints constraints,
                                    ) {
                                      const double gap = 16;
                                      final double itemWidth =
                                          (constraints.maxWidth - gap) / 2;
                                      return Wrap(
                                        spacing: gap,
                                        runSpacing: gap,
                                        children: <Widget>[
                                          for (final BookingRecord booking
                                              in state.bookings)
                                            SizedBox(
                                              width: itemWidth,
                                              child: _TripBookingCard(
                                                booking: booking,
                                              ),
                                            ),
                                        ],
                                      );
                                    },
                                  )
                                else
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      for (int i = 0;
                                          i < state.bookings.length;
                                          i++) ...<Widget>[
                                        if (i > 0) const SizedBox(height: 14),
                                        _TripBookingCard(
                                          booking: state.bookings[i],
                                        ),
                                      ],
                                    ],
                                  ),
                              ],
                            ),
                          );
                        },
                      )),
          ),
        ),
      ),
    );
  }

  Widget _buildGuestView(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.pagePadding),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(AppConstants.pagePadding),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppConstants.cardRadius),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.luggage_outlined,
                    size: 28,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.tripsGuestTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.tripsGuestSubtitle,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                context.themedElevatedButton(
                  label: l10n.cartGuestSignInCta,
                  onPressed: () {
                    context.appNavigator.push<void>(
                      AppRouteNames.auth,
                      queryParameters: const <String, dynamic>{
                        AppRoutes.fromQueryParam: AppRoutes.trips,
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyView(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
    TextTheme textTheme,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.pagePadding),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.luggage_outlined,
                size: 52,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.tripsEmptyTitle,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.tripsEmptySubtitle,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              context.themedElevatedButton(
                label: l10n.bookingExploreAction,
                onPressed: () => context.appNavigator.go(AppRouteNames.explore),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripBookingCard extends StatelessWidget {
  const _TripBookingCard({
    required this.booking,
  });

  final BookingRecord booking;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final String dateRange = DateRangeFormatter.format(
      context,
      l10n,
      arrivalDate: booking.arrivalDate,
      departureDate: booking.departureDate,
    );
    final String location = <String>[
      if (booking.city.trim().isNotEmpty) booking.city.trim(),
      if (booking.country.trim().isNotEmpty) booking.country.trim(),
    ].join(', ');
    final String formattedPrice = PriceFormatter.formatPrice(
      context,
      amount: booking.totalAmount,
      sourceCurrency: booking.currencyCode,
    );
    final bool pending = booking.isPendingSync;

    return Container(
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: pending
                        ? scheme.secondaryContainer
                        : scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        pending
                            ? Icons.cloud_sync_outlined
                            : Icons.check_circle_outline_rounded,
                        size: 14,
                        color: pending
                            ? scheme.onSecondaryContainer
                            : scheme.primary,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          pending
                              ? l10n.tripsStatusPendingSync
                              : l10n.tripsStatusConfirmed,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: pending
                                ? scheme.onSecondaryContainer
                                : scheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formattedPrice,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: AppNetworkImage(
                  url: booking.coverPhotoUrl,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorIconSize: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      booking.stayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (location.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      l10n.cartDateWithNights(dateRange, booking.nights),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${l10n.detailRoomCountBadge(booking.roomQty)} · ${l10n.detailMaxGuests(booking.adults)}'
            '${booking.roomName.trim().isNotEmpty ? ' · ${booking.roomName.trim()}' : ''}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (booking.guestName.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              '${booking.guestName}${booking.govtIdMasked.isNotEmpty ? ' · ${booking.govtIdMasked}' : ''}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          if (booking.policyText.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              booking.policyText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
