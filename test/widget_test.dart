import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wander_stay/core/di/app_dependencies.dart';
import 'package:wander_stay/core/di/app_scope.dart';
import 'package:wander_stay/core/services/device_location_service.dart';
import 'package:wander_stay/core/services/storage_service.dart';
import 'package:wander_stay/features/home/domain/entities/hotel_search_entity.dart';
import 'package:wander_stay/features/home/domain/repositories/hotel_search_repository.dart';
import 'package:wander_stay/main.dart';

import 'package:wander_stay/features/auth/domain/repositories/auth_repository.dart';
import 'package:wander_stay/features/home/domain/entities/hotel_destination_entity.dart';
import 'package:wander_stay/features/home/domain/repositories/hotel_destination_repository.dart';

import 'package:wander_stay/features/auth/domain/entities/app_user.dart';

class _MockAuthRepository implements AuthRepository {
  @override
  String? get currentUserEmail => null;
  @override
  String? get currentUserUid => null;
  @override
  Future<void> forceSignOut() async {}
  @override
  Future<void> signOut() async {}
  @override
  bool isEmailVerified() => false;
  @override
  Future<void> reloadUser() async {}
  @override
  Future<void> sendPasswordResetEmail(String email) async {}
  @override
  Future<void> sendEmailVerification() async {}
  @override
  Future<AppUser> signInWithApple() async => throw UnimplementedError();
  @override
  Future<AppUser> signInWithEmail(String email, String password) async =>
      throw UnimplementedError();
  @override
  Future<AppUser> signInWithGoogle() async => throw UnimplementedError();
  @override
  Future<AppUser> signUpWithEmail(String email, String password) async =>
      throw UnimplementedError();
  @override
  Future<bool> verifySessionValidity() async => false;
}

class _MockHomeRepository implements HomeHotelDestinationRepository {
  @override
  Future<HotelDestinationEntity> searchHotelDestinations({
    required String destinationQuery,
  }) async {
    return const HotelDestinationEntity(
      apiMessage: 'Success',
      apiStatus: true,
      apiTimestamp: 0,
      destinations: <HotelDestinationItemEntity>[],
    );
  }
}

class _MockHotelSearchRepository implements HotelSearchRepository {
  @override
  Future<BookingHotelEntity> searchHotels({
    required String destId,
    required String searchType,
    required String arrivalDate,
    required String departureDate,
    int adults = 1,
    String childrenAge = '0,17',
    int roomQty = 1,
    int pageNumber = 1,
    String units = 'metric',
    String temperatureUnit = 'c',
    String languageCode = 'en-us',
    String currencyCode = 'USD',
    String location = 'US',
    int? priceMin,
    int? priceMax,
  }) {
    // TODO: implement searchHotels
    throw UnimplementedError();
  }
}

void main() {
  testWidgets('App initialization smoke test', (WidgetTester tester) async {
    // Initialize mock values for SharedPreferences
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    // Create required service instances for the app scope.
    final localStorageService = LocalStorageService(prefs);

    // Use mock repositories so Firebase doesn't crash the test.
    final authRepository = _MockAuthRepository();
    final homeRepository = _MockHomeRepository();
    final deviceLocationService = DeviceLocationService();
    final hotelSearchRepository = _MockHotelSearchRepository();
    final dependencies = AppDependencies(
      localStorageService: localStorageService,
      authRepository: authRepository,
      homeRepository: homeRepository,
      deviceLocationService: deviceLocationService,
      hotelSearchRepository: hotelSearchRepository,
    );

    // Build the app and trigger a frame with the new composition root.
    await tester.pumpWidget(
      AppScope(
        dependencies: dependencies,
        initialTheme: ThemeMode.light,
        initialLang: 'en',
        child: const MyApp(),
      ),
    );
  });
}
