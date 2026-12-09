// Shader LUT kamera (shaders/camera_lut.frag) dibandingkan dengan pencarian
// LUT di CPU. Butuh Impeller:
//   flutter test --enable-impeller test/features/camera/lut_shader_test.dart
// Tanpa Impeller tes ini dilewati (ImageFilter.shader tidak tersedia).

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:potret/data/camera_catalog.dart';
import 'package:potret/features/camera/ui/lut_effect.dart';

const _colors = [
  Color(0xFFFF0000),
  Color(0xFF00FF00),
  Color(0xFF0000FF),
  Color(0xFFFFFF00),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
];

Future<(ByteData, int)> _rgba(String asset) async {
  final data = await rootBundle.load(asset);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final image = (await codec.getNextFrame()).image;
  return (
    (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!,
    image.width,
  );
}

/// Warna LUT untuk masukan di titik grid (0 atau 255 per kanal).
List<int> _lutAt(ByteData lut, int r, int g, int b) {
  final ri = r * 63 ~/ 255, gi = g * 63 ~/ 255, bi = b * 63 ~/ 255;
  final x = (bi % 8) * 64 + ri, y = (bi ~/ 8) * 64 + gi;
  final i = (y * 512 + x) * 4;
  return [lut.getUint8(i), lut.getUint8(i + 1), lut.getUint8(i + 2)];
}

void main() {
  final supported = ui.ImageFilter.isShaderFilterSupported;

  for (final id in ['saku-35', 'kotak-pos', 'koran', 'pagi']) {
    testWidgets('$id: shader = LUT di CPU, orientasi benar', (tester) async {
      final camera = Camera(
        id: id,
        name: id,
        lut: 'assets/cameras/$id/lut.png',
        overlay: '',
        layout: '',
        shutterSound: '',
        shelfImage: '',
        effectName: null,
        isFree: true,
        isLocked: false,
        isListed: true,
      );
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: RepaintBoundary(
                key: key,
                child: LutEffect(
                  camera: camera,
                  grain: 0,
                  child: SizedBox(
                    width: 60,
                    height: 20.0 * _colors.length,
                    child: Column(
                      children: [
                        for (final c in _colors)
                          SizedBox(
                            width: 60,
                            height: 20,
                            child: ColoredBox(color: c),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      // Tunggu shader dan LUT dimuat.
      for (var i = 0; i < 50; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
        if (find.byType(ImageFiltered).evaluate().isNotEmpty) break;
      }
      expect(
        find.byType(ImageFiltered),
        findsOneWidget,
        reason: 'jalur shader dipakai',
      );

      final (lut, _) = (await tester.runAsync(() => _rgba(camera.lut)))!;
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = (await tester.runAsync(() => boundary.toImage()))!;
      final px = (await tester.runAsync(
        () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
      ))!;

      for (var row = 0; row < _colors.length; row++) {
        final c = _colors[row];
        final want = _lutAt(
          lut,
          (c.r * 255).round(),
          (c.g * 255).round(),
          (c.b * 255).round(),
        );
        final i = ((row * 20 + 10) * image.width + 30) * 4;
        final got = [px.getUint8(i), px.getUint8(i + 1), px.getUint8(i + 2)];
        for (var k = 0; k < 3; k++) {
          expect(
            (got[k] - want[k]).abs(),
            lessThanOrEqualTo(3),
            reason: '$id baris $row kanal $k: $got vs $want',
          );
        }
      }
    }, skip: !supported);
  }
}
