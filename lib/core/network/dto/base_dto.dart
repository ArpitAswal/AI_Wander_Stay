/// Base contract for Data Transfer Objects (network / Firestore payloads).
///
/// DTOs reside strictly in `data/` layers and implement [toJson] for outbound
/// serialization while providing defensive `fromJson` factory constructors.
abstract interface class BaseDto {
  /// Serializes this DTO into a JSON/Firestore-compatible map.
  Map<String, dynamic> toJson();
}
