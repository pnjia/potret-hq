import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/category_style.dart';
import '../models/enums.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Database lokal aplikasi (drift/SQLite, K-027). Sumber kebenaran di
/// perangkat; Supabase menyusul sebagai cermin (kartu skema Supabase ditahan).
@DriftDatabase(
  tables: [Findings, Books, Chapters, Pages, Placements, Events, LocalSettings],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Database di penyimpanan aplikasi.
  factory AppDatabase.onDevice() => AppDatabase(driftDatabase(name: 'potret'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // 1 -> 2: peristiwa agregat dan pengaturan lokal (kamera berbodi).
      if (from < 2) {
        await m.createTable(events);
        await m.createTable(localSettings);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
