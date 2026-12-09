import 'dart:ui';

import '../../../data/camera_catalog.dart';

/// Memetakan koordinat kanvas acuan `layout.json` (390x844) ke layar (K-044).
///
/// Lebar diskalakan penuh. Selisih tinggi diserap pita [CameraLayout.stretchTop]
/// sampai [CameraLayout.stretchBottom] (sisi jendela bidik yang lurus), jadi
/// bodi atas dan bawah tidak berubah bentuk. Bila layar jauh lebih pendek
/// dari yang bisa diserap pita, seluruh kanvas diperkecil mengikuti tinggi dan
/// diletakkan di tengah.
final class LayoutMapping {
  LayoutMapping._(this.layout, this.scale, this.dx, this.extra);

  factory LayoutMapping.fit(CameraLayout layout, Size screen) {
    final ref = layout.reference;
    final s = screen.width / ref.width;
    final extra = screen.height - ref.height * s;
    final band = (layout.stretchBottom - layout.stretchTop) * s;
    if (extra >= -band * 0.6) {
      return LayoutMapping._(layout, s, 0, extra);
    }
    final fitS = screen.height / ref.height;
    return LayoutMapping._(
      layout,
      fitS,
      (screen.width - ref.width * fitS) / 2,
      0,
    );
  }

  final CameraLayout layout;

  /// Skala acuan ke layar.
  final double scale;

  /// Geser horizontal (hanya bila kanvas diperkecil mengikuti tinggi).
  final double dx;

  /// Tinggi tambahan (bisa negatif) yang diserap pita regang.
  final double extra;

  double get _bandRef => layout.stretchBottom - layout.stretchTop;

  /// Faktor regang vertikal di dalam pita.
  double get bandFactor => (_bandRef * scale + extra) / (_bandRef * scale);

  double mapY(double y) {
    final top = layout.stretchTop, bottom = layout.stretchBottom;
    if (y <= top) return y * scale;
    if (y <= bottom) return top * scale + (y - top) * scale * bandFactor;
    return y * scale + extra;
  }

  double mapX(double x) => dx + x * scale;

  Rect map(Rect r) =>
      Rect.fromLTRB(mapX(r.left), mapY(r.top), mapX(r.right), mapY(r.bottom));

  Rect get viewfinder => map(layout.viewfinder);

  Rect control(CameraControl c) => map(layout.controls[c]!);

  /// Lebar kanvas di layar.
  double get canvasWidth => layout.reference.width * scale;
}
