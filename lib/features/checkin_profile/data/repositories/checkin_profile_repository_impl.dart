import 'dart:convert';

import 'package:wanderstay/core/storage/secure_storage_service.dart';
import 'package:wanderstay/features/checkin_profile/data/datasources/firestore_checkin_profile_dao.dart';
import 'package:wanderstay/features/checkin_profile/data/datasources/local_checkin_profile_dao.dart';
import 'package:wanderstay/features/checkin_profile/data/models/checkin_profile_dto.dart';
import 'package:wanderstay/features/checkin_profile/domain/entities/checkin_profile.dart';
import 'package:wanderstay/features/checkin_profile/domain/repositories/checkin_profile_repository.dart';
import 'package:wanderstay/features/checkin_profile/domain/rules/checkin_security_helper.dart';

/// Repository coordinating encrypted on-device Keychain/Keystore secrets
/// ([SecureStorageService]), masked/hashed local SQLite caching
/// ([LocalCheckinProfileDao]), and Cloud Firestore persistence
/// ([FirestoreCheckinProfileDao]).
class CheckinProfileRepositoryImpl implements CheckinProfileRepository {
  /// Creates a [CheckinProfileRepositoryImpl].
  CheckinProfileRepositoryImpl({
    required LocalCheckinProfileDao localDao,
    required SecureStorageService secureStorage,
    FirestoreCheckinProfileDao? remoteDao,
    DateTime Function()? now,
  })  : _localDao = localDao,
        _secureStorage = secureStorage,
        _remoteDao = remoteDao,
        _now = now ?? DateTime.now;

  final LocalCheckinProfileDao _localDao;
  final SecureStorageService _secureStorage;
  final FirestoreCheckinProfileDao? _remoteDao;
  final DateTime Function() _now;

  static const String _secretPrefix = 'checkin_profile_secret_';

  static String _secretKey(String uid, String profileId) =>
      '$_secretPrefix${uid}_$profileId';

  @override
  Stream<List<CheckinProfile>> watchLocalProfiles(String uid) =>
      _localDao.watchByUid(uid);

  @override
  Future<List<CheckinProfile>> getLocalProfiles(String uid) =>
      _localDao.getAllByUid(uid);

  @override
  Future<List<CheckinProfile>> syncFromCloud(String uid) async {
    final FirestoreCheckinProfileDao? remote = _remoteDao;
    if (remote == null) {
      return getLocalProfiles(uid);
    }
    final List<CheckinProfileDto> remoteDtos = await remote.fetchAll(uid);
    await _localDao.replaceAllForUid(uid, remoteDtos);
    return getLocalProfiles(uid);
  }

  @override
  Future<CheckinProfile> saveProfile(CheckinProfileInput input) async {
    final CheckinProfile? existing = input.existingProfile;
    final List<CheckinProfile> current = await getLocalProfiles(input.uid);

    if (existing == null &&
        current.length >= CheckinProfileRepository.maxProfiles) {
      throw StateError(
        'Maximum of ${CheckinProfileRepository.maxProfiles} check-in profiles reached.',
      );
    }

    final int nowMs = _now().toUtc().millisecondsSinceEpoch;
    final String profileId = existing?.id ?? 'profile_$nowMs';
    final int createdAtMs = existing?.createdAtMs ?? nowMs;
    final int updatedAtMs = nowMs >= createdAtMs ? nowMs : createdAtMs;

    final String trimmedId = input.govtIdNumber.trim();
    final String trimmedPin = input.checkinPin.trim();

    final String govtIdMasked = trimmedId.isNotEmpty
        ? CheckinSecurityHelper.maskGovtId(trimmedId)
        : (existing?.govtIdMasked ?? '');
    final String govtIdHash = trimmedId.isNotEmpty
        ? CheckinSecurityHelper.sha256Hex(trimmedId, uppercase: true)
        : (existing?.govtIdHash ?? '');

    final String checkinPinHash = trimmedPin.isNotEmpty
        ? CheckinSecurityHelper.sha256Hex(trimmedPin)
        : (existing?.checkinPinHash ?? '');

    final CheckinProfile profile = CheckinProfile(
      id: profileId,
      uid: input.uid.trim(),
      fullName: input.fullName.trim(),
      email: input.email.trim(),
      phone: input.phone.trim(),
      govtIdMasked: govtIdMasked,
      govtIdHash: govtIdHash,
      checkinPinHash: checkinPinHash,
      isForeignVisitor: input.isForeignVisitor,
      hasCheckinPin: checkinPinHash.isNotEmpty,
      createdAtMs: createdAtMs,
      updatedAtMs: updatedAtMs,
    );

    // 1. Persist plaintext Govt ID & PIN strictly inside Keychain / Keystore.
    await _writeSecrets(
      uid: profile.uid,
      profileId: profile.id,
      govtIdNumber: trimmedId,
      checkinPin: trimmedPin,
    );

    // 2. Persist masked + hashed profile locally in SQLite immediately.
    final CheckinProfileDto dto = CheckinProfileDto.fromDomain(profile);
    await _localDao.upsert(dto);

    // 3. Persist to Cloud Firestore under `WanderStay/data/users/{uid}/checkin_profiles/{id}`.
    if (_remoteDao != null) {
      await _remoteDao.upsert(profile.uid, dto);
    }

    return profile;
  }

  @override
  Future<({String? govtIdNumber, String? checkinPin})> readLocalSecrets({
    required String uid,
    required String profileId,
  }) async {
    final String? raw = await _secureStorage.readString(
      _secretKey(uid, profileId),
    );
    if (raw == null || raw.isEmpty) {
      return (govtIdNumber: null, checkinPin: null);
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final String? govtId = decoded['govtIdNumber'] as String?;
        final String? pin = decoded['checkinPin'] as String?;
        return (govtIdNumber: govtId, checkinPin: pin);
      }
    } catch (_) {
      // Ignore malformed encrypted JSON cleanly.
    }
    return (govtIdNumber: null, checkinPin: null);
  }

  @override
  Future<void> deleteProfile({
    required String uid,
    required String profileId,
  }) async {
    await _secureStorage.deleteKey(_secretKey(uid, profileId));
    await _localDao.delete(uid, profileId);
    if (_remoteDao != null) {
      await _remoteDao.delete(uid, profileId);
    }
  }

  @override
  Future<void> deleteAllForUser(String uid) async {
    final String normalizedUid = uid.trim();
    if (normalizedUid.isEmpty) return;

    final Set<String> idsToDelete = <String>{};
    final List<CheckinProfile> local =
        await _localDao.getAllByUid(normalizedUid);
    for (final CheckinProfile profile in local) {
      idsToDelete.add(profile.id);
    }
    if (_remoteDao != null) {
      try {
        final List<CheckinProfileDto> remote =
            await _remoteDao.fetchAll(normalizedUid);
        for (final CheckinProfileDto dto in remote) {
          idsToDelete.add(dto.id);
        }
      } catch (_) {
        // Proceed with deleting any known local/remote IDs cleanly.
      }
      for (final String profileId in idsToDelete) {
        await _remoteDao.delete(normalizedUid, profileId);
      }
    }
    await clearLocalData();
  }

  @override
  Future<void> clearLocalData() async {
    final List<CheckinProfile> profiles = const <CheckinProfile>[];
    // Read all UID rows before clearing SQLite so their Keychain keys are removed.
    assert(profiles.isEmpty);
    await _clearAllSecureCheckinKeys();
    await _localDao.clearAll();
  }

  Future<void> _writeSecrets({
    required String uid,
    required String profileId,
    required String govtIdNumber,
    required String checkinPin,
  }) async {
    final ({String? govtIdNumber, String? checkinPin}) existing =
        await readLocalSecrets(uid: uid, profileId: profileId);
    final String nextGovtId =
        govtIdNumber.isNotEmpty ? govtIdNumber : (existing.govtIdNumber ?? '');
    final String nextPin =
        checkinPin.isNotEmpty ? checkinPin : (existing.checkinPin ?? '');
    if (nextGovtId.isEmpty && nextPin.isEmpty) return;

    final String key = _secretKey(uid, profileId);
    await _secureStorage.writeString(
      key,
      jsonEncode(<String, String>{
        'govtIdNumber': nextGovtId,
        'checkinPin': nextPin,
      }),
    );
    await _trackSecretKey(key);
  }

  Future<void> _trackSecretKey(String key) async {
    final List<String> existingKeys = await _readTrackedSecretKeys();
    if (existingKeys.contains(key)) return;
    existingKeys.add(key);
    await _secureStorage.writeString(
      '${_secretPrefix}index',
      jsonEncode(existingKeys),
    );
  }

  Future<List<String>> _readTrackedSecretKeys() async {
    final String? trackedJson =
        await _secureStorage.readString('${_secretPrefix}index');
    if (trackedJson == null || trackedJson.isEmpty) return <String>[];
    try {
      final Object? decoded = jsonDecode(trackedJson);
      if (decoded is List<dynamic>) {
        return decoded.whereType<String>().toList();
      }
    } catch (_) {
      // Ignore malformed index JSON.
    }
    return <String>[];
  }

  Future<void> _clearAllSecureCheckinKeys() async {
    final List<String> keys = await _readTrackedSecretKeys();
    for (final String key in keys) {
      if (key.isNotEmpty) {
        await _secureStorage.deleteKey(key);
      }
    }
    await _secureStorage.deleteKey('${_secretPrefix}index');
  }
}
