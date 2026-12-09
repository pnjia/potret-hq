# Teknis: kamera dan temuan

> Area agen `kamera-cutout`. Fakta di bagian 1 diambil dari spesifikasi v1 dan riset 16 Nov 2026.
> Terakhir diverifikasi: 9 Des 2026 (kamera berbodi K-045). Cek ulang status paket sebelum dipasang (riset bisa usang).

## 1. Yang sudah terkunci

- Kamera: paket `camera` + overlay UI + shader LUT (spesifikasi §6).
- Skin = overlay bodi kamera + filter warna (LUT) + suara shutter. 3–4 gratis, 2–3 terkunci "segera hadir"; ketukan pada skin terkunci dicatat sebagai `Event` (spesifikasi §4.2, K-007). Data skin di `data/cameras.json`.
- Hapus latar di perangkat dengan `native_cutout` (K-010):
  - iOS memakai Vision, butuh iOS 17+ dan **perangkat asli** (tidak jalan di simulator).
  - Android memakai ML Kit Subject Segmentation; modelnya diunduh Play services, dan penggunaan pertama gagal bila offline. Karena itu model diunduh saat onboarding.
  - Sumber: `docs/riset/2026-11-16-riset-awal.md` bagian Teknologi.
- Kuas manual untuk merapikan masker.
- Kategori otomatis lewat ML Kit Image Labeling (spesifikasi §4.3).
- Kota dideteksi dari lokasi; **hanya nama kota yang disimpan**. Koordinat dipakai sesaat di perangkat untuk mencocokkan kota dan radius landmark (K-011).
- Landmark dicocokkan lewat radius lokasi + konfirmasi "Ini [nama landmark]?", bukan pengenalan gambar (K-002).
- EXIF dan GPS dihapus dari setiap gambar yang dibagikan (K-011, spesifikasi §4.8).
- Cutout (WebP terkompresi) dan thumbnail diunggah; foto asli tetap di perangkat (spesifikasi §4.9).

## 2. Sudah diputuskan setelah spesifikasi

- **Kategori** (K-020): 9 kategori dan pemetaan 174 label ML Kit di `data/categories.json`. Ambang confidence 0,5. Pilih label terpetakan tertinggi yang bukan "lemah"; seri dipecah `tieBreakOrder`; tanpa label terpetakan → `other`. Pemetaan dikunci pada teks label.
- **Path foto asli** (K-019): `localOriginalPath` hanya di drift, tidak pernah dikirim ke Supabase.
- **Lokasi** (K-017): minta izin lokasi hanya saat memotret, tampilkan tanda saat lokasi dibaca, koordinat dibuang setelah kota/landmark dicocokkan.
- **Suara shutter** (K-024): rekam sendiri; setiap file tercatat di `data/sounds.json`.
- **Aset kamera** (K-034, K-044): per kamera di `app/assets/cameras/<id>/`:
  - `overlay.png` bodi layar penuh 1170×2532 (3× kanvas 390×844), jendela bidik transparan, tanpa tombol;
  - `layout.json` posisi jendela bidik, 9 kontrol, gaya kontrol, `effect.grain`, dan `stretchBand` (satu-satunya pita yang diregang untuk layar yang lebih tinggi/pendek);
  - `lut.png` LUT 64³ dalam 512×512 (8×8 petak; petak ke-b = biru b, x = merah, y = hijau);
  - `shelf.png` ilustrasi etalase 640×440.
  Dibuat ulang dengan `node tool/render_camera_art.cjs` lalu `python3 tool/make_camera_assets.py` dari `app/`; sumber di `app/tool/camera_src/`.
- **Kamera berbodi** (K-045), `app/lib/features/camera/`:
  - `CameraFeed` membungkus paket `camera` 0.12 (CameraX/AVFoundation), tanpa audio; tes memakai umpan palsu.
  - `LayoutMapping` memetakan `layout.json` ke layar: lebar diskalakan, selisih tinggi diserap `stretchBand`; layar jauh lebih pendek diperkecil dan ditengahkan.
  - Overlay digambar tiga potong (atas, pita regang, bawah); semua tombol widget asli dengan label dan nilai untuk pembaca layar.
  - `shaders/camera_lut.frag` lewat `ImageFilter.shader` (Impeller): LUT 64³ dengan interpolasi antarpetak biru dan butir; di OpenGLES sumbu y dibalik. Diuji terhadap LUT di CPU dengan `flutter test --enable-impeller test/features/camera/lut_shader_test.dart` (backend tes bukan OpenGLES, jadi pembalikan y di OpenGLES baru terbukti di perangkat). Tanpa Impeller: matriks warna.
  - Etalase (`CameraShelfScreen`): 4 kamera gratis, 3 terkunci di balik kaca buram dengan "Kabari saya" (`Event` agregat).
- **Status `native_cutout`** (riset 17 Nov): 0.4.0 (30 Sep 2026), satu perawat. ML Kit Subject Segmentation masih beta dan butuh API 24+. Risiko ini tetap di bawah K-010.

## 3. Belum ditetapkan

| Hal | Status |
|---|---|
| Ukuran dan kualitas WebP cutout dan thumbnail | Belum ada angka; terkait risiko biaya storage (#4) |
