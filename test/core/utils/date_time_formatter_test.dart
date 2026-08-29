import 'package:flutter_test/flutter_test.dart';
import 'package:wander_stay/core/utils/date_time_formatter.dart';

void main() {
  group('DateTimeFormatter', () {
    group('formatTo12Hour', () {
      test('converts afternoon/evening 24-hour time to PM', () {
        expect(DateTimeFormatter.formatTo12Hour('14:00'), '2:00 PM');
        expect(DateTimeFormatter.formatTo12Hour('23:45'), '11:45 PM');
        expect(DateTimeFormatter.formatTo12Hour('12:00'), '12:00 PM');
      });

      test('converts morning/midnight 24-hour time to AM', () {
        expect(DateTimeFormatter.formatTo12Hour('00:00'), '12:00 AM');
        expect(DateTimeFormatter.formatTo12Hour('06:30'), '6:30 AM');
        expect(DateTimeFormatter.formatTo12Hour('11:59'), '11:59 AM');
      });

      test('handles invalid or empty strings gracefully', () {
        expect(DateTimeFormatter.formatTo12Hour(''), '');
        expect(DateTimeFormatter.formatTo12Hour(null), '');
        expect(DateTimeFormatter.formatTo12Hour('invalid'), 'invalid');
      });
    });

    group('getTimeZoneAbbreviation', () {
      test('maps ISO country codes to appropriate timezone abbreviations', () {
        expect(DateTimeFormatter.getTimeZoneAbbreviation('in'), 'IST');
        expect(DateTimeFormatter.getTimeZoneAbbreviation('IN'), 'IST');
        expect(DateTimeFormatter.getTimeZoneAbbreviation('ae'), 'GST');
        expect(DateTimeFormatter.getTimeZoneAbbreviation('gb'), 'GMT');
        expect(DateTimeFormatter.getTimeZoneAbbreviation('fr'), 'CET');
        expect(DateTimeFormatter.getTimeZoneAbbreviation('jp'), 'JST');
        expect(DateTimeFormatter.getTimeZoneAbbreviation('us'), 'EST');
        expect(DateTimeFormatter.getTimeZoneAbbreviation('au'), 'AEST');
      });

      test('returns UTC for unknown or empty country codes', () {
        expect(DateTimeFormatter.getTimeZoneAbbreviation(''), 'UTC');
        expect(DateTimeFormatter.getTimeZoneAbbreviation(null), 'UTC');
        expect(DateTimeFormatter.getTimeZoneAbbreviation('XX'), 'UTC');
      });
    });

    group('formatStayTiming', () {
      test('formats from and until timing range with timezone', () {
        final result = DateTimeFormatter.formatStayTiming(
          fromTime: '14:00',
          untilTime: '00:00',
          countryCode: 'IN',
        );
        expect(result, '2:00 PM - 12:00 AM IST');
      });

      test('formats single timing when only untilTime is present', () {
        final result = DateTimeFormatter.formatStayTiming(
          fromTime: '',
          untilTime: '11:00',
          countryCode: 'FR',
        );
        expect(result, '11:00 AM CET');
      });

      test('includes date when provided', () {
        final result = DateTimeFormatter.formatStayTiming(
          fromTime: '15:00',
          untilTime: '11:00',
          countryCode: 'AE',
          date: '2026-08-30',
        );
        expect(result, '2026-08-30 • 3:00 PM - 11:00 AM GST');
      });
    });
  });
}
