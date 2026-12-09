import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:potret/data/camera_catalog.dart';
import 'package:potret/features/camera/state/layout_mapping.dart';

CameraLayout _layout(String id) => CameraLayout.fromJson(
  jsonDecode(File('assets/cameras/$id/layout.json').readAsStringSync())
      as Map<String, dynamic>,
);

void main() {
  final saku = _layout('saku-35');

  test('layar acuan 390x844: identitas', () {
    final m = LayoutMapping.fit(saku, const Size(390, 844));
    expect(m.scale, 1);
    expect(m.viewfinder, saku.viewfinder);
    expect(
      m.control(CameraControl.shutter),
      saku.controls[CameraControl.shutter],
    );
  });

  test('Infinix Hot 11 Play (360x820 dp): pita menyerap tinggi tambahan', () {
    // 720x1640 px pada rasio 2 = 360x820 dp; acuan diskalakan 360/390.
    final m = LayoutMapping.fit(saku, const Size(360, 820));
    final s = 360 / 390;
    expect(m.scale, closeTo(s, 1e-9));
    // Bodi atas tidak berubah.
    expect(m.control(CameraControl.close).top, closeTo(54 * s, 1e-9));
    // Bodi bawah tergeser tepat sebesar tinggi tambahan, tidak diregang.
    final shutter = m.control(CameraControl.shutter);
    expect(shutter.height, closeTo(96 * s, 1e-9));
    expect(shutter.bottom, closeTo((678 + 96) * s + m.extra, 1e-9));
    // Kanvas terisi penuh setinggi layar.
    expect(m.mapY(844), closeTo(820, 1e-9));
    // Jendela bidik yang memanjang.
    expect(m.viewfinder.height, greaterThan(440 * s));
    expect(m.viewfinder.width, closeTo(330 * s, 1e-9));
  });

  test('layar jauh lebih pendek: kanvas diperkecil dan ditengahkan', () {
    final m = LayoutMapping.fit(saku, const Size(600, 700));
    expect(m.extra, 0);
    expect(m.scale, closeTo(700 / 844, 1e-9));
    expect(m.mapX(0), closeTo((600 - 390 * 700 / 844) / 2, 1e-9));
    expect(m.mapY(844), closeTo(700, 1e-9));
  });

  test(
    'semua kamera gratis: kontrol tidak tumpang tindih setelah dipetakan',
    () {
      for (final id in ['saku-35', 'kotak-pos', 'koran', 'pagi']) {
        final l = _layout(id);
        for (final size in const [
          Size(360, 820),
          Size(390, 844),
          Size(430, 932),
        ]) {
          final m = LayoutMapping.fit(l, size);
          final rects = CameraControl.values.map(m.control).toList();
          for (var i = 0; i < rects.length; i++) {
            expect(
              rects[i].overlaps(m.viewfinder),
              isFalse,
              reason: '$id $size',
            );
            for (var j = i + 1; j < rects.length; j++) {
              expect(
                rects[i].overlaps(rects[j]),
                isFalse,
                reason: '$id $size $i/$j',
              );
            }
          }
        }
      }
    },
  );
}
