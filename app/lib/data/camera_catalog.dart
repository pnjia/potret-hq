import 'dart:convert';

import 'package:flutter/services.dart';

/// `Camera` dari data/cameras.json (glosarium bagian 4, K-034, K-044).
final class Camera {
  const Camera({
    required this.id,
    required this.name,
    required this.lut,
    required this.overlay,
    required this.layout,
    required this.shutterSound,
    required this.shelfImage,
    required this.effectName,
    required this.isFree,
    required this.isLocked,
    required this.isListed,
  });

  final String id;
  final String name;
  final String lut;
  final String overlay;
  final String layout;
  final String shutterSound;
  final String shelfImage;
  final String? effectName;
  final bool isFree;
  final bool isLocked;

  /// Tampil di etalase (K-034). Studio Foto dan Warung false di MVP.
  final bool isListed;

  /// Bisa dipakai memotret sekarang (gratis dan tidak terkunci).
  bool get isUsable => isFree && !isLocked;

  factory Camera.fromJson(Map<String, dynamic> j) => Camera(
    id: j['id'] as String,
    name: j['name'] as String,
    lut: j['lut'] as String,
    overlay: j['overlay'] as String,
    layout: j['layout'] as String,
    shutterSound: j['shutterSound'] as String,
    shelfImage: j['shelfImage'] as String,
    effectName: j['effectName'] as String?,
    isFree: j['isFree'] as bool,
    isLocked: j['isLocked'] as bool,
    isListed: j['isListed'] as bool? ?? true,
  );
}

/// Kontrol layar kamera yang posisinya diatur `layout.json` (K-044).
enum CameraControl {
  close,
  flash,
  counter,
  timer,
  zoom,
  flip,
  lastResult,
  shutter,
  switchCamera,
}

/// Gaya tombol bodi (lingkaran atau persegi membulat).
final class CameraButtonStyle {
  const CameraButtonStyle({
    required this.isCircle,
    required this.radius,
    required this.fill,
    required this.border,
    required this.borderWidth,
    required this.icon,
  });

  final bool isCircle;
  final double radius;
  final Color fill;
  final Color? border;
  final double borderWidth;
  final Color icon;
}

final class CameraLayoutStyle {
  const CameraLayoutStyle({
    required this.button,
    required this.labelText,
    required this.labelBackground,
    required this.counterFill,
    required this.counterBorder,
    required this.counterText,
    required this.shutterRing,
    required this.shutterRingWidth,
    required this.shutterFill,
    required this.shutterOutline,
  });

  final CameraButtonStyle button;
  final Color labelText;
  final Color labelBackground;
  final Color counterFill;
  final Color counterBorder;
  final Color counterText;
  final Color shutterRing;
  final double shutterRingWidth;
  final Color shutterFill;
  final Color shutterOutline;
}

/// Isi `layout.json` satu kamera, dalam kanvas acuan [reference] (390x844).
final class CameraLayout {
  const CameraLayout({
    required this.reference,
    required this.stretchTop,
    required this.stretchBottom,
    required this.viewfinder,
    required this.viewfinderRadius,
    required this.controls,
    required this.style,
    required this.effectName,
    required this.grain,
  });

  final Size reference;

  /// Pita yang diregang untuk layar lebih tinggi/pendek dari acuan.
  final double stretchTop;
  final double stretchBottom;
  final Rect viewfinder;
  final double viewfinderRadius;
  final Map<CameraControl, Rect> controls;
  final CameraLayoutStyle style;
  final String effectName;

  /// Kekuatan butir 0..1, digambar shader.
  final double grain;

  static Color _color(Object? hex) {
    final s = (hex as String).substring(1);
    return Color(0xFF000000 | int.parse(s, radix: 16));
  }

  static Rect _rect(Map<String, dynamic> r) => Rect.fromLTWH(
    (r['x'] as num).toDouble(),
    (r['y'] as num).toDouble(),
    (r['width'] as num).toDouble(),
    (r['height'] as num).toDouble(),
  );

  factory CameraLayout.fromJson(Map<String, dynamic> j) {
    final ref = j['reference'] as Map<String, dynamic>;
    final band = j['stretchBand'] as Map<String, dynamic>;
    final vf = j['viewfinder'] as Map<String, dynamic>;
    final controls = j['controls'] as Map<String, dynamic>;
    final style = j['style'] as Map<String, dynamic>;
    final button = style['button'] as Map<String, dynamic>;
    final label = style['label'] as Map<String, dynamic>;
    final counter = style['counter'] as Map<String, dynamic>;
    final shutter = style['shutter'] as Map<String, dynamic>;
    final effect = j['effect'] as Map<String, dynamic>;
    return CameraLayout(
      reference: Size(
        (ref['width'] as num).toDouble(),
        (ref['height'] as num).toDouble(),
      ),
      stretchTop: (band['top'] as num).toDouble(),
      stretchBottom: (band['bottom'] as num).toDouble(),
      viewfinder: _rect(vf),
      viewfinderRadius: (vf['radius'] as num).toDouble(),
      controls: {
        for (final c in CameraControl.values)
          c: _rect(controls[c.name] as Map<String, dynamic>),
      },
      style: CameraLayoutStyle(
        button: CameraButtonStyle(
          isCircle: button['shape'] == 'circle',
          radius: (button['radius'] as num).toDouble(),
          fill: _color(button['fill']),
          border: button['border'] == null ? null : _color(button['border']),
          borderWidth: (button['borderWidth'] as num).toDouble(),
          icon: _color(button['icon']),
        ),
        labelText: _color(label['text']),
        labelBackground: _color(label['background']),
        counterFill: _color(counter['fill']),
        counterBorder: _color(counter['border']),
        counterText: _color(counter['text']),
        shutterRing: _color(shutter['ring']),
        shutterRingWidth: (shutter['ringWidth'] as num).toDouble(),
        shutterFill: _color(shutter['fill']),
        shutterOutline: _color(shutter['outline']),
      ),
      effectName: effect['name'] as String,
      grain: (effect['grain'] as num).toDouble(),
    );
  }
}

/// Katalog kamera dan layout-nya dari aset yang dibundel.
class CameraCatalogRepository {
  CameraCatalogRepository(this._bundle);

  final AssetBundle _bundle;

  /// Kamera bawaan (K-034).
  static const defaultCameraId = 'saku-35';

  Future<List<Camera>> load() async {
    final json = jsonDecode(
      await _bundle.loadString('assets/catalog/cameras.json', cache: false),
    ) as Map<String, dynamic>;
    return [
      for (final c in (json['cameras'] as List).cast<Map<String, dynamic>>())
        if (c['example'] != true) Camera.fromJson(c),
    ];
  }

  Future<CameraLayout> loadLayout(Camera camera) async => CameraLayout.fromJson(
    jsonDecode(await _bundle.loadString(camera.layout, cache: false))
        as Map<String, dynamic>,
  );
}
