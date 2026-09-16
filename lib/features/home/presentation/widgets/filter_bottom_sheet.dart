import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:wander_stay/core/extensions/inbuilt_widget_extension.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';
import 'package:wander_stay/features/home/domain/models/stay_filters_model.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/localization/app_locale.dart';

/// A modal bottom sheet that lets the user configure hotel search filters:
/// - Travel date range
/// - Number of adults (stepper)
/// - Number of rooms (stepper)
/// - Price-per-night range (slider, bounded by [localeConfig.priceSliderMax])
///
/// Returns a [StayFiltersModel] via [context.pop] when Apply is tapped,
/// or `null` (clear all) when Clear is tapped.
/// All local state is managed through [ValueNotifier]s — no setState anywhere.
class FilterBottomSheet extends StatefulWidget {
  final StayFiltersModel initialFilters;
  final LocaleApiConfig localeConfig;

  const FilterBottomSheet({
    super.key,
    required this.initialFilters,
    required this.localeConfig,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late final ValueNotifier<DateTimeRange?> _dateRangeNotifier;
  late final ValueNotifier<int> _adultsNotifier;
  late final ValueNotifier<int> _roomsNotifier;
  late final ValueNotifier<RangeValues> _priceRangeNotifier;

  static const int _adultsMin = 1;
  static const int _adultsMax = 10;
  static const int _roomsMin = 1;
  static const int _roomsMax = 10;

  @override
  void initState() {
    super.initState();
    final f = widget.initialFilters;
    final sliderMax = widget.localeConfig.priceSliderMax.toDouble();

    // Initialise date range notifier from existing filters.
    DateTimeRange? initialRange;
    if (f.arrivalDate != null && f.departureDate != null) {
      final arrival = DateTime.tryParse(f.arrivalDate!);
      final departure = DateTime.tryParse(f.departureDate!);
      if (arrival != null && departure != null) {
        initialRange = DateTimeRange(start: arrival, end: departure);
      }
    }
    _dateRangeNotifier = ValueNotifier<DateTimeRange?>(initialRange);
    _adultsNotifier = ValueNotifier<int>(f.adults);
    _roomsNotifier = ValueNotifier<int>(f.roomQty);
    _priceRangeNotifier = ValueNotifier<RangeValues>(
      RangeValues(
        (f.priceMin ?? 0).toDouble().clamp(0, sliderMax),
        (f.priceMax ?? sliderMax).toDouble().clamp(0, sliderMax),
      ),
    );
  }

  @override
  void dispose() {
    _dateRangeNotifier.dispose();
    _adultsNotifier.dispose();
    _roomsNotifier.dispose();
    _priceRangeNotifier.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _dateRangeNotifier.value,
      builder: (context, child) => Theme(
        data: Theme.of(
          context,
        ).copyWith(colorScheme: Theme.of(context).colorScheme),
        child: child!,
      ),
    );
    if (picked != null) {
      _dateRangeNotifier.value = picked;
    }
  }

  void _applyFilters() {
    final sliderMax = widget.localeConfig.priceSliderMax.toDouble();
    final formatter = DateFormat('yyyy-MM-dd');
    final dateRange = _dateRangeNotifier.value;
    final price = _priceRangeNotifier.value;

    // Only include price when the user has moved the slider from the extremes.
    final hasPriceFilter = price.start > 0 || price.end < sliderMax;

    context.pop(
      StayFiltersModel(
        adults: _adultsNotifier.value,
        roomQty: _roomsNotifier.value,
        arrivalDate: dateRange != null
            ? formatter.format(dateRange.start)
            : null,
        departureDate: dateRange != null
            ? formatter.format(dateRange.end)
            : null,
        priceMin: hasPriceFilter ? price.start.round() : null,
        priceMax: hasPriceFilter ? price.end.round() : null,
      ),
    );
  }

  void _clearFilters() {
    context.pop(StayFiltersModel.defaultFilters());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppDimens.paddingLarge,
        AppDimens.paddingSmall,
        AppDimens.paddingLarge,
        AppDimens.paddingSmall,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header Row ─────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocale.filterStays.getString(context),
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: _clearFilters,
                    child: Text(
                      AppLocale.reset.getString(context),
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.spacingSmall),

              // ── Date Picker ────────────────────────────────────────────
              Text(
                AppLocale.travelDates.getString(context),
                style: textTheme.labelLarge,
              ),
              const SizedBox(height: AppDimens.spacingSmall),
              ValueListenableBuilder<DateTimeRange?>(
                valueListenable: _dateRangeNotifier,
                builder: (context, dateRange, _) => _DateSelectorCard(
                  dateRange: dateRange,
                  onTap: () => _pickDateRange(context),
                ),
              ),
              const SizedBox(height: AppDimens.spacingSmall),

              // ── Guests & Rooms Section ─────────────────────────────────
              Text(
                AppLocale.guestsAndRooms.getString(context),
                style: textTheme.labelLarge,
              ),
              const SizedBox(height: AppDimens.spacingSmall),
              _StepperRow(
                label: AppLocale.numberOfAdults.getString(context),
                icon: Icons.person_outline_rounded,
                notifier: _adultsNotifier,
                min: _adultsMin,
                max: _adultsMax,
              ),
              const SizedBox(height: AppDimens.spacingSmall),
              _StepperRow(
                label: AppLocale.numberOfRooms.getString(context),
                icon: Icons.bed_outlined,
                notifier: _roomsNotifier,
                min: _roomsMin,
                max: _roomsMax,
              ),
              const SizedBox(height: AppDimens.spacingSmall),

              // ── Price Range ────────────────────────────────────────────
              ValueListenableBuilder<RangeValues>(
                valueListenable: _priceRangeNotifier,
                builder: (context, priceRange, _) => _PriceRangeSection(
                  priceRange: priceRange,
                  localeConfig: widget.localeConfig,
                  onChanged: (v) => _priceRangeNotifier.value = v,
                ),
              ),
              const SizedBox(height: AppDimens.spacingMedium),

              // ── Action Buttons ─────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      child: Text(
                        AppLocale.cancelLabel.getString(context),
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimens.spacingMedium),
                  Expanded(
                    flex: 1,
                    child: context.themedOutlinedButton(
                      label: AppLocale.apply.getString(context),
                      onPressed: _applyFilters,
                      background: colorScheme.primaryContainer,
                      foreground: colorScheme.tertiary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Private Subwidgets ──────────────────────────────────────────────────────

/// Renders the date selection card.
class _DateSelectorCard extends StatelessWidget {
  final DateTimeRange? dateRange;
  final VoidCallback onTap;

  const _DateSelectorCard({required this.dateRange, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: AppDimens.containerPadding,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainer,
          border: Border.all(color: colorScheme.outline),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_month_outlined,
              size: context.textTheme.titleLarge?.fontSize,
            ),
            const SizedBox(width: AppDimens.spacingHeader),
            Expanded(
              child: Text(
                dateRange != null
                    ? '${DateFormat('MMM d').format(dateRange!.start)} – ${DateFormat('MMM d').format(dateRange!.end)}'
                    : AppLocale.selectDates.getString(context),
                style: textTheme.labelMedium,
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colorScheme.onSurface),
          ],
        ),
      ),
    );
  }
}

/// A labelled row with decrement / value / increment controls.
class _StepperRow extends StatelessWidget {
  final String label;
  final IconData icon;
  final ValueNotifier<int> notifier;
  final int min;
  final int max;

  const _StepperRow({
    required this.label,
    required this.icon,
    required this.notifier,
    required this.min,
    required this.max,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ValueListenableBuilder<int>(
      valueListenable: notifier,
      builder: (context, value, _) {
        return Container(
          padding: AppDimens.containerPadding,
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainer,
            border: Border.all(color: colorScheme.outline),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8.0,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: textTheme.titleLarge?.fontSize),
                  const SizedBox(width: AppDimens.spacingHeader),
                  Text(label, style: textTheme.labelMedium),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _StepButton(
                    icon: Icons.remove_rounded,
                    enabled: value > min,
                    onTap: () => notifier.value = value - 1,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.spacingHeader,
                    ),
                    child: Text(
                      '$value',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _StepButton(
                    icon: Icons.add_rounded,
                    enabled: value < max,
                    onTap: () => notifier.value = value + 1,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A small circular icon button used inside [_StepperRow].
class _StepButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: enabled ? colorScheme.primaryContainer : colorScheme.onPrimary,
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSurface,
        ),
      ),
    );
  }
}

/// Price range slider with currency-aware label.
class _PriceRangeSection extends StatelessWidget {
  final RangeValues priceRange;
  final LocaleApiConfig localeConfig;
  final ValueChanged<RangeValues> onChanged;

  const _PriceRangeSection({
    required this.priceRange,
    required this.localeConfig,
    required this.onChanged,
  });

  String _formatPrice(double value) {
    final formatted = NumberFormat.compact().format(value.round());
    return '${localeConfig.currencySymbol}$formatted';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final sliderMax = localeConfig.priceSliderMax.toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 0,
            runSpacing: 0,
            runAlignment: WrapAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocale.priceRange.getString(context),
                    style: textTheme.labelLarge,
                  ),
                  Text(
                    " (${AppLocale.perNightIncTax.getString(context)}) ",
                    style: textTheme.labelSmall,
                  ),
                ],
              ),
              Text(
                priceRange.start == 0 && priceRange.end >= sliderMax
                    ? AppLocale.anyPrice.getString(context)
                    : '${_formatPrice(priceRange.start)} – ${_formatPrice(priceRange.end)}',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.primaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        RangeSlider(
          values: priceRange,
          min: 0,
          max: sliderMax,
          divisions:
              localeConfig.priceSliderMax ~/
              (localeConfig.priceSliderMax > 5000 ? 500 : 50),
          labels: RangeLabels(
            _formatPrice(priceRange.start),
            _formatPrice(priceRange.end),
          ),
          activeColor: colorScheme.primaryContainer,
          inactiveColor: colorScheme.outline,
          onChanged: onChanged,
          padding: EdgeInsets.symmetric(vertical: AppDimens.spacingHeader),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(_formatPrice(0), style: textTheme.bodyLarge),
            Text(_formatPrice(sliderMax), style: textTheme.bodyLarge),
          ],
        ),
      ],
    );
  }
}
