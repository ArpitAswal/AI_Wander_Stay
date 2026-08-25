import '../entities/hotel_destination_entity.dart';

/// Contract for stay discovery on the Home screen.
///
/// Keeping the interface in the domain layer makes the UI independent from the
/// actual provider, so we can swap APIs without rewriting presentation logic.
abstract class HomeHotelDestinationRepository {
  Future<HotelDestinationEntity> searchHotelDestinations({
    required String destinationQuery,
  });
}
