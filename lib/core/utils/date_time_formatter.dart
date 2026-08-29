/// Utility class for formatting date, time, and timezone information across WanderStay.
class DateTimeFormatter {
  /// Private constructor to prevent instantiation.
  DateTimeFormatter._();

  /// Converts a 24-hour time string (e.g. "14:00", "00:00", "09:30")
  /// into a clean 12-hour format with AM/PM (e.g. "2:00 PM", "12:00 AM", "9:30 AM").
  static String formatTo12Hour(String? time24) {
    if (time24 == null || time24.trim().isEmpty) return '';
    final cleaned = time24.trim();
    final parts = cleaned.split(':');
    if (parts.length < 2) return cleaned;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return cleaned;

    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final minuteStr = minute.toString().padLeft(2, '0');

    return '$hour12:$minuteStr $period';
  }

  /// Maps an ISO 3166-1 alpha-2 country code (case-insensitive) to its primary
  /// standard timezone abbreviation (e.g., "IN" -> "IST", "US" -> "EST", "AE" -> "GST").
  static String getTimeZoneAbbreviation(String? countryCode) {
    if (countryCode == null || countryCode.trim().isEmpty) return 'UTC';
    final code = countryCode.trim().toUpperCase();

    const countryToTimeZone = <String, String>{
      'IN': 'IST', // India Standard Time (UTC+5:30)
      'AE': 'GST', // Gulf Standard Time (UTC+4)
      'US': 'EST', // Eastern Standard Time (UTC-5)
      'GB': 'GMT', // Greenwich Mean Time (UTC+0)
      'UK': 'GMT',
      'FR': 'CET', // Central European Time (UTC+1)
      'DE': 'CET', // Germany
      'IT': 'CET', // Italy
      'ES': 'CET', // Spain
      'NL': 'CET', // Netherlands
      'CH': 'CET', // Switzerland
      'AT': 'CET', // Austria
      'BE': 'CET', // Belgium
      'SE': 'CET', // Sweden
      'NO': 'CET', // Norway
      'DK': 'CET', // Denmark
      'PT': 'WET', // Western European Time (UTC+0)
      'GR': 'EET', // Eastern European Time (UTC+2)
      'FI': 'EET', // Finland
      'JP': 'JST', // Japan Standard Time (UTC+9)
      'CN': 'CST', // China Standard Time (UTC+8)
      'SG': 'SGT', // Singapore Time (UTC+8)
      'MY': 'MYT', // Malaysia Time (UTC+8)
      'TH': 'ICT', // Indochina Time (UTC+7)
      'ID': 'WIB', // Western Indonesia Time (UTC+7)
      'VN': 'ICT', // Vietnam (UTC+7)
      'PH': 'PHT', // Philippine Time (UTC+8)
      'KR': 'KST', // Korea Standard Time (UTC+9)
      'AU': 'AEST', // Australian Eastern Standard Time (UTC+10)
      'NZ': 'NZST', // New Zealand Standard Time (UTC+12)
      'CA': 'EST', // Canada
      'MX': 'CST', // Mexico (Central Standard Time)
      'BR': 'BRT', // Brasilia Time (UTC-3)
      'SA': 'AST', // Arabia Standard Time (UTC+3)
      'QA': 'AST', // Qatar
      'KW': 'AST', // Kuwait
      'BH': 'AST', // Bahrain
      'OM': 'GST', // Oman (UTC+4)
      'EG': 'EET', // Egypt (UTC+2)
      'ZA': 'SAST', // South Africa Standard Time (UTC+2)
      'TR': 'TRT', // Turkey Time (UTC+3)
      'RU': 'MSK', // Moscow Time (UTC+3)
      'LK': 'IST', // Sri Lanka Standard Time (UTC+5:30)
      'NP': 'NPT', // Nepal Time (UTC+5:45)
      'BD': 'BST', // Bangladesh Standard Time (UTC+6)
      'PK': 'PKT', // Pakistan Standard Time (UTC+5)
      'MV': 'MVT', // Maldives Time (UTC+5)
    };

    return countryToTimeZone[code] ?? 'UTC';
  }

  /// Formats check-in or check-out timing with 12-hour AM/PM format,
  /// timezone abbreviation, and optional date.
  ///
  /// Example:
  /// - fromTime: "14:00", untilTime: "00:00", countryCode: "IN" -> "2:00 PM - 12:00 AM IST"
  /// - fromTime: "", untilTime: "11:00", countryCode: "FR" -> "11:00 AM CET"
  static String formatStayTiming({
    required String? fromTime,
    required String? untilTime,
    required String? countryCode,
    String? date,
  }) {
    final from12 = formatTo12Hour(fromTime);
    final until12 = formatTo12Hour(untilTime);
    final tz = getTimeZoneAbbreviation(countryCode);

    final String timeRange;
    if (from12.isNotEmpty && until12.isNotEmpty && from12 != until12) {
      timeRange = '$from12 - $until12 $tz';
    } else if (from12.isNotEmpty) {
      timeRange = '$from12 $tz';
    } else if (until12.isNotEmpty) {
      timeRange = '$until12 $tz';
    } else {
      timeRange = '';
    }

    if (date != null && date.trim().isNotEmpty) {
      if (timeRange.isNotEmpty) {
        return '$date • $timeRange';
      }
      return date;
    }

    return timeRange;
  }
}
