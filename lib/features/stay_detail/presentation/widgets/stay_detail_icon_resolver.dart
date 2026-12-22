import 'package:flutter/material.dart';

/// Maps Booking.com amenity and policy text into semantic Material icons.
abstract final class StayDetailIconResolver {
  static const List<(List<String>, IconData)> _amenityRules =
      <(List<String>, IconData)>[
    (<String>['parking'], Icons.local_parking_rounded),
    (<String>['pet'], Icons.pets_rounded),
    (<String>['pool', 'swim'], Icons.pool_rounded),
    (<String>['restaurant', 'dining'], Icons.restaurant_rounded),
    (<String>['spa', 'wellness'], Icons.spa_rounded),
    (<String>['air conditioning', 'a/c'], Icons.ac_unit_rounded),
    (<String>['beach'], Icons.beach_access_rounded),
    (<String>['wifi', 'wi-fi'], Icons.wifi_rounded),
    (<String>['fitness', 'gym'], Icons.fitness_center_rounded),
    (<String>['shuttle', 'airport'], Icons.airport_shuttle_rounded),
    (<String>['front desk', '24-hour'], Icons.support_agent_rounded),
    (<String>['room service'], Icons.room_service_rounded),
    (<String>['bar', 'lounge'], Icons.local_bar_rounded),
    (<String>['family'], Icons.family_restroom_rounded),
    (<String>['concierge'], Icons.room_service_outlined),
    (<String>['laundry'], Icons.local_laundry_service_rounded),
    (<String>['business'], Icons.business_center_rounded),
    (<String>['non-smoking', 'smoke'], Icons.smoke_free_rounded),
    (<String>['shower', 'bathroom'], Icons.shower_outlined),
    (<String>['view'], Icons.visibility_outlined),
  ];

  static const List<(List<String>, IconData)> _policyRules =
      <(List<String>, IconData)>[
    (<String>['cancel', 'refund', 'no-show'], Icons.event_available_outlined),
    (
      <String>['check-in', 'check-out', 'arrival', 'time', 'hours'],
      Icons.schedule_outlined,
    ),
    (
      <String>['photo id', 'identification', 'credit card', 'deposit'],
      Icons.badge_outlined,
    ),
  ];

  /// Returns a semantic [IconData] matching [raw] amenity text.
  static IconData amenityIcon(String raw) => _matchRule(
        raw,
        _amenityRules,
        fallback: Icons.check_circle_outline_rounded,
      );

  /// Returns a semantic [IconData] matching [raw] policy text.
  static IconData policyIcon(String raw) => _matchRule(
        raw,
        _policyRules,
        fallback: Icons.info_outline_rounded,
      );

  static IconData _matchRule(
    String raw,
    List<(List<String>, IconData)> rules, {
    required IconData fallback,
  }) {
    final String lower = raw.toLowerCase();
    for (final (List<String> keywords, IconData icon) in rules) {
      if (keywords.any(lower.contains)) return icon;
    }
    return fallback;
  }
}
