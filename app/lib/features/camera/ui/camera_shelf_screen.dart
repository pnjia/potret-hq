import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/camera_catalog.dart';
import '../../../data/event_repository.dart';
import '../../../data/providers.dart';
import '../state/camera_providers.dart';

/// Etalase kamera MVP (`CameraShelf`, K-034; mockup V5RakKamera): kamera
/// gratis bisa langsung dipakai; kamera terkunci tampil "Segera hadir" di
/// balik kaca buram dengan "Kabari saya" yang hanya mencatat minat agregat,
/// tanpa notifikasi. Kamera yang belum tampil (`isListed: false`) tidak ada.
class CameraShelfScreen extends ConsumerWidget {
  const CameraShelfScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cameras = ref.watch(camerasProvider).value ?? const <Camera>[];
    final selected = ref.watch(selectedCameraProvider).value;
    final listed = cameras.where((c) => c.isListed).toList();
    final usable = listed.where((c) => c.isUsable).toList();
    final soon = listed.where((c) => !c.isUsable).toList();

    return Scaffold(
      backgroundColor: TokenColors.paperScreen,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                Semantics(
                  button: true,
                  label: 'Kembali',
                  excludeSemantics: true,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.square(TokenSize.touchTargetMin),
                      padding: EdgeInsets.zero,
                      foregroundColor: TokenColors.inkPrimary,
                      side: const BorderSide(
                        color: TokenColors.inkPrimary,
                        width: TokenBorder.ink,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(TokenRadius.ticket),
                      ),
                    ),
                    child: const AppIcon(AppIconGlyph.chevronLeft),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Pilih kamera', style: AppTextStyles.h1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Ketuk kamera untuk memakainya. Bodi, warna, dan bunyi '
              'rananya ikut berganti.',
              style: AppTextStyles.body.copyWith(
                color: TokenColors.inkSecondary,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 16),
            _Cabinet(
              usable: usable,
              soon: soon,
              selectedId: selected?.id,
              onSelect: (c) async {
                await ref.read(selectedCameraProvider.notifier).select(c);
                if (context.mounted) Navigator.of(context).maybePop();
              },
            ),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Ketukan '),
                  TextSpan(
                    text: 'Kabari saya',
                    style: AppTextStyles.withWeight(
                      AppTextStyles.meta,
                      800,
                    ).copyWith(color: TokenColors.inkPrimary),
                  ),
                  const TextSpan(
                    text:
                        ' hanya dicatat sebagai minat. Kabar kamera baru '
                        'muncul di etalase ini, bukan lewat notifikasi.',
                  ),
                ],
              ),
              style: AppTextStyles.meta.copyWith(color: TokenColors.inkPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lemari kaca toko kamera.
class _Cabinet extends StatelessWidget {
  const _Cabinet({
    required this.usable,
    required this.soon,
    required this.selectedId,
    required this.onSelect,
  });

  final List<Camera> usable;
  final List<Camera> soon;
  final String? selectedId;
  final ValueChanged<Camera> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE9F2F1),
        border: Border.all(
          color: TokenColors.inkPrimary,
          width: TokenBorder.ink,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Transform.translate(
              offset: const Offset(0, -2),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: TokenColors.paperScreen,
                  border: Border.all(
                    color: TokenColors.inkPrimary,
                    width: TokenBorder.ink,
                  ),
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: 'TOKO KAMERA '),
                      TextSpan(
                        text: 'KLIPING',
                        style: TextStyle(color: TokenColors.actionPrimary),
                      ),
                    ],
                  ),
                  style: AppTextStyles.ticketSerial.copyWith(fontSize: 15),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < usable.length; i += 2) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final c in usable.skip(i).take(2))
                  Expanded(
                    child: _ShelfCamera(
                      camera: c,
                      selected: c.id == selectedId,
                      onTap: () => onSelect(c),
                    ),
                  ),
                if (usable.length - i == 1) const Expanded(child: SizedBox()),
              ],
            ),
            const _ShelfBoard(),
          ],
          if (soon.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'SEGERA HADIR',
                    style: AppTextStyles.ticketSerial,
                  ),
                  const TextSpan(text: '  di balik kaca buram'),
                ],
              ),
              style: AppTextStyles.meta.copyWith(
                color: TokenColors.inkSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final c in soon) Expanded(child: _SoonCamera(camera: c)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ShelfBoard extends StatelessWidget {
  const _ShelfBoard();

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    height: 6,
    decoration: const BoxDecoration(
      border: Border(
        top: BorderSide(color: TokenColors.inkPrimary, width: 1),
        bottom: BorderSide(color: TokenColors.inkPrimary, width: 1),
      ),
      color: Color(0xFFCFE0DD),
    ),
  );
}

class _ShelfCamera extends StatelessWidget {
  const _ShelfCamera({
    required this.camera,
    required this.selected,
    required this.onTap,
  });

  final Camera camera;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${camera.name}, ${camera.effectName ?? ''}${selected ? ', dipakai' : ''}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Column(
            children: [
              SizedBox(
                height: 30,
                child: selected
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: TokenColors.highlightPrimary,
                          border: Border.all(
                            color: TokenColors.inkPrimary,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(
                            TokenRadius.ticket,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const AppIcon(
                              AppIconGlyph.check,
                              size: 14,
                              strokeWidth: 2.5,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Dipakai',
                              style: AppTextStyles.withWeight(
                                AppTextStyles.label,
                                800,
                              ),
                            ),
                          ],
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: 4),
              AspectRatio(
                aspectRatio: 160 / 110,
                child: Image.asset(camera.shelfImage, fit: BoxFit.contain),
              ),
              const SizedBox(height: 8),
              Text(
                camera.name,
                style: AppTextStyles.withWeight(AppTextStyles.body, 800),
              ),
              if (camera.effectName != null)
                Text(
                  camera.effectName!,
                  style: AppTextStyles.meta.copyWith(
                    color: TokenColors.inkSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kamera terkunci di balik kaca buram, dengan "Kabari saya".
class _SoonCamera extends ConsumerWidget {
  const _SoonCamera({required this.camera});

  final Camera camera;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recorded =
        ref.watch(notifyInterestProvider(camera.id)).value ?? false;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        children: [
          ExcludeSemantics(
            child: AspectRatio(
              aspectRatio: 160 / 110,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                child: Opacity(
                  opacity: 0.7,
                  child: Image.asset(camera.shelfImage, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            camera.name,
            style: AppTextStyles.withWeight(AppTextStyles.label, 800),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Semantics(
            button: true,
            label: recorded
                ? '${camera.name}: minat dicatat'
                : 'Kabari saya tentang ${camera.name}',
            excludeSemantics: true,
            child: SizedBox(
              height: TokenSize.touchTargetMin,
              width: double.infinity,
              child: OutlinedButton(
                onPressed: recorded
                    ? null
                    : () => unawaited(
                        ref
                            .read(eventRepositoryProvider)
                            .record(
                              EventName.cameraNotifyInterest,
                              itemId: camera.id,
                            ),
                      ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  backgroundColor: recorded
                      ? TokenColors.highlightPrimary
                      : TokenColors.paperScreen,
                  disabledBackgroundColor: TokenColors.highlightPrimary,
                  foregroundColor: TokenColors.inkPrimary,
                  disabledForegroundColor: TokenColors.inkPrimary,
                  side: const BorderSide(
                    color: TokenColors.inkPrimary,
                    width: TokenBorder.ink,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(TokenRadius.ticket),
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (recorded) ...[
                        const AppIcon(
                          AppIconGlyph.check,
                          size: 14,
                          strokeWidth: 2.5,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        recorded ? 'Dicatat' : 'Kabari saya',
                        style: AppTextStyles.withWeight(
                          AppTextStyles.label,
                          800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
