import 'package:wanderstay/core/error/firestore_exception.dart';
import 'package:wanderstay/features/saved/data/datasources/firestore_saved_stays_dao.dart';
import 'package:wanderstay/features/saved/data/datasources/local_saved_stays_dao.dart';
import 'package:wanderstay/features/saved/domain/entities/saved_stay.dart';
import 'package:wanderstay/features/saved/domain/repositories/saved_stays_repository.dart';

/// Repository coordinating local SQLite (`saved_stays`) with owner-scoped Cloud
/// Firestore (`users/{uid}/saved_stays/{stayId}`).
final class SavedStaysRepositoryImpl implements SavedStaysRepository {
  /// Creates a [SavedStaysRepositoryImpl].
  const SavedStaysRepositoryImpl(
    this._localDao, {
    FirestoreSavedStaysDao? remoteDao,
  }) : _remoteDao = remoteDao;

  final LocalSavedStaysDao _localDao;
  final FirestoreSavedStaysDao? _remoteDao;

  @override
  bool get supportsRemoteSync => _remoteDao != null;

  @override
  Stream<List<SavedStay>> watchSavedStays() => _localDao.watchAll();

  @override
  Future<List<SavedStay>> getSavedStays() => _localDao.getAll();

  @override
  Future<void> upsertLocal(SavedStay entry) => _localDao.upsert(entry);

  @override
  Future<void> removeLocal(String stayId) => _localDao.remove(stayId);

  @override
  Future<void> replaceLocalAll(List<SavedStay> entries) =>
      _localDao.replaceAll(entries);

  @override
  Future<void> clearSavedStays() => _localDao.clearAll();

  @override
  Stream<SavedSyncSnapshot> watchRemote(String uid) {
    final FirestoreSavedStaysDao? remoteDao = _remoteDao;
    if (remoteDao == null) {
      return const Stream<SavedSyncSnapshot>.empty();
    }
    return remoteDao.watchAll(uid);
  }

  @override
  Future<void> pushUpsert(String uid, SavedStay entry) async {
    final FirestoreSavedStaysDao? remoteDao = _remoteDao;
    if (remoteDao == null) return;
    await remoteDao.upsert(uid, entry);
  }

  @override
  Future<void> pushDelete(String uid, String stayId) async {
    final FirestoreSavedStaysDao? remoteDao = _remoteDao;
    if (remoteDao == null) return;
    await remoteDao.delete(uid, stayId);
  }

  @override
  Future<void> pushDeleteAll(String uid, List<String> stayIds) async {
    final FirestoreSavedStaysDao? remoteDao = _remoteDao;
    if (remoteDao == null || stayIds.isEmpty) return;
    await remoteDao.deleteAll(uid, stayIds);
  }

  @override
  Future<List<SavedStay>> mergeGuestAndRemote(String uid) async {
    final List<SavedStay> localEntries = await _localDao.getAll();
    final FirestoreSavedStaysDao? remoteDao = _remoteDao;
    if (remoteDao == null) {
      return localEntries;
    }

    List<SavedStay> remoteEntries;
    try {
      remoteEntries = await remoteDao.fetchAll(uid);
    } on FirestoreUnavailableException {
      // Offline on sign-in: keep guest rows locally so queued writes sync later.
      if (localEntries.isNotEmpty) {
        try {
          await remoteDao.upsertBatch(uid, localEntries);
        } catch (_) {}
      }
      rethrow;
    }

    final Map<String, SavedStay> mergedMap = <String, SavedStay>{};
    for (final SavedStay remote in remoteEntries) {
      mergedMap[remote.id] = remote;
    }

    final List<SavedStay> toPush = <SavedStay>[];
    for (final SavedStay local in localEntries) {
      final SavedStay? remote = mergedMap[local.id];
      if (remote == null) {
        mergedMap[local.id] = local;
        toPush.add(local);
      } else if (local.updatedAtMs > remote.updatedAtMs) {
        // Preserve remote savedAtMs so Firestore immutable-field rules pass.
        final SavedStay reconciled =
            local.copyWith(savedAtMs: remote.savedAtMs);
        mergedMap[local.id] = reconciled;
        toPush.add(reconciled);
      }
    }

    final List<SavedStay> merged = mergedMap.values.toList(growable: false)
      ..sort(
        (SavedStay a, SavedStay b) => b.savedAtMs.compareTo(a.savedAtMs),
      );

    await _localDao.replaceAll(merged);
    if (toPush.isNotEmpty) {
      await remoteDao.upsertBatch(uid, toPush);
    }
    return List<SavedStay>.unmodifiable(merged);
  }
}
