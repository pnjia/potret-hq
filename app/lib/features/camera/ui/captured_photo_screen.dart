import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/camera_catalog.dart';

/// Sementara sampai kartu Hapus latar: menampilkan foto yang baru diambil.
/// Foto sementara dihapus saat layar ditutup karena belum menjadi temuan.
class CapturedPhotoScreen extends StatefulWidget {
  const CapturedPhotoScreen({
    super.key,
    required this.photoPath,
    required this.camera,
  });

  final String photoPath;
  final Camera camera;

  @override
  State<CapturedPhotoScreen> createState() => _CapturedPhotoScreenState();
}

class _CapturedPhotoScreenState extends State<CapturedPhotoScreen> {
  @override
  void dispose() {
    final file = File(widget.photoPath);
    if (file.existsSync()) file.deleteSync();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TokenColors.paperScreen,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(TokenSpacing.screenMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text('Foto diambil', style: AppTextStyles.h1),
              ),
              const SizedBox(height: 8),
              Text(
                'Kamera ${widget.camera.name}. Potong otomatis dan layar '
                'Temuan baru dibangun di kartu berikutnya; foto ini belum '
                'disimpan dan akan dihapus saat layar ditutup.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Image.file(
                  File(widget.photoPath),
                  fit: BoxFit.contain,
                  semanticLabel: 'Foto yang baru diambil',
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Potret lagi',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
