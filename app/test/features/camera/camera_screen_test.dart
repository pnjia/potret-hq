// Layar kamera berbodi dan etalase (K-034, K-044) dengan umpan kamera palsu.
// Tes berjalan tanpa Impeller, jadi efek memakai cadangan matriks warna.

import 'dart:ui' show Tristate;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:potret/core/theme/app_theme.dart';
import 'package:potret/data/demo_seed.dart';
import 'package:potret/data/event_repository.dart';
import 'package:potret/data/finding_repository.dart';
import 'package:potret/data/local/app_database.dart';
import 'package:potret/data/providers.dart';
import 'package:potret/data/settings_repository.dart';
import 'package:potret/features/camera/state/camera_feed.dart';
import 'package:potret/features/camera/state/camera_providers.dart';
import 'package:potret/features/camera/ui/camera_screen.dart';
import 'package:potret/features/camera/ui/camera_shelf_screen.dart';
import 'package:potret/features/camera/ui/lut_effect.dart';

import '../../support/fake_camera_feed.dart';
import '../../support/golden_support.dart';
import '../../support/test_database.dart';

class _Harness {
  _Harness(this.db, this.feed);

  final AppDatabase db;
  final FakeCameraFeed feed;
  final captured = <(String, String)>[];
  var openedBook = 0;

  Widget app({Widget? home}) => ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      cameraFeedFactoryProvider.overrideWithValue(() => feed),
      shutterSoundProvider.overrideWithValue(SilentShutterSound()),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home:
          home ??
          CameraScreen(
            onCaptured: (path, camera) => captured.add((path, camera.id)),
            onOpenBook: () => openedBook++,
          ),
    ),
  );
}

Future<_Harness> _harness(
  WidgetTester tester, {
  String? cameraId,
  CameraFeedStatus status = CameraFeedStatus.ready,
}) async {
  final db = memoryDatabase();
  addTearDown(db.close);
  await tester.runAsync(() async {
    await seedDemoFindings(FindingRepository(db));
    if (cameraId != null) {
      await SettingsRepository(db)
          .write(SettingsRepository.selectedCameraKey, cameraId);
    }
  });
  return _Harness(db, FakeCameraFeed(startStatus: status));
}

/// Menunggu katalog, layout, dan overlay (di-decode di luar waktu palsu).
Future<void> _settle(WidgetTester tester, Finder until) async {
  for (var i = 0; i < 150; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
    if (until.evaluate().isNotEmpty) break;
  }
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pump();
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

String? _value(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label)).value;

void main() {
  setUpAll(loadAppFonts);

  for (final id in ['saku-35', 'kotak-pos', 'koran', 'pagi']) {
    testWidgets(
      '$id: bodi, jendela bidik, dan kontrol di layar Infinix 360x820',
      (tester) async {
        setSurface(tester, 360, 820);
        final h = await _harness(tester, cameraId: id);
        await tester.pumpWidget(h.app());
        await _settle(tester, find.bySemanticsLabel('Potret'));
        await precacheAssetImages(tester);

        final name = {
          'saku-35': 'Saku 35',
          'kotak-pos': 'Kotak Pos',
          'koran': 'Koran',
          'pagi': 'Pagi',
        }[id];
        expect(find.bySemanticsLabel('Kamera $name'), findsOneWidget);
        for (final label in [
          'Tutup kamera',
          'Lampu kilat',
          'Temuan berikutnya nomor 14',
          'Timer',
          'Zoom',
          'Balik kamera',
          'Potret',
          'Ganti kamera, sekarang $name',
        ]) {
          expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
        }
        expect(
          find.bySemanticsLabel(RegExp('^Temuan terakhir: ')),
          findsOneWidget,
        );
        expect(h.feed.lenses, [CameraLens.back]);

        await expectLater(
          find.byType(CameraScreen),
          matchesGoldenFile('goldens/camera_$id.png'),
        );

        final handle = tester.ensureSemantics();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
        await _finish(tester);
      },
    );
  }

  testWidgets('Timer, lampu kilat, zoom, dan balik berganti nilai', (
    tester,
  ) async {
    setSurface(tester, 390, 844);
    final h = await _harness(tester);
    await tester.pumpWidget(h.app());
    await _settle(tester, find.bySemanticsLabel('Potret'));

    expect(_value(tester, 'Timer'), 'mati');
    await tester.tap(find.bySemanticsLabel('Timer'));
    await tester.pump();
    expect(_value(tester, 'Timer'), '3 detik');
    await tester.tap(find.bySemanticsLabel('Timer'));
    await tester.pump();
    expect(_value(tester, 'Timer'), '10 detik');

    expect(_value(tester, 'Lampu kilat'), 'mati');
    await tester.tap(find.bySemanticsLabel('Lampu kilat'));
    await tester.pump();
    expect(_value(tester, 'Lampu kilat'), 'otomatis');
    expect(h.feed.flashes.last, FlashSetting.auto);

    await tester.tap(find.bySemanticsLabel('Zoom'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Zoom'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Zoom'));
    await tester.pump();
    expect(h.feed.zooms, [2, 3, 1]);

    await tester.tap(find.bySemanticsLabel('Balik kamera'));
    await tester.pump();
    expect(h.feed.lenses, [CameraLens.back, CameraLens.front]);
    expect(_value(tester, 'Balik kamera'), 'kamera depan');
    await _finish(tester);
  });

  testWidgets('rana memotret; dengan timer 3 detik menghitung mundur dulu', (
    tester,
  ) async {
    setSurface(tester, 390, 844);
    final h = await _harness(tester, cameraId: 'koran');
    await tester.pumpWidget(h.app());
    await _settle(tester, find.bySemanticsLabel('Potret'));

    await tester.tap(find.bySemanticsLabel('Potret'));
    await tester.pump();
    expect(h.captured, [('/tmp/foto-palsu-1.jpg', 'koran')]);

    await tester.tap(find.bySemanticsLabel('Timer'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Potret'));
    await tester.pump();
    expect(find.bySemanticsLabel('Memotret dalam 3 detik'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.bySemanticsLabel('Memotret dalam 2 detik'), findsOneWidget);
    expect(h.feed.pictures, 1);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(h.feed.pictures, 2);
    await _finish(tester);
  });

  testWidgets('izin kamera ditolak: pesan dan tombol coba lagi', (
    tester,
  ) async {
    setSurface(tester, 390, 844);
    final h = await _harness(tester, status: CameraFeedStatus.permissionDenied);
    await tester.pumpWidget(h.app());
    await _settle(tester, find.text('Coba lagi'));
    expect(find.textContaining('Izin kamera ditolak'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Potret'))
          .flagsCollection
          .isEnabled,
      Tristate.isFalse,
    );
    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    expect(h.feed.lenses.length, 2);
    await _finish(tester);
  });

  testWidgets('temuan terakhir membuka buku', (tester) async {
    setSurface(tester, 390, 844);
    final h = await _harness(tester);
    await tester.pumpWidget(h.app());
    await _settle(tester, find.bySemanticsLabel(RegExp('^Temuan terakhir: ')));
    await tester.tap(find.bySemanticsLabel(RegExp('^Temuan terakhir: ')));
    expect(h.openedBook, 1);
    await _finish(tester);
  });

  testWidgets(
    'etalase: 4 kamera gratis + 3 segera hadir, tanpa Studio Foto dan Warung',
    (tester) async {
      setSurface(tester, 390, 1000);
      final h = await _harness(tester);
      await tester.pumpWidget(h.app(home: const CameraShelfScreen()));
      await _settle(tester, find.text('Layar Tancap'));
      await precacheAssetImages(tester);

      for (final name in [
        'Saku 35',
        'Kotak Pos',
        'Koran',
        'Pagi',
        'Hujan',
        'Kilat',
        'Layar Tancap',
      ]) {
        expect(find.text(name), findsOneWidget, reason: name);
      }
      expect(find.text('Studio Foto'), findsNothing);
      expect(find.text('Warung'), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp(r'^Saku 35, CCD hangat, dipakai$')),
        findsOneWidget,
      );
      expect(find.text('Kabari saya'), findsNWidgets(3));

      await expectLater(
        find.byType(CameraShelfScreen),
        matchesGoldenFile('goldens/camera_shelf.png'),
      );

      final handle = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
      await _finish(tester);
    },
  );

  testWidgets('"Kabari saya" mencatat minat agregat lalu menjadi "Dicatat"', (
    tester,
  ) async {
    setSurface(tester, 390, 1000);
    final h = await _harness(tester);
    await tester.pumpWidget(h.app(home: const CameraShelfScreen()));
    await _settle(tester, find.text('Kilat'));

    await tester.tap(find.bySemanticsLabel('Kabari saya tentang Kilat'));
    await _settle(tester, find.text('Dicatat'));
    expect(find.text('Dicatat'), findsOneWidget);
    expect(find.bySemanticsLabel('Kilat: minat dicatat'), findsOneWidget);

    final rows = await tester.runAsync(() => EventRepository(h.db).all());
    expect(rows!.map((r) => (r.name, r.itemId, r.count)), [
      (EventName.cameraNotifyInterest.name, 'kilat', 1),
    ]);
    await _finish(tester);
  });

  testWidgets('Ganti kamera membuka etalase; memilih Koran mengganti bodi', (
    tester,
  ) async {
    setSurface(tester, 390, 844);
    final h = await _harness(tester);
    await tester.pumpWidget(h.app());
    await _settle(tester, find.bySemanticsLabel('Kamera Saku 35'));

    await tester.tap(find.bySemanticsLabel('Ganti kamera, sekarang Saku 35'));
    await _settle(tester, find.text('Pilih kamera'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(RegExp('^Koran, ')));
    await _settle(tester, find.bySemanticsLabel('Kamera Koran'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Kamera Koran'), findsOneWidget);

    final saved = await tester.runAsync(
      () => SettingsRepository(h.db).read(SettingsRepository.selectedCameraKey),
    );
    expect(saved, 'koran');
    await _finish(tester);
  });

  test('cadangan matriks warna: Koran menghasilkan abu-abu', () {
    final m = fallbackMatrix('koran');
    // Hijau murni (0, 255, 0) memberi R, G, B yang hampir sama.
    final out = [
      for (var row = 0; row < 3; row++) m[row * 5 + 1] * 255 + m[row * 5 + 4],
    ];
    // Selisih kecil disengaja: kertas koran sedikit hangat.
    expect((out[0] - out[1]).abs(), lessThan(16));
    expect((out[1] - out[2]).abs(), lessThan(16));
    // Kamera lain tidak menghapus warna.
    final saku = fallbackMatrix('saku-35');
    expect(saku[0], greaterThan(saku[1]));
  });
}
