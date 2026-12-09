import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/camera_catalog.dart';
import '../../home/state/home_providers.dart';
import '../state/camera_feed.dart';
import '../state/camera_providers.dart';
import '../state/layout_mapping.dart';
import 'camera_shelf_screen.dart';
import 'lut_effect.dart';

/// Layar kamera berbodi (spesifikasi §4.2, K-034, K-044): seluruh layar
/// adalah punggung kamera; jendela bidik menampilkan pratinjau berefek LUT,
/// dan semua tombol adalah widget asli di posisi `layout.json`.
class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({
    super.key,
    required this.onCaptured,
    required this.onOpenBook,
  });

  /// Dipanggil dengan path foto sementara setelah rana ditekan.
  final void Function(String photoPath, Camera camera) onCaptured;
  final VoidCallback onOpenBook;

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

/// Timer rana dalam detik; urutan = urutan ketukan.
const _timerSteps = [0, 3, 10];

class _CameraScreenState extends ConsumerState<CameraScreen>
    with WidgetsBindingObserver {
  late final CameraFeed _feed = ref.read(cameraFeedFactoryProvider)();
  CameraLens _lens = CameraLens.back;
  FlashSetting _flash = FlashSetting.off;
  int _timer = 0;
  double _zoom = 1;
  int? _countdown;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _feed.addListener(_onFeed);
    unawaited(_feed.start(_lens));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _feed.removeListener(_onFeed);
    _feed.dispose();
    super.dispose();
  }

  void _onFeed() {
    if (!mounted) return;
    setState(() {});
    if (_feed.status == CameraFeedStatus.ready) {
      _zoom = math.max(1, _feed.minZoom);
      unawaited(_feed.setFlash(_flash));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Paket camera tidak mengurus siklus hidup sendiri.
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      unawaited(_feed.stop());
    } else if (state == AppLifecycleState.resumed &&
        _feed.status == CameraFeedStatus.idle) {
      unawaited(_feed.start(_lens));
    }
  }

  List<double> get _zoomSteps {
    final max = math.min(_feed.maxZoom, 3.0);
    return [
      for (final z in [1.0, 2.0, 3.0])
        if (z <= max + 0.01) z,
    ];
  }

  void _cycleZoom() {
    final steps = _zoomSteps;
    if (steps.length < 2) return;
    final i = steps.indexWhere((z) => (z - _zoom).abs() < 0.01);
    setState(() => _zoom = steps[(i + 1) % steps.length]);
    unawaited(_feed.setZoom(_zoom));
  }

  void _cycleFlash() {
    setState(() {
      _flash =
          FlashSetting.values[(_flash.index + 1) % FlashSetting.values.length];
    });
    unawaited(_feed.setFlash(_flash));
  }

  void _cycleTimer() {
    setState(() {
      _timer =
          _timerSteps[(_timerSteps.indexOf(_timer) + 1) % _timerSteps.length];
    });
  }

  Future<void> _flip() async {
    _lens = _lens == CameraLens.back ? CameraLens.front : CameraLens.back;
    _zoom = 1;
    await _feed.start(_lens);
  }

  Future<void> _shoot(Camera camera) async {
    if (_busy || _feed.status != CameraFeedStatus.ready) return;
    _busy = true;
    try {
      for (var left = _timer; left > 0; left--) {
        setState(() => _countdown = left);
        await Future<void>.delayed(const Duration(seconds: 1));
        if (!mounted) return;
      }
      setState(() => _countdown = null);
      unawaited(ref.read(shutterSoundProvider).play(camera));
      final path = await _feed.takePicture();
      if (mounted) widget.onCaptured(path, camera);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto gagal diambil. Coba lagi.')),
        );
      }
    } finally {
      _busy = false;
      if (mounted && _countdown != null) setState(() => _countdown = null);
    }
  }

  Future<void> _openShelf() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const CameraShelfScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final camera = ref.watch(selectedCameraProvider).value;
    final layout = camera == null
        ? null
        : ref.watch(cameraLayoutProvider(camera)).value;
    final overlay = camera == null
        ? null
        : ref.watch(decodedAssetProvider(camera.overlay)).value;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: camera == null || layout == null || overlay == null
          ? const SizedBox.expand()
          : LayoutBuilder(
              builder: (context, box) {
                final m = LayoutMapping.fit(layout, box.biggest);
                return _body(camera, layout, overlay, m);
              },
            ),
    );
  }

  Widget _body(
    Camera camera,
    CameraLayout layout,
    ui.Image overlay,
    LayoutMapping m,
  ) {
    final style = layout.style;
    final vf = m.viewfinder;
    Widget at(CameraControl c, Widget child) {
      final r = m.control(c);
      return Positioned.fromRect(rect: r, child: child);
    }

    return Stack(
      children: [
        // Pratinjau di bawah bodi, tepat di jendela bidik.
        Positioned.fromRect(
          rect: vf,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              layout.viewfinderRadius * m.scale,
            ),
            child: ColoredBox(
              color: const Color(0xFF121212),
              child: _Viewfinder(
                feed: _feed,
                camera: camera,
                grain: layout.grain,
                countdown: _countdown,
                onRetry: () => _feed.start(_lens),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _BodyPainter(overlay, m)),
          ),
        ),
        Positioned.fromRect(
          rect: vf.deflate(10 * m.scale),
          child: IgnorePointer(
            child: CustomPaint(painter: _CropMarksPainter(m.scale)),
          ),
        ),
        // Judul untuk pembaca layar; papan nama tercetak di bodi.
        Positioned(
          left: 0,
          top: 0,
          width: 1,
          height: 1,
          child: Semantics(
            header: true,
            label: 'Kamera ${camera.name}',
            child: const SizedBox(),
          ),
        ),
        at(
          CameraControl.close,
          _BodyButton(
            style: style,
            scale: m.scale,
            label: 'Tutup kamera',
            onTap: () => Navigator.of(context).maybePop(),
            child: AppIcon(
              AppIconGlyph.close,
              color: style.button.icon,
              size: 22 * m.scale,
            ),
          ),
        ),
        at(
          CameraControl.flash,
          _BodyButton(
            style: style,
            scale: m.scale,
            label: 'Lampu kilat',
            value: switch (_flash) {
              FlashSetting.off => 'mati',
              FlashSetting.auto => 'otomatis',
              FlashSetting.on => 'nyala',
            },
            onTap: _cycleFlash,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AppIcon(
                  _flash == FlashSetting.off
                      ? AppIconGlyph.flashOff
                      : AppIconGlyph.flash,
                  color: style.button.icon,
                  size: 22 * m.scale,
                ),
                if (_flash == FlashSetting.auto)
                  Positioned(
                    right: 6 * m.scale,
                    bottom: 4 * m.scale,
                    child: Text(
                      'A',
                      style: AppTextStyles.label.copyWith(
                        color: style.button.icon,
                        fontSize: 11 * m.scale,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        at(CameraControl.counter, _Counter(style: style, scale: m.scale)),
        at(
          CameraControl.timer,
          _LabeledBodyButton(
            style: style,
            scale: m.scale,
            label: 'Timer',
            value: _timer == 0 ? 'mati' : '$_timer detik',
            onTap: _cycleTimer,
            child: _timer == 0
                ? AppIcon(
                    AppIconGlyph.timer,
                    color: style.button.icon,
                    size: 22 * m.scale,
                  )
                : Text(
                    '${_timer}s',
                    style: AppTextStyles.ticketSerial.copyWith(
                      color: style.button.icon,
                      fontSize: 15 * m.scale,
                    ),
                  ),
          ),
        ),
        at(
          CameraControl.zoom,
          _LabeledBodyButton(
            style: style,
            scale: m.scale,
            label: 'Zoom',
            value: '${_zoom.round()} kali',
            onTap: _zoomSteps.length > 1 ? _cycleZoom : null,
            // "×" pada Anybody sempit terlalu kecil; pakai huruf UI tebal.
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '${_zoom.round()}'),
                  TextSpan(
                    text: '×',
                    style: AppTextStyles.withWeight(
                      AppTextStyles.label,
                      800,
                    ).copyWith(color: style.button.icon, fontSize: 13 * m.scale),
                  ),
                ],
              ),
              style: AppTextStyles.ticketSerial.copyWith(
                color: style.button.icon,
                fontSize: 15 * m.scale,
              ),
            ),
          ),
        ),
        at(
          CameraControl.flip,
          _LabeledBodyButton(
            style: style,
            scale: m.scale,
            label: 'Balik',
            semanticsLabel: 'Balik kamera',
            value: _lens == CameraLens.back
                ? 'kamera belakang'
                : 'kamera depan',
            onTap: _flip,
            child: AppIcon(
              AppIconGlyph.flip,
              color: style.button.icon,
              size: 22 * m.scale,
            ),
          ),
        ),
        at(
          CameraControl.lastResult,
          _LastResult(scale: m.scale, onTap: widget.onOpenBook),
        ),
        at(
          CameraControl.shutter,
          _Shutter(
            style: style,
            enabled: _feed.status == CameraFeedStatus.ready && !_busy,
            onTap: () => _shoot(camera),
          ),
        ),
        at(
          CameraControl.switchCamera,
          _SwitchCamera(
            camera: camera,
            style: style,
            scale: m.scale,
            onTap: _openShelf,
          ),
        ),
      ],
    );
  }
}

/// Menggambar overlay bodi dalam tiga potong: atas dan bawah utuh, pita
/// tengah diregang vertikal (K-044).
class _BodyPainter extends CustomPainter {
  _BodyPainter(this.image, this.m);

  final ui.Image image;
  final LayoutMapping m;

  @override
  void paint(Canvas canvas, Size size) {
    final l = m.layout;
    final k = image.height / l.reference.height;
    final paint = Paint()..filterQuality = FilterQuality.medium;
    if (m.dx > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = const Color(0xFF121212),
      );
    }
    final w = image.width.toDouble();
    for (final (y0, y1) in [
      (0.0, l.stretchTop),
      (l.stretchTop, l.stretchBottom),
      (l.stretchBottom, l.reference.height),
    ]) {
      canvas.drawImageRect(
        image,
        Rect.fromLTRB(0, y0 * k, w, y1 * k),
        Rect.fromLTRB(
          m.mapX(0),
          m.mapY(y0),
          m.mapX(l.reference.width),
          m.mapY(y1),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BodyPainter old) =>
      old.image != image || old.m.scale != m.scale || old.m.extra != m.extra;
}

/// Tanda potong putih 2 px di empat sudut jendela bidik (usulan v5 §3.6).
class _CropMarksPainter extends CustomPainter {
  _CropMarksPainter(this.scale);

  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xE6FFFFFF)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final len = 22 * scale;
    final r = Offset.zero & size;
    for (final (c, dx, dy) in [
      (r.topLeft, 1.0, 1.0),
      (r.topRight, -1.0, 1.0),
      (r.bottomLeft, 1.0, -1.0),
      (r.bottomRight, -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx + dx * len, c.dy)
          ..lineTo(c.dx, c.dy)
          ..lineTo(c.dx, c.dy + dy * len),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_CropMarksPainter old) => old.scale != scale;
}

class _Viewfinder extends StatelessWidget {
  const _Viewfinder({
    required this.feed,
    required this.camera,
    required this.grain,
    required this.countdown,
    required this.onRetry,
  });

  final CameraFeed feed;
  final Camera camera;
  final double grain;
  final int? countdown;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final white = AppTextStyles.body.copyWith(color: TokenColors.paperScreen);
    Widget message(String text, {bool retry = false}) => Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, style: white, textAlign: TextAlign.center),
            if (retry) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: onRetry,
                style: OutlinedButton.styleFrom(
                  foregroundColor: TokenColors.paperScreen,
                  minimumSize: const Size(0, TokenSize.touchTargetMin),
                  side: const BorderSide(
                    color: TokenColors.paperScreen,
                    width: TokenBorder.ink,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(TokenRadius.ticket),
                  ),
                ),
                child: const Text('Coba lagi'),
              ),
            ],
          ],
        ),
      ),
    );

    final Widget content = switch (feed.status) {
      CameraFeedStatus.ready => _preview(),
      CameraFeedStatus.permissionDenied => message(
        'Izin kamera ditolak. Izinkan kamera untuk Kliping Kota di Pengaturan HP, lalu coba lagi.',
        retry: true,
      ),
      CameraFeedStatus.unavailable => message(
        'Kamera tidak ditemukan di perangkat ini.',
      ),
      CameraFeedStatus.error => message('Kamera gagal dibuka.', retry: true),
      _ => const SizedBox.expand(),
    };

    return Stack(
      fit: StackFit.expand,
      children: [
        content,
        if (countdown != null)
          Center(
            child: Semantics(
              liveRegion: true,
              label: 'Memotret dalam $countdown detik',
              excludeSemantics: true,
              child: Text(
                '$countdown',
                style: AppTextStyles.numberLarge.copyWith(
                  color: TokenColors.paperScreen,
                  fontSize: 120,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _preview() {
    final size = feed.previewSize ?? const Size(3, 4);
    return LutEffect(
      camera: camera,
      grain: grain,
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: Semantics(
              label: 'Jendela bidik, efek ${camera.effectName ?? camera.name}',
              image: true,
              child: feed.buildPreview(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bentuk tombol bodi menurut gaya kamera.
ShapeBorder _buttonShape(CameraButtonStyle s, double scale) {
  final side = s.border == null
      ? BorderSide.none
      : BorderSide(color: s.border!, width: s.borderWidth);
  return s.isCircle
      ? CircleBorder(side: side)
      : RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(s.radius * scale),
          side: side,
        );
}

class _BodyButton extends StatelessWidget {
  const _BodyButton({
    required this.style,
    required this.scale,
    required this.label,
    required this.onTap,
    required this.child,
    this.value,
  });

  final CameraLayoutStyle style;
  final double scale;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: style.button.fill,
      shape: _buttonShape(style.button, scale),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Center(child: child),
      ),
    );
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      value: value,
      excludeSemantics: true,
      child: button,
    );
  }
}

/// Tombol bodi dengan label tercetak di bawahnya (Timer, Zoom, Balik).
class _LabeledBodyButton extends StatelessWidget {
  const _LabeledBodyButton({
    required this.style,
    required this.scale,
    required this.label,
    required this.onTap,
    required this.child,
    this.value,
    this.semanticsLabel,
  });

  final CameraLayoutStyle style;
  final double scale;
  final String label;
  final String? semanticsLabel;
  final String? value;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final side = 48 * scale;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticsLabel ?? label,
      value: value,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            SizedBox.square(
              dimension: side,
              child: Material(
                color: style.button.fill,
                shape: _buttonShape(style.button, scale),
                child: Center(child: child),
              ),
            ),
            SizedBox(height: 4 * scale),
            DecoratedBox(
              decoration: BoxDecoration(
                color: style.labelBackground,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  label,
                  style: AppTextStyles.label.copyWith(
                    color: style.labelText,
                    fontSize: 13 * scale,
                    height: 1.15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Jendela penghitung film: nomor temuan berikutnya di kota aktif.
class _Counter extends ConsumerWidget {
  const _Counter({required this.style, required this.scale});

  final CameraLayoutStyle style;
  final double scale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(homeSummaryProvider).value?.nextFindingNumber;
    return Semantics(
      label: next == null ? 'Penghitung film' : 'Temuan berikutnya nomor $next',
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: style.counterFill,
          border: Border.all(color: style.counterBorder, width: 2),
          borderRadius: BorderRadius.circular(TokenRadius.ticket),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              next == null ? '–' : '$next',
              style: AppTextStyles.numberLarge.copyWith(
                color: style.counterText,
                fontSize: 30 * scale,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Temuan terakhir di kota aktif sebagai stiker mini; ketuk untuk buka buku.
class _LastResult extends ConsumerWidget {
  const _LastResult({required this.scale, required this.onTap});

  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(homeSummaryProvider).value?.recent ?? const [];
    final latest = recent.isEmpty ? null : recent.first;
    return Semantics(
      button: true,
      label: latest == null
          ? 'Belum ada temuan. Buka buku'
          : 'Temuan terakhir: ${latest.description}. Buka di buku',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF2B2B30),
            borderRadius: BorderRadius.circular(10 * scale),
          ),
          child: Padding(
            padding: EdgeInsets.all(6 * scale),
            child: latest == null
                ? const SizedBox.expand()
                : Transform.rotate(
                    angle: -6 * math.pi / 180,
                    child: Image(image: latest.image, fit: BoxFit.contain),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Tombol rana fisik: cincin, isi, dan garis tepi menurut gaya kamera.
class _Shutter extends StatelessWidget {
  const _Shutter({
    required this.style,
    required this.enabled,
    required this.onTap,
  });

  final CameraLayoutStyle style;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: 'Potret',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: style.shutterRing,
            border: Border.all(color: style.shutterOutline, width: 2),
          ),
          child: Padding(
            padding: EdgeInsets.all(style.shutterRingWidth),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: enabled
                    ? style.shutterFill
                    : style.shutterFill.withValues(alpha: 0.5),
                border: Border.all(color: style.shutterOutline, width: 2),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchCamera extends StatelessWidget {
  const _SwitchCamera({
    required this.camera,
    required this.style,
    required this.scale,
    required this.onTap,
  });

  final Camera camera;
  final CameraLayoutStyle style;
  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Ganti kamera, sekarang ${camera.name}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Container(
              width: 68 * scale,
              height: 52 * scale,
              decoration: ShapeDecoration(
                color: style.button.fill,
                shape: _buttonShape(
                  CameraButtonStyle(
                    isCircle: false,
                    radius: style.button.isCircle ? 14 : style.button.radius,
                    fill: style.button.fill,
                    border: style.button.border,
                    borderWidth: style.button.borderWidth,
                    icon: style.button.icon,
                  ),
                  scale,
                ),
              ),
              padding: EdgeInsets.all(4 * scale),
              child: Image.asset(camera.shelfImage, fit: BoxFit.contain),
            ),
            SizedBox(height: 4 * scale),
            DecoratedBox(
              decoration: BoxDecoration(
                color: style.labelBackground,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Ganti\nkamera',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.label.copyWith(
                    color: style.labelText,
                    fontSize: 13 * scale,
                    height: 1.15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
