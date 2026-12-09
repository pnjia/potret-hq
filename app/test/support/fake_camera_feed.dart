import 'package:material_ui/material_ui.dart';
import 'package:potret/features/camera/state/camera_feed.dart';

/// Umpan kamera palsu: pratinjau langit + stiker contoh, mencatat panggilan.
class FakeCameraFeed extends CameraFeed {
  FakeCameraFeed({
    this.startStatus = CameraFeedStatus.ready,
    this.maxZoomLevel = 4,
  });

  final CameraFeedStatus startStatus;
  final double maxZoomLevel;
  final lenses = <CameraLens>[];
  final zooms = <double>[];
  final flashes = <FlashSetting>[];
  int pictures = 0;
  CameraFeedStatus _status = CameraFeedStatus.idle;

  @override
  CameraFeedStatus get status => _status;

  @override
  Size? get previewSize => const Size(300, 400);

  @override
  double get minZoom => 1;

  @override
  double get maxZoom => maxZoomLevel;

  @override
  Future<void> start(CameraLens lens) async {
    lenses.add(lens);
    _status = startStatus;
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    _status = CameraFeedStatus.idle;
    notifyListeners();
  }

  @override
  Widget buildPreview() => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF78AAE6), Color(0xFFDCE6E6), Color(0xFF968C78)],
        stops: [0, 0.62, 0.63],
      ),
    ),
    child: Padding(
      padding: EdgeInsets.fromLTRB(40, 60, 40, 40),
      child: Image(image: AssetImage('assets/demo/church.png')),
    ),
  );

  @override
  Future<void> setZoom(double zoom) async => zooms.add(zoom);

  @override
  Future<void> setFlash(FlashSetting flash) async => flashes.add(flash);

  @override
  Future<String> takePicture() async {
    pictures++;
    return '/tmp/foto-palsu-$pictures.jpg';
  }
}
