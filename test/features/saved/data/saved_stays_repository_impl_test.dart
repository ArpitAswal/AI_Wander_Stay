import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/core/storage/local_database_service.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/data/datasources/local_saved_stays_dao.dart';
import 'package:wanderstay/features/saved/data/repositories/saved_stays_repository_impl.dart';

void main() {
  late LocalDatabaseService dbService;
  late LocalSavedStaysDao dao;
  late SavedStaysRepositoryImpl repository;

  const StayListing sampleStay = StayListing(
    id: '4569282',
    name: 'Hyatt Place Mumbai',
    city: 'Mumbai',
    country: 'India',
    countryCode: 'in',
    coverPhotoUrl: 'https://cf.bstatic.com/sample.jpg',
    photoUrls: <String>['https://cf.bstatic.com/sample.jpg'],
    ratingOutOfFive: 4.3,
    rawReviewScore: 8.6,
    reviewScoreWord: 'Excellent',
    reviewCount: 808,
    nightlyPrice: 120.5,
    totalPrice: 361.5,
    currencyCode: 'USD',
    nights: 3,
    propertyClass: 4,
    category: StayCategory.hotels,
  );

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    dbService = LocalDatabaseService(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathResolver: () async => inMemoryDatabasePath,
    );
    await dbService.database;
    dao = LocalSavedStaysDao(dbService);
    repository = SavedStaysRepositoryImpl(dao);
  });

  tearDown(() async {
    await dao.dispose();
    await dbService.close();
  });

  group('SavedStaysRepositoryImpl + LocalSavedStaysDao', () {
    test('toggles bookmark on/off in SQLite and emits updated stream',
        () async {
      final List<List<StayListing>> snapshots = <List<StayListing>>[];
      final sub = repository.watchSavedStays().listen(snapshots.add);
      addTearDown(sub.cancel);

      await pumpEventQueue();
      expect(snapshots.last, isEmpty);

      final bool savedNow = await repository.toggleSaved(sampleStay);
      await pumpEventQueue();
      expect(savedNow, isTrue);
      expect(snapshots.last.map((StayListing s) => s.id), <String>['4569282']);

      final List<StayListing> persisted = await repository.getSavedStays();
      expect(persisted.single.name, 'Hyatt Place Mumbai');
      expect(persisted.single.ratingOutOfFive, 4.3);

      final bool stillSaved = await repository.toggleSaved(sampleStay);
      await pumpEventQueue();
      expect(stillSaved, isFalse);
      expect(snapshots.last, isEmpty);
    });
  });
}
