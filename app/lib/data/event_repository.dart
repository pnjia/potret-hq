import 'package:drift/drift.dart';

import 'local/app_database.dart';

/// Nama peristiwa yang boleh dicatat. Daftar tertutup supaya tidak ada yang
/// mencatat hal lain diam-diam (K-017).
enum EventName {
  /// "Kabari saya" di kamera terkunci (K-034).
  cameraNotifyInterest,
}

/// Peristiwa agregat (`Event`): hitungan per nama, item, dan hari.
class EventRepository {
  EventRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  String _today() {
    final d = _clock();
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  /// Menambah satu hitungan untuk hari ini.
  Future<void> record(EventName name, {String itemId = ''}) {
    return _db
        .into(_db.events)
        .insert(
          EventsCompanion.insert(
            name: name.name,
            itemId: Value(itemId),
            day: _today(),
          ),
          onConflict: DoUpdate(
            (old) =>
                EventsCompanion.custom(count: old.count + const Constant(1)),
          ),
        );
  }

  /// Apakah peristiwa ini pernah dicatat untuk [itemId] di perangkat ini.
  Stream<bool> watchRecorded(EventName name, {String itemId = ''}) {
    final query = _db.select(_db.events)
      ..where((e) => e.name.equals(name.name) & e.itemId.equals(itemId))
      ..limit(1);
    return query.watch().map((rows) => rows.isNotEmpty);
  }

  /// Semua hitungan (untuk sinkronisasi agregat nanti).
  Future<List<EventCount>> all() => _db.select(_db.events).get();
}
