import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_button_extensions.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/explore/domain/entities/explore_search_models.dart';

/// Centered modal bottom sheet (`maxWidth: AppConstants.filterSheetMaxWidth`)
/// anchored flush to the bottom, containing:
/// - Arrival & departure date picker button (without night count)
/// - Rooms (`room_qty`, optional, default `1`)
/// - Adults (`adults`, optional, default `1`)
/// - Budget range (`RangeSlider` from `getFilter`)
class ExploreSearchFilterSheet extends StatefulWidget {
  /// Creates an [ExploreSearchFilterSheet].
  const ExploreSearchFilterSheet({
    required this.meta,
    required this.initialFilters,
    required this.initialArrivalDate,
    required this.initialDepartureDate,
    required this.onApply,
    required this.onReset,
    super.key,
  });

  final ExploreSearchFiltersMeta meta;
  final ExploreSearchFilters initialFilters;
  final DateTime initialArrivalDate;
  final DateTime initialDepartureDate;
  final void Function(
    ExploreSearchFilters filters,
    DateTime arrivalDate,
    DateTime departureDate,
  ) onApply;
  final VoidCallback onReset;

  @override
  State<ExploreSearchFilterSheet> createState() =>
      _ExploreSearchFilterSheetState();
}

class _ExploreSearchFilterSheetState extends State<ExploreSearchFilterSheet> {
  late DateTime _arrivalDate;
  late DateTime _departureDate;
  late int _roomQty;
  late int _adults;
  late RangeValues _priceRange;
  late bool _priceDirty;

  @override
  void initState() {
    super.initState();
    _arrivalDate = widget.initialArrivalDate;
    _departureDate = widget.initialDepartureDate;
    _roomQty = widget.initialFilters.roomQty;
    _adults = widget.initialFilters.adults;
    final double minBound = widget.meta.minPrice;
    final double maxBound =
        widget.meta.maxPrice > minBound ? widget.meta.maxPrice : minBound + 100;
    final double start =
        (widget.initialFilters.minPrice ?? minBound).clamp(minBound, maxBound);
    final double end =
        (widget.initialFilters.maxPrice ?? maxBound).clamp(start, maxBound);
    _priceRange = RangeValues(start, end);
    _priceDirty = widget.initialFilters.minPrice != null ||
        widget.initialFilters.maxPrice != null;
  }

  String _formatPrice(BuildContext context, double value) {
    final String locale = Localizations.localeOf(context).languageCode;
    final String code = widget.meta.currencyCode;
    try {
      return NumberFormat.simpleCurrency(
        locale: code == 'INR' ? '${locale}_IN' : locale,
        name: code,
        decimalDigits: 0,
      ).format(value.round());
    } catch (_) {
      return '$code ${value.round()}';
    }
  }

  Future<void> _pickDates(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(
        start: _arrivalDate,
        end: _departureDate,
      ),
    );
    if (picked == null || !mounted) return;
    final DateTime start =
        DateTime(picked.start.year, picked.start.month, picked.start.day);
    final DateTime rawEnd =
        DateTime(picked.end.year, picked.end.month, picked.end.day);
    setState(() {
      _arrivalDate = start;
      _departureDate =
          rawEnd.isAfter(start) ? rawEnd : start.add(const Duration(days: 1));
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalization.of(context);
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    final String locale = Localizations.localeOf(context).languageCode;
    final DateFormat fmt = DateFormat.MMMd(locale);
    final String dateRangeLabel =
        '${fmt.format(_arrivalDate)} – ${fmt.format(_departureDate)}';

    final double minBound = widget.meta.minPrice;
    final double maxBound =
        widget.meta.maxPrice > minBound ? widget.meta.maxPrice : minBound + 100;

    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppConstants.filterSheetMaxWidth,
        ),
        child: Material(
          color: scheme.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppConstants.bottomSheetRadius),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.all(AppConstants.pagePadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          l10n.searchFilterSheetTitle,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.sectionSpacing),
                  // Required arrival & departure date picker button (without night count).
                  Text(
                    l10n.searchFilterDatesLabel,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppConstants.itemSpacing),
                  OutlinedButton.icon(
                    onPressed: () => _pickDates(context),
                    icon: const Icon(Icons.calendar_today_rounded, size: 18),
                    label: Text(dateRangeLabel),
                    style: OutlinedButton.styleFrom(
                      alignment: AlignmentDirectional.centerStart,
                      minimumSize: const Size.fromHeight(
                        AppConstants.buttonHeight,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.inputRadius,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.sectionSpacing),
                  // Optional Rooms stepper (`room_qty`, defaults to 1).
                  _CounterRow(
                    title: l10n.searchFilterRoomsLabel,
                    subtitle: l10n.searchFilterRoomsCount(_roomQty),
                    value: _roomQty,
                    min: 1,
                    max: 8,
                    onChanged: (int v) => setState(() => _roomQty = v),
                  ),
                  const SizedBox(height: AppConstants.sectionSpacing),
                  // Optional Adults stepper (`adults`, defaults to 1).
                  _CounterRow(
                    title: l10n.searchFilterAdultsLabel,
                    subtitle: l10n.searchFilterAdultsCount(_adults),
                    value: _adults,
                    min: 1,
                    max: 16,
                    onChanged: (int v) => setState(() => _adults = v),
                  ),
                  const SizedBox(height: AppConstants.sectionSpacing),
                  Text(
                    l10n.searchFilterPriceLabel,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatPrice(context, _priceRange.start)} – ${_formatPrice(context, _priceRange.end)}',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  RangeSlider(
                    values: _priceRange,
                    min: minBound,
                    max: maxBound,
                    onChanged: (RangeValues next) {
                      setState(() {
                        _priceRange = next;
                        _priceDirty =
                            next.start > minBound || next.end < maxBound;
                      });
                    },
                  ),
                  const SizedBox(height: AppConstants.sectionSpacing),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: context.themedOutlinedButton(
                          label: l10n.searchFilterReset,
                          onPressed: () {
                            widget.onReset();
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: context.themedElevatedButton(
                          label: l10n.searchFilterApply,
                          onPressed: () {
                            widget.onApply(
                              ExploreSearchFilters(
                                roomQty: _roomQty,
                                adults: _adults,
                                minPrice:
                                    _priceDirty ? _priceRange.start : null,
                                maxPrice: _priceDirty ? _priceRange.end : null,
                              ),
                              _arrivalDate,
                              _departureDate,
                            );
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CounterRow extends StatelessWidget {
  const _CounterRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton.outlined(
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_rounded),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            '$value',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        IconButton.outlined(
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}
