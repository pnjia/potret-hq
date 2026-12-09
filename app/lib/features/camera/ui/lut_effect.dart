import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/camera_catalog.dart';
import '../state/camera_providers.dart';

/// Efek warna kamera di jendela bidik (K-044).
///
/// Dengan Impeller: LUT 64^3 + butir bergerak lewat `ImageFilter.shader`
/// (`shaders/camera_lut.frag`). Tanpa Impeller, atau sebelum shader dan LUT
/// siap: perkiraan matriks warna per kamera, tanpa butir.
class LutEffect extends ConsumerStatefulWidget {
  const LutEffect({
    super.key,
    required this.camera,
    required this.grain,
    required this.child,
  });

  final Camera camera;

  /// 0..1 dari `layout.json`.
  final double grain;
  final Widget child;

  @override
  ConsumerState<LutEffect> createState() => _LutEffectState();
}

class _LutEffectState extends ConsumerState<LutEffect>
    with SingleTickerProviderStateMixin {
  ui.FragmentShader? _shader;
  ui.FragmentProgram? _program;
  Ticker? _ticker;
  double _seed = 0;

  @override
  void dispose() {
    _ticker?.dispose();
    _shader?.dispose();
    super.dispose();
  }

  void _ensureTicker() {
    if (widget.grain <= 0 || _ticker != null) return;
    var last = Duration.zero;
    _ticker = createTicker((elapsed) {
      // Butir berganti ±15 kali per detik, cukup untuk terasa hidup.
      if (elapsed - last < const Duration(milliseconds: 66)) return;
      last = elapsed;
      setState(() => _seed = (_seed + 1.618) % 1000);
    })..start();
  }

  @override
  Widget build(BuildContext context) {
    final program = ref.watch(cameraLutProgramProvider).value;
    final lut = ref.watch(decodedAssetProvider(widget.camera.lut)).value;

    if (ui.ImageFilter.isShaderFilterSupported &&
        program != null &&
        lut != null) {
      if (!identical(program, _program)) {
        _shader?.dispose();
        _shader = program.fragmentShader();
        _program = program;
      }
      _ensureTicker();
      final shader = _shader!
        // 0, 1 = uSize (diisi mesin).
        ..setFloat(2, widget.grain)
        ..setFloat(3, _seed)
        ..setImageSampler(1, lut, filterQuality: FilterQuality.low);
      return ImageFiltered(
        imageFilter: ui.ImageFilter.shader(shader),
        child: widget.child,
      );
    }
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(fallbackMatrix(widget.camera.id)),
      child: widget.child,
    );
  }
}

const _lr = 0.2126, _lg = 0.7152, _lb = 0.0722;

/// Matriks saturasi 5x4 (baris R, G, B, A).
List<double> _saturation(double s) => [
  _lr * (1 - s) + s,
  _lg * (1 - s),
  _lb * (1 - s),
  0,
  0,
  _lr * (1 - s),
  _lg * (1 - s) + s,
  _lb * (1 - s),
  0,
  0,
  _lr * (1 - s),
  _lg * (1 - s),
  _lb * (1 - s) + s,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
];

/// Mengalikan tiap baris warna dengan [gain] dan menambah [offset] (0..255).
List<double> _scaleOffset(
  List<double> m,
  List<double> gain,
  List<double> offset,
) => [
  for (var row = 0; row < 4; row++)
    for (var col = 0; col < 5; col++)
      row == 3
          ? m[row * 5 + col]
          : m[row * 5 + col] * gain[row] + (col == 4 ? offset[row] : 0),
];

/// Perkiraan efek LUT dengan matriks warna (tanpa kurva dan butir). Dipakai
/// bila `ImageFilter.shader` tidak tersedia.
List<double> fallbackMatrix(String cameraId) => switch (cameraId) {
  // CCD hangat.
  'saku-35' => _scaleOffset(_saturation(1.08), [1.06, 1.0, 0.88], [6, 4, 6]),
  // Warna pop cerah.
  'kotak-pos' => _scaleOffset(
    _saturation(1.38),
    [1.1, 1.08, 1.05],
    [-8, -8, -10],
  ),
  // Hitam-putih kasar: luminans dengan kontras 1,45 di sekitar 0,48.
  'koran' => _scaleOffset(_saturation(0), [1.45, 1.43, 1.38], [-55, -55, -56]),
  // Pastel pudar: saturasi turun, kontras rendah, bayangan mint.
  'pagi' => _scaleOffset(_saturation(0.72), [0.74, 0.76, 0.75], [38, 48, 44]),
  _ => _saturation(1),
};
