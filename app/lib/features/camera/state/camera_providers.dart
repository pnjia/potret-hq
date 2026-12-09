import 'dart:async';
import 'dart:ui' as ui;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/camera_catalog.dart';
import '../../../data/event_repository.dart';
import '../../../data/providers.dart';
import '../../../data/settings_repository.dart';
import 'camera_feed.dart';

/// Pembuat umpan kamera. Tes menimpanya dengan umpan palsu.
final cameraFeedFactoryProvider = Provider<CameraFeed Function()>(
  (ref) => PluginCameraFeed.new,
);

/// Kamera yang sedang dipakai; disimpan di pengaturan lokal. Bawaan Saku 35.
class SelectedCameraNotifier extends AsyncNotifier<Camera> {
  @override
  Future<Camera> build() async {
    final cameras = await ref.watch(camerasProvider.future);
    final saved = await ref
        .read(settingsRepositoryProvider)
        .read(SettingsRepository.selectedCameraKey);
    return cameras.firstWhere(
      (c) => c.id == saved && c.isUsable,
      orElse: () => cameras.firstWhere(
        (c) => c.id == CameraCatalogRepository.defaultCameraId,
      ),
    );
  }

  Future<void> select(Camera camera) async {
    if (!camera.isUsable) return;
    state = AsyncData(camera);
    await ref
        .read(settingsRepositoryProvider)
        .write(SettingsRepository.selectedCameraKey, camera.id);
  }
}

final selectedCameraProvider =
    AsyncNotifierProvider<SelectedCameraNotifier, Camera>(
      SelectedCameraNotifier.new,
    );

final cameraLayoutProvider = FutureProvider.autoDispose
    .family<CameraLayout, Camera>(
      (ref, camera) =>
          ref.watch(cameraCatalogRepositoryProvider).loadLayout(camera),
    );

/// Gambar aset yang sudah di-decode (overlay bodi, LUT). Dilepas saat tidak
/// dipakai: overlay 1170x2532 memakan ±12 MB memori.
final decodedAssetProvider = FutureProvider.autoDispose
    .family<ui.Image, String>((ref, path) async {
      final data = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      ref.onDispose(image.dispose);
      return image;
    });

/// Shader LUT + butir. Null bila gagal dimuat; efek lalu memakai cadangan.
final cameraLutProgramProvider = FutureProvider<ui.FragmentProgram?>((
  ref,
) async {
  try {
    return await ui.FragmentProgram.fromAsset('shaders/camera_lut.frag');
  } catch (_) {
    return null;
  }
});

/// Apakah "Kabari saya" sudah dicatat untuk kamera ini di perangkat ini.
final notifyInterestProvider = StreamProvider.autoDispose.family<bool, String>(
  (ref, cameraId) => ref
      .watch(eventRepositoryProvider)
      .watchRecorded(EventName.cameraNotifyInterest, itemId: cameraId),
);

/// Suara rana per kamera.
abstract class ShutterSound {
  Future<void> play(Camera camera);
  Future<void> dispose();
}

class SilentShutterSound implements ShutterSound {
  @override
  Future<void> play(Camera camera) async {}

  @override
  Future<void> dispose() async {}
}

/// `audioplayers` mode latensi rendah; tidak menghentikan musik pengguna.
class AudioPlayersShutterSound implements ShutterSound {
  final _player = AudioPlayer();
  bool _configured = false;

  @override
  Future<void> play(Camera camera) async {
    try {
      if (!_configured) {
        await _player.setAudioContext(
          AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers)
              .build(),
        );
        await _player.setPlayerMode(PlayerMode.lowLatency);
        _configured = true;
      }
      // AssetSource relatif terhadap assets/.
      await _player.play(
        AssetSource(camera.shutterSound.replaceFirst('assets/', '')),
      );
    } catch (_) {
      // Memotret tetap jalan tanpa suara.
    }
  }

  @override
  Future<void> dispose() => _player.dispose();
}

final shutterSoundProvider = Provider<ShutterSound>((ref) {
  final sound = AudioPlayersShutterSound();
  ref.onDispose(() => unawaited(sound.dispose()));
  return sound;
});
