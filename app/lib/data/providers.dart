import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'book_repository.dart';
import 'camera_catalog.dart';
import 'catalog_repository.dart';
import 'event_repository.dart';
import 'finding_repository.dart';
import 'local/app_database.dart';
import 'settings_repository.dart';

/// Database lokal. Tes menimpanya dengan database di memori.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.onDevice();
  ref.onDispose(db.close);
  return db;
});

final findingRepositoryProvider = Provider<FindingRepository>(
  (ref) => FindingRepository(ref.watch(appDatabaseProvider)),
);

final bookRepositoryProvider = Provider<BookRepository>(
  (ref) => BookRepository(ref.watch(appDatabaseProvider)),
);

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(rootBundle),
);

/// Katalog kota dan landmark yang dibundel; dimuat sekali.
final catalogProvider = FutureProvider<Catalog>(
  (ref) => ref.watch(catalogRepositoryProvider).load(),
);

final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => EventRepository(ref.watch(appDatabaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(appDatabaseProvider)),
);

final cameraCatalogRepositoryProvider = Provider<CameraCatalogRepository>(
  (ref) => CameraCatalogRepository(rootBundle),
);

/// Semua kamera di katalog (termasuk yang belum tampil di etalase).
final camerasProvider = FutureProvider<List<Camera>>(
  (ref) => ref.watch(cameraCatalogRepositoryProvider).load(),
);
