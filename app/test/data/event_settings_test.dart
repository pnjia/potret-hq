import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:potret/data/event_repository.dart';
import 'package:potret/data/local/app_database.dart';
import 'package:potret/data/settings_repository.dart';

import '../support/test_database.dart';

void main() {
  test(
    'peristiwa disimpan agregat per nama, item, dan hari; tanpa id pengguna',
    () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      var now = DateTime(2026, 12, 9, 21, 37);
      final events = EventRepository(db, clock: () => now);

      expect(
        await events
            .watchRecorded(EventName.cameraNotifyInterest, itemId: 'kilat')
            .first,
        isFalse,
      );
      await events.record(EventName.cameraNotifyInterest, itemId: 'kilat');
      await events.record(EventName.cameraNotifyInterest, itemId: 'kilat');
      now = DateTime(2026, 12, 10, 8);
      await events.record(EventName.cameraNotifyInterest, itemId: 'kilat');
      await events.record(EventName.cameraNotifyInterest, itemId: 'hujan');

      final rows = await events.all();
      expect(rows.map((r) => (r.itemId, r.day, r.count)).toSet(), {
        ('kilat', '2026-12-09', 2),
        ('kilat', '2026-12-10', 1),
        ('hujan', '2026-12-10', 1),
      });
      // Tidak ada jam dan tidak ada kolom pengguna.
      final columns = db.events.$columns.map((c) => c.name).toSet();
      expect(columns, {'name', 'item_id', 'day', 'count'});
      expect(
        await events
            .watchRecorded(EventName.cameraNotifyInterest, itemId: 'kilat')
            .first,
        isTrue,
      );
    },
  );

  test('pengaturan lokal: tulis, baca, timpa', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final settings = SettingsRepository(db);
    expect(await settings.read(SettingsRepository.selectedCameraKey), isNull);
    await settings.write(SettingsRepository.selectedCameraKey, 'koran');
    await settings.write(SettingsRepository.selectedCameraKey, 'pagi');
    expect(await settings.read(SettingsRepository.selectedCameraKey), 'pagi');
  });

  test('migrasi skema 1 ke 2 menambah tabel tanpa mengganggu temuan', () async {
    final dir = await Directory.systemTemp.createTemp('potret-db');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/potret.sqlite');

    // Database versi 1: buat skema terkini, lalu turunkan ke bentuk versi 1.
    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement(
      'INSERT INTO findings (id, city_id, category, camera_id, cutout_url, '
      "created_at) VALUES ('f1', 'sukabumi', 'food', 'saku-35', "
      "'file:///x.webp', 0)",
    );
    await db.customStatement('DROP TABLE events');
    await db.customStatement('DROP TABLE local_settings');
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    await EventRepository(db)
        .record(EventName.cameraNotifyInterest, itemId: 'hujan');
    await SettingsRepository(db).write('k', 'v');
    expect((await EventRepository(db).all()).single.itemId, 'hujan');
    expect((await db.select(db.findings).get()).single.id, 'f1');
  });
}
