import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/localization/app_locale.dart';

class FilterBottomSheet extends StatefulWidget {
  final String destId;
  final String searchType;
  final String? initialArrivalDate;
  final String? initialDepartureDate;

  const FilterBottomSheet({
    super.key,
    required this.destId,
    required this.searchType,
    this.initialArrivalDate,
    this.initialDepartureDate,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late final ValueNotifier<DateTimeRange?> _dateRangeNotifier;

  @override
  void initState() {
    super.initState();
    DateTimeRange? initialRange;
    if (widget.initialArrivalDate != null &&
        widget.initialDepartureDate != null) {
      final arrival = DateTime.tryParse(widget.initialArrivalDate!);
      final departure = DateTime.tryParse(widget.initialDepartureDate!);
      if (arrival != null && departure != null) {
        initialRange = DateTimeRange(start: arrival, end: departure);
      }
    }
    _dateRangeNotifier = ValueNotifier<DateTimeRange?>(initialRange);
  }

  @override
  void dispose() {
    _dateRangeNotifier.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _dateRangeNotifier.value,
      builder: (context, child) {
        return Theme(
          data: Theme.of(
            context,
          ).copyWith(colorScheme: Theme.of(context).colorScheme),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _dateRangeNotifier.value = picked;
    }
  }

  void _applyFilters() {
    String? formattedArrival;
    String? formattedDeparture;

    final currentRange = _dateRangeNotifier.value;
    if (currentRange != null) {
      final formatter = DateFormat('yyyy-MM-dd');
      formattedArrival = formatter.format(currentRange.start);
      formattedDeparture = formatter.format(currentRange.end);
    }

    context.pop({'arrival': formattedArrival, 'departure': formattedDeparture});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingLarge),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocale.filterStays.getString(context),
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.initialArrivalDate != null ||
                    widget.initialDepartureDate != null)
                  TextButton(
                    onPressed: () {
                      context.pop({'clear': true});
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: colorScheme.error,
                    ),
                    child: Text(AppLocale.clear.getString(context)),
                  ),
              ],
            ),
            const SizedBox(height: AppDimens.spacingSmall),
            Text(
              AppLocale.selectDatesDescription.getString(context),
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.secondary,
              ),
            ),
            const SizedBox(height: AppDimens.spacingMedium),

            // Date Selector using ValueListenableBuilder instead of setState
            ValueListenableBuilder<DateTimeRange?>(
              valueListenable: _dateRangeNotifier,
              builder: (context, dateRange, child) {
                return _DateSelectorCard(
                  dateRange: dateRange,
                  onTap: () => _pickDateRange(context),
                );
              },
            ),

            const SizedBox(height: AppDimens.spacingMedium),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(AppLocale.cancelLabel.getString(context)),
                  ),
                ),
                const SizedBox(width: AppDimens.spacingMedium),
                Expanded(
                  child: FilledButton(
                    onPressed: _applyFilters,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(AppLocale.apply.getString(context)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A private stateless widget to render the date selection card,
/// reducing the complexity of the main build method.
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
        padding: const EdgeInsets.all(AppDimens.paddingMedium),
        decoration: BoxDecoration(
          border: Border.all(color: colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_month,
              size: context.textTheme.headlineMedium?.fontSize,
            ),
            const SizedBox(width: AppDimens.spacingMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocale.travelDates.getString(context),
                    style: textTheme.labelMedium?.copyWith(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateRange != null
                        ? '${DateFormat('MMM d').format(dateRange!.start)} - ${DateFormat('MMM d').format(dateRange!.end)}'
                        : AppLocale.selectDates.getString(context),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
