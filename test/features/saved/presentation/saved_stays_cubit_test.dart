import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderstay/core/enums/explore_enums.dart';
import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/domain/repositories/saved_stays_repository.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_cubit.dart';
import 'package:wanderstay/features/saved/presentation/viewmodels/saved_stays_state.dart';

class _MockSavedStaysRepository extends Mock implements SavedStaysRepository {}

void main() {
  late _MockSavedStaysRepository mockRepository;
  late StreamController<List<StayListing>> controller;

  const StayListing listingA = StayListing(
    id: '201',
    name: 'Villa Palm',
    city: 'Goa',
    country: 'India',
    countryCode: 'in',
    coverPhotoUrl: 'https://example.com/a.jpg',
    photoUrls: <String>['https://example.com/a.jpg'],
    ratingOutOfFive: 4.6,
    rawReviewScore: 9.2,
    reviewScoreWord: 'Wonderful',
    reviewCount: 85,
    nightlyPrice: 180,
    totalPrice: 540,
    currencyCode: 'USD',
    nights: 3,
    propertyClass: 5,
    category: StayCategory.villas,
  );

  setUpAll(() {
    registerFallbackValue(listingA);
  });

  setUp(() {
    mockRepository = _MockSavedStaysRepository();
    controller = StreamController<List<StayListing>>.broadcast();
    when(() => mockRepository.watchSavedStays())
        .thenAnswer((_) => controller.stream);
    when(() => mockRepository.toggleSaved(any())).thenAnswer((_) async => true);
    when(() => mockRepository.clearSavedStays()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await controller.close();
  });

  group('SavedStaysCubit', () {
    blocTest<SavedStaysCubit, SavedStaysState>(
      'emits updated savedIds and stops loading when watchSavedStays emits',
      build: () => SavedStaysCubit(mockRepository),
      act: (_) {
        controller.add(<StayListing>[listingA]);
        controller.add(const <StayListing>[]);
      },
      expect: () => <SavedStaysState>[
        const SavedStaysState(
          savedStays: <StayListing>[listingA],
          savedIds: <String>{'201'},
          isLoading: false,
        ),
        const SavedStaysState(
          savedStays: <StayListing>[],
          savedIds: <String>{},
          isLoading: false,
        ),
      ],
      verify: (_) {
        const SavedStaysState populated = SavedStaysState(
          savedStays: <StayListing>[listingA],
          savedIds: <String>{'201'},
          isLoading: false,
        );
        expect(populated.isSaved('201'), isTrue);
        expect(populated.isSaved('999'), isFalse);
      },
    );

    test('toggleSaved and clear delegate directly to repository', () async {
      final SavedStaysCubit cubit = SavedStaysCubit(mockRepository);
      final bool saved = await cubit.toggleSaved(listingA);
      await cubit.clear();

      expect(saved, isTrue);
      verify(() => mockRepository.toggleSaved(listingA)).called(1);
      verify(() => mockRepository.clearSavedStays()).called(1);
      await cubit.close();
    });

    blocTest<SavedStaysCubit, SavedStaysState>(
      'clears loading cleanly when saved-stays stream emits an error',
      build: () => SavedStaysCubit(mockRepository),
      act: (_) => controller.addError(Exception('sqlite read failure')),
      expect: () => <SavedStaysState>[
        const SavedStaysState(isLoading: false),
      ],
    );
  });
}
