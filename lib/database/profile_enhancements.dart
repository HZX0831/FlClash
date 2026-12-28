part of 'database.dart';

@DataClassName('RawProfileEnhancement')
class ProfileEnhancements extends Table {
  @override
  String get tableName => 'profile_enhancements';

  IntColumn get profileId =>
      integer().references(Profiles, #id, onDelete: KeyAction.cascade)();

  TextColumn get data => text().withDefault(const Constant('{}'))();

  @override
  Set<Column> get primaryKey => {profileId};
}

@DriftAccessor(tables: [ProfileEnhancements])
class ProfileEnhancementsDao extends DatabaseAccessor<Database>
    with _$ProfileEnhancementsDaoMixin {
  ProfileEnhancementsDao(super.attachedDatabase);

  Selectable<ProfileEnhancement> queryAll() {
    return profileEnhancements.readable((row) => row.toProfileEnhancement());
  }

  Future<ProfileEnhancement?> getByProfile(int profileId) async {
    final rows = await profileEnhancements
        .readable(
          (row) => row.toProfileEnhancement(),
          where: (t) => t.profileId.equals(profileId),
        )
        .get();
    return rows.firstOrNull;
  }

  Future<void> put(ProfileEnhancement enhancement) {
    return profileEnhancements.put(enhancement.toCompanion());
  }

  Future<int> removeByProfile(int profileId) {
    return profileEnhancements.remove((t) => t.profileId.equals(profileId));
  }

  void setAllWithBatch(Batch batch, Iterable<ProfileEnhancement> items) {
    profileEnhancements.setAll(
      batch,
      items.map((item) => item.toCompanion()),
      deleteFilter: (_) => const Constant(true),
      preDelete: true,
    );
  }

  void putAllWithBatch(Batch batch, Iterable<ProfileEnhancement> items) {
    batch.insertAllOnConflictUpdate(
      profileEnhancements,
      items.map((item) => item.toCompanion()),
    );
  }
}

extension RawProfileEnhancementExt on RawProfileEnhancement {
  ProfileEnhancement toProfileEnhancement() {
    final map = decodeOrRestoreDefault(
      'profile enhancement',
      () => Map<String, Object?>.from(json.decode(data)),
      () => const <String, Object?>{},
    );
    return decodeSalvaging(
      'profile enhancement',
      map,
      (jsonMap) =>
          ProfileEnhancement.fromJson({...jsonMap, 'profileId': profileId}),
    );
  }
}

extension ProfileEnhancementsCompanionExt on ProfileEnhancement {
  ProfileEnhancementsCompanion toCompanion() {
    return ProfileEnhancementsCompanion.insert(
      profileId: Value(profileId),
      data: Value(json.encode(toJson())),
    );
  }
}
