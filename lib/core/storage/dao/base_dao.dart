/// Base marker contract for Data Access Objects (`data/` layer persistence).
///
/// DAOs encapsulate raw local or cloud storage operations (such as Firestore
/// document reads/writes or local cache queries) behind typed DTO contracts.
abstract interface class BaseDao {}
