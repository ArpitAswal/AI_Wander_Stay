import 'package:wanderstay/features/explore/domain/entities/stay_listing.dart';
import 'package:wanderstay/features/saved/data/datasources/local_saved_stays_dao.dart';
import 'package:wanderstay/features/saved/domain/repositories/saved_stays_repository.dart';

/// SQLite-backed implementation of [SavedStaysRepository] registered as a
/// non-singleton factory in `Injection`.
final class SavedStaysRepositoryImpl implements SavedStaysRepository {
  /// Creates a [SavedStaysRepositoryImpl].
  const SavedStaysRepositoryImpl(this._dao);

  final LocalSavedStaysDao _dao;

  @override
  Stream<List<StayListing>> watchSavedStays() => _dao.watchAll();

  @override
  Future<List<StayListing>> getSavedStays() => _dao.getAll();

  @override
  Future<bool> toggleSaved(StayListing listing) => _dao.toggle(listing);

  @override
  Future<void> clearSavedStays() => _dao.clearAll();
}
