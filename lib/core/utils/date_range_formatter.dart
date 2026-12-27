import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wanderstay/core/localization/app_localization.dart';

/// Shared formatter converting ISO `YYYY-MM-DD` trip dates into localized
/// human-readable strings (e.g., `"25 to 28 Dec, 2026"` or
/// `"25 Dec 2026 to 2 Jan 2027"`).
abstract final class DateRangeFormatter {
  /// Formats [arrivalDate] and [departureDate] using the active locale.
  static String format(
    BuildContext context,
    AppLocalizations l10n, {
    required String arrivalDate,
    required String departureDate,
  }) {
    final DateTime? start = DateTime.tryParse(arrivalDate);
    final DateTime? end = DateTime.tryParse(departureDate);
    if (start == null || end == null) {
      return '$arrivalDate – $departureDate';
    }

    final String locale = Localizations.localeOf(context).toLanguageTag();
    final DateFormat monthFormat = DateFormat('MMM', locale);
    final String startMonth = monthFormat.format(start);
    final String endMonth = monthFormat.format(end);

    if (start.year == end.year && start.month == end.month) {
      return l10n.cartDateRangeSameMonth(
        start.day,
        end.day,
        startMonth,
        start.year,
      );
    }

    return l10n.cartDateRangeCrossMonth(
      start.day,
      startMonth,
      start.year,
      end.day,
      endMonth,
      end.year,
    );
  }
}
