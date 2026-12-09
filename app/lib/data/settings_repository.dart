import 'local/app_database.dart';

/// Pengaturan lokal perangkat (tabel `local_settings`), tidak tersinkron.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  static const selectedCameraKey = 'selectedCameraId';

  Stream<String?> watch(String key) =>
      (_db.select(_db.localSettings)..where((s) => s.key.equals(key)))
          .watchSingleOrNull()
          .map((row) => row?.value);

  Future<String?> read(String key) async => (await (_db.select(
    _db.localSettings,
  )..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Future<void> write(String key, String value) => _db
      .into(_db.localSettings)
      .insertOnConflictUpdate(LocalSetting(key: key, value: value));
}
