import 'package:camera/camera.dart' as plugin;
import 'package:material_ui/material_ui.dart';

enum CameraLens { back, front }

/// Lampu kilat; urutan = urutan ketukan tombol.
enum FlashSetting { off, auto, on }

enum CameraFeedStatus {
  idle,
  starting,
  ready,
  permissionDenied,
  unavailable,
  error,
}

/// Sumber pratinjau dan pemotretan. Antarmuka supaya tes memakai versi palsu
/// tanpa kamera fisik.
abstract class CameraFeed extends ChangeNotifier {
  CameraFeedStatus get status;

  /// Ukuran pratinjau berorientasi potret; null sebelum siap.
  Size? get previewSize;
  double get minZoom;
  double get maxZoom;

  Future<void> start(CameraLens lens);
  Future<void> stop();
  Widget buildPreview();
  Future<void> setZoom(double zoom);
  Future<void> setFlash(FlashSetting flash);

  /// Memotret; mengembalikan path berkas foto sementara.
  Future<String> takePicture();
}

/// Implementasi paket `camera` (CameraX di Android, AVFoundation di iOS).
/// Audio dimatikan: aplikasi hanya memotret, jadi tidak meminta mikrofon.
class PluginCameraFeed extends CameraFeed {
  plugin.CameraController? _controller;
  CameraFeedStatus _status = CameraFeedStatus.idle;
  double _minZoom = 1, _maxZoom = 1;

  @override
  CameraFeedStatus get status => _status;

  @override
  Size? get previewSize {
    final s = _controller?.value.previewSize;
    if (s == null) return null;
    // Plugin melaporkan ukuran sensor (lanskap).
    return Size(s.shortestSide, s.longestSide);
  }

  @override
  double get minZoom => _minZoom;

  @override
  double get maxZoom => _maxZoom;

  void _set(CameraFeedStatus s) {
    _status = s;
    notifyListeners();
  }

  @override
  Future<void> start(CameraLens lens) async {
    await stop();
    _set(CameraFeedStatus.starting);
    try {
      final cameras = await plugin.availableCameras();
      final wanted = lens == CameraLens.back
          ? plugin.CameraLensDirection.back
          : plugin.CameraLensDirection.front;
      if (cameras.isEmpty) return _set(CameraFeedStatus.unavailable);
      final description = cameras.firstWhere(
        (c) => c.lensDirection == wanted,
        orElse: () => cameras.first,
      );
      final controller = plugin.CameraController(
        description,
        plugin.ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      await controller.setFlashMode(plugin.FlashMode.off);
      _minZoom = await controller.getMinZoomLevel();
      _maxZoom = await controller.getMaxZoomLevel();
      _controller = controller;
      _set(CameraFeedStatus.ready);
    } on plugin.CameraException catch (e) {
      debugPrint('Kamera gagal dibuka: ${e.code} ${e.description}');
      _set(
        e.code.contains('AccessDenied') || e.code.contains('Permission')
            ? CameraFeedStatus.permissionDenied
            : CameraFeedStatus.error,
      );
    } catch (e) {
      debugPrint('Kamera gagal dibuka: $e');
      _set(CameraFeedStatus.error);
    }
  }

  @override
  Future<void> stop() async {
    final c = _controller;
    _controller = null;
    if (_status != CameraFeedStatus.idle) _set(CameraFeedStatus.idle);
    await c?.dispose();
  }

  @override
  Widget buildPreview() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return const SizedBox.shrink();
    return c.buildPreview();
  }

  @override
  Future<void> setZoom(double zoom) async =>
      _controller?.setZoomLevel(zoom.clamp(_minZoom, _maxZoom));

  @override
  Future<void> setFlash(FlashSetting flash) async =>
      _controller?.setFlashMode(switch (flash) {
        FlashSetting.off => plugin.FlashMode.off,
        FlashSetting.auto => plugin.FlashMode.auto,
        FlashSetting.on => plugin.FlashMode.always,
      });

  @override
  Future<String> takePicture() async {
    final c = _controller;
    if (c == null) throw StateError('Kamera belum siap');
    return (await c.takePicture()).path;
  }

  @override
  void dispose() {
    final c = _controller;
    _controller = null;
    c?.dispose();
    super.dispose();
  }
}
