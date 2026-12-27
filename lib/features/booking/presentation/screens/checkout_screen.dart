import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/di/injection.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/extensions/app_glass_theme.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/core/router/app_routes.dart';
import 'package:wanderstay/core/utils/price_formatter.dart';
import 'package:wanderstay/features/auth/presentation/viewmodels/session_cubit.dart';
import 'package:wanderstay/features/booking/domain/entities/checkout_models.dart';
import 'package:wanderstay/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:wanderstay/features/booking/presentation/bloc/checkout_event.dart';
import 'package:wanderstay/features/booking/presentation/bloc/checkout_state.dart';
import 'package:wanderstay/features/booking/presentation/widgets/checkout_price_breakdown.dart';
import 'package:wanderstay/features/booking/presentation/widgets/checkout_stay_summary_card.dart';
import 'package:wanderstay/features/cart/presentation/viewmodels/cart_cubit.dart';
import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';
import 'package:wanderstay/features/checkin_profile/presentation/screens/checkin_profile_form_screen.dart';
import 'package:wanderstay/features/checkin_profile/presentation/viewmodels/checkin_profile_cubit.dart';
import 'package:wanderstay/features/checkin_profile/presentation/viewmodels/checkin_profile_state.dart';
import 'package:wanderstay/features/checkin_profile/presentation/widgets/checkin_profile_card.dart';
import 'package:wanderstay/features/profile/presentation/viewmodels/user_profile_cubit.dart';
import 'package:wanderstay/features/stay_detail/domain/repositories/stay_detail_repository.dart';

/// Adaptive Checkout screen reached from Stay Detail (`/explore/listing/:id/checkout`)
/// or Cart (`/cart/checkout`).
///
/// Gates checkout behind at least one saved Check-in & Official ID profile:
/// - Before any profile exists, displays only the empty **Check-in Details**
///   card (`CheckinEmptyGateCard`) and keeps **Continue to payment** disabled.
/// - Once saved, displays the active **Check-in Details** card (with an
///   **Alternate** switcher when 2 profiles exist, and never an Edit button)
///   alongside stay summary cards and price breakdown.
class CheckoutScreen extends StatefulWidget {
  /// Creates a [CheckoutScreen].
  const CheckoutScreen({
    required this.source,
    this.stayId,
    this.arrivalDate,
    this.departureDate,
    this.adults = 1,
    this.roomQty = 1,
    this.args,
    this.checkoutBloc,
    this.checkinProfileCubit,
    super.key,
  });

  /// Originating screen (`detail` for 1 stay, `cart` for all cart stays).
  final CheckoutSource source;

  /// Target stay ID when [source] is [CheckoutSource.detail].
  final String? stayId;

  /// Arrival date parsed from route query parameters.
  final DateTime? arrivalDate;

  /// Departure date parsed from route query parameters.
  final DateTime? departureDate;

  /// Guest adults count parsed from route query parameters.
  final int adults;

  /// Room count parsed from route query parameters.
  final int roomQty;

  /// Optional in-memory args passed during direct in-app push.
  final CheckoutArgs? args;

  /// Optional explicit BLoC override for isolated widget tests.
  final CheckoutBloc? checkoutBloc;

  /// Optional explicit Check-in Profile cubit override for widget tests.
  final CheckinProfileCubit? checkinProfileCubit;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late final CheckoutBloc _bloc;
  late final bool _ownsBloc;

  @override
  void initState() {
    super.initState();
    final CheckoutBloc? injectedOverride = widget.checkoutBloc;
    if (injectedOverride != null) {
      _bloc = injectedOverride;
      _ownsBloc = false;
    } else {
      _bloc = CheckoutBloc(
        stayDetailRepository: Injection.getIt<StayDetailRepository>(),
        cartCubit: _tryRead<CartCubit>(context),
        sessionCubit: _tryRead<SessionCubit>(context),
        userProfileCubit: _tryRead<UserProfileCubit>(context),
      );
      _ownsBloc = true;
    }

    if (_bloc.state.status == CheckoutStatus.initial) {
      _bloc.add(
        CheckoutStarted(
          source: widget.source,
          stayId: widget.stayId,
          arrivalDate: widget.arrivalDate,
          departureDate: widget.departureDate,
          adults: widget.adults,
          roomQty: widget.roomQty,
          args: widget.args,
        ),
      );
    }
  }

  T? _tryRead<T extends StateStreamableSource<Object?>>(BuildContext context) {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _openAddCheckinForm(BuildContext context) async {
    context.unfocusKeyboard();
    await CheckinProfileFormScreen.showModal(
      context,
      checkinProfileCubit:
          widget.checkinProfileCubit ?? _tryRead<CheckinProfileCubit>(context),
    );
  }

  void _submitCheckout(CheckinProfile activeProfile) {
    context.unfocusKeyboard();
    _bloc.add(CheckoutSubmitted(checkinProfile: activeProfile));
  }

  void _handleBackNavigation() {
    context.unfocusKeyboard();
    if (context.appNavigator.canPop) {
      context.appNavigator.pop();
    } else {
      context.appNavigator.go(AppRouteNames.explore);
    }
  }

  @override
  void dispose() {
    if (_ownsBloc) {
      _bloc.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final double horizontalPadding = context.isCompactLayout
        ? AppConstants.sectionSpacing
        : AppConstants.pagePadding;
    final CheckinProfileCubit? checkinCubit =
        widget.checkinProfileCubit ?? _tryRead<CheckinProfileCubit>(context);

    return BlocProvider<CheckoutBloc>.value(
      value: _bloc,
      child: BlocConsumer<CheckoutBloc, CheckoutState>(
        listenWhen: (CheckoutState prev, CheckoutState next) =>
            prev.paymentLaunchSequence != next.paymentLaunchSequence,
        listener: (BuildContext context, CheckoutState state) {
          final CheckoutPaymentArgs? paymentArgs = state.pendingPaymentArgs;
          if (paymentArgs != null && state.paymentLaunchSequence > 0) {
            context.unfocusKeyboard();
            context.appNavigator.push<void>(
              AppRouteNames.bookingPayment,
              payload: paymentArgs,
            );
          }
        },
        builder: (BuildContext context, CheckoutState state) {
          if (checkinCubit == null) {
            return _buildScaffold(
              context: context,
              l10n: l10n,
              scheme: scheme,
              textTheme: textTheme,
              horizontalPadding: horizontalPadding,
              state: state,
              checkinCubit: null,
              checkinState: const CheckinProfileState(),
            );
          }

          return BlocBuilder<CheckinProfileCubit, CheckinProfileState>(
            bloc: checkinCubit,
            builder: (BuildContext context, CheckinProfileState checkinState) {
              return _buildScaffold(
                context: context,
                l10n: l10n,
                scheme: scheme,
                textTheme: textTheme,
                horizontalPadding: horizontalPadding,
                state: state,
                checkinCubit: checkinCubit,
                checkinState: checkinState,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildScaffold({
    required BuildContext context,
    required AppLocalizations l10n,
    required ColorScheme scheme,
    required TextTheme textTheme,
    required double horizontalPadding,
    required CheckoutState state,
    required CheckinProfileCubit? checkinCubit,
    required CheckinProfileState checkinState,
  }) {
    final CheckinProfile? activeProfile = checkinState.activeProfile;
    final bool isReady =
        state.status == CheckoutStatus.ready && state.stays.isNotEmpty;
    final bool showBottomBar = isReady && !checkinState.isLoading;

    return GestureDetector(
      onTap: () => context.unfocusKeyboard(),
      child: Scaffold(
        appBar: _CheckoutTopBar(
          title: l10n.checkoutTitle,
          titleStyle: (context.isCompact
                  ? textTheme.headlineSmall
                  : textTheme.headlineMedium)
              ?.copyWith(fontWeight: FontWeight.w700),
          horizontalPadding: horizontalPadding,
          backTooltip: l10n.detailGoBack,
          onBackPressed: _handleBackNavigation,
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.detailMaxContentWidth,
              ),
              child: _buildBody(
                context: context,
                l10n: l10n,
                scheme: scheme,
                textTheme: textTheme,
                state: state,
                checkinCubit: checkinCubit,
                checkinState: checkinState,
                horizontalPadding: horizontalPadding,
              ),
            ),
          ),
        ),
        bottomNavigationBar: showBottomBar
            ? _CheckoutBottomBar(
                stays: state.stays,
                onProceedTap: activeProfile == null
                    ? null
                    : () => _submitCheckout(activeProfile),
              )
            : null,
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required AppLocalizations l10n,
    required ColorScheme scheme,
    required TextTheme textTheme,
    required CheckoutState state,
    required CheckinProfileCubit? checkinCubit,
    required CheckinProfileState checkinState,
    required double horizontalPadding,
  }) {
    if (state.status == CheckoutStatus.loading ||
        state.status == CheckoutStatus.initial ||
        (state.status == CheckoutStatus.ready &&
            checkinState.isLoading &&
            checkinState.activeProfile == null)) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == CheckoutStatus.unavailable || state.stays.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(horizontalPadding),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.event_busy_outlined,
                  size: 48,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.checkoutUnavailableTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.checkoutUnavailableSubtitle,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                context.themedElevatedButton(
                  label: l10n.retry,
                  onPressed: () => _bloc.add(
                    CheckoutStarted(
                      source: widget.source,
                      stayId: widget.stayId,
                      arrivalDate: widget.arrivalDate,
                      departureDate: widget.departureDate,
                      adults: widget.adults,
                      roomQty: widget.roomQty,
                      args: widget.args,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // First-time booking gate: no saved Check-in Details yet -> show only the
    // empty Check-in Details card while keeping stays & price hidden until saved.
    // On tablet/larger viewports, center vertically at eye level; on compact
    // mobile viewports, keep top-aligned below the header.
    final CheckinProfile? activeProfile = checkinState.activeProfile;
    if (activeProfile == null) {
      final Widget gateCard = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: CheckinEmptyGateCard(
            onAddTap: () => _openAddCheckinForm(context),
          ),
        ),
      );

      if (context.isCompactLayout) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.all(horizontalPadding),
          child: gateCard,
        );
      }

      return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double minHeight =
              (constraints.maxHeight - horizontalPadding * 2)
                  .clamp(0.0, double.infinity);
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsets.all(horizontalPadding),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: minHeight),
              child: gateCard,
            ),
          );
        },
      );
    }

    final Widget bookingProfileCard = CheckinProfileCard(
      profile: activeProfile,
      showBadges: false,
      showAlternateButton: checkinState.canAlternate,
      onAlternateTap: checkinCubit == null
          ? null
          : () => checkinCubit.toggleAlternateProfile(),
    );

    final Widget priceSummaryCard = CheckoutPriceBreakdown(
      stays: state.stays,
      rateStatus: state.rateStatus,
    );

    // Compact / Short viewports (`< 600dp` or `height <= 550dp`) stack vertically;
    // Medium & wider tablets place Booking Profile + Price breakdown in a
    // top 2-pane row and Your stays below in a single horizontal scroll row.
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: EdgeInsets.all(horizontalPadding),
      child: context.isCompactLayout
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                bookingProfileCard,
                const SizedBox(height: AppConstants.sectionSpacing * 1.25),
                Text(
                  l10n.checkoutStaysSummaryTitle(state.stays.length),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _CheckoutStaysList(stays: state.stays),
                const SizedBox(height: AppConstants.sectionSpacing * 1.25),
                priceSummaryCard,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(child: bookingProfileCard),
                      const SizedBox(width: AppConstants.pagePadding),
                      Expanded(child: priceSummaryCard),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.pagePadding),
                Text(
                  l10n.checkoutStaysSummaryTitle(state.stays.length),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _CheckoutStaysList(stays: state.stays),
              ],
            ),
    );
  }
}

class _CheckoutStaysList extends StatelessWidget {
  const _CheckoutStaysList({
    required this.stays,
  });

  final List<CheckoutStaySummary> stays;

  @override
  Widget build(BuildContext context) {
    final bool isTablet = !context.isCompactLayout;

    if (stays.length <= 2) {
      final Widget column = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < stays.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 12),
            CheckoutStaySummaryCard(summary: stays[i]),
          ],
        ],
      );

      if (!isTablet) return column;
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: column,
        ),
      );
    }

    // Group into columns of 2 stacked stays scrolling horizontally together so
    // multiple cart stays stay compact and keep Price breakdown visible.
    final List<List<CheckoutStaySummary>> columns =
        <List<CheckoutStaySummary>>[];
    for (int i = 0; i < stays.length; i += 2) {
      final int end = (i + 2 <= stays.length) ? i + 2 : stays.length;
      columns.add(stays.sublist(i, end));
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double columnWidth = isTablet
            ? (constraints.maxWidth * 0.48).clamp(340.0, 480.0)
            : (constraints.maxWidth * 0.88).clamp(260.0, 480.0);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (int c = 0; c < columns.length; c++) ...<Widget>[
                if (c > 0) const SizedBox(width: 12),
                SizedBox(
                  width: columnWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (int r = 0; r < columns[c].length; r++) ...<Widget>[
                        if (r > 0) const SizedBox(height: 12),
                        CheckoutStaySummaryCard(summary: columns[c][r]),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CheckoutTopBar extends StatelessWidget implements PreferredSizeWidget {
  const _CheckoutTopBar({
    required this.title,
    required this.titleStyle,
    required this.horizontalPadding,
    required this.backTooltip,
    required this.onBackPressed,
  });

  final String title;
  final TextStyle? titleStyle;
  final double horizontalPadding;
  final String backTooltip;
  final VoidCallback onBackPressed;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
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
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      tooltip: backTooltip,
                      onPressed: onBackPressed,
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
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle,
                      ),
                    ),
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

class _CheckoutBottomBar extends StatelessWidget {
  const _CheckoutBottomBar({
    required this.stays,
    required this.onProceedTap,
  });

  final List<CheckoutStaySummary> stays;
  final VoidCallback? onProceedTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final AppGlassTheme glass = context.glassTheme;

    final ({double subtotal, double taxes, double grandTotal}) totals =
        CheckoutPriceBreakdown.computeTotals(context, stays);
    final String formattedGrandTotal =
        PriceFormatter.formatDisplayAmount(context, totals.grandTotal);
    final double horizontalPadding = context.isCompactLayout
        ? AppConstants.sectionSpacing
        : AppConstants.pagePadding;

    return Material(
      color: glass.glassElevatedSurface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.detailMaxContentWidth,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 12,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${l10n.checkoutTotalPayableLabel}: $formattedGrandTotal',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppConstants.sectionSpacing),
                    context.themedElevatedButton(
                      label: l10n.checkoutProceedToPayment,
                      onPressed: onProceedTap,
                    ),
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
