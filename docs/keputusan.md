# Catatan Keputusan

> Setiap keputusan mencatat **apa**, **mengapa**, dan **alternatif yang ditolak**, supaya tidak dibahas ulang tanpa alasan baru.
> Untuk mengubah keputusan, tambahkan entri baru yang menggantikan entri lama. Jangan hapus entri lama.

---

### K-001 · Batas usia 16+
- **Tanggal**: 16 Nov 2026
- **Keputusan**: Pengguna minimal berusia 16 tahun.
- **Alasan**: PP Tunas mewajibkan verifikasi usia untuk pengguna anak dan melarang pelacakan lokasi maupun profiling anak. Aplikasi ini berbasis kota dan punya fitur share, sehingga 16+ adalah opsi paling aman.
- **Ditolak**:
  - 13+: masih terkena kewajiban perlindungan anak.
  - Semua umur dengan mode anak: beban kepatuhan terlalu berat untuk developer solo.
- **Konsekuensi**: Target menjadi Gen Z dan angkatan Gen Alpha tertua. Visual tidak boleh terasa kekanak-kanakan.

### K-002 · Konsep objek hybrid
- **Tanggal**: 16 Nov 2026
- **Keputusan**: Temuan bebas dengan kategori otomatis, ditambah landmark kurasi per kota.
- **Alasan**: Temuan bebas membuat konten mudah bertambah. Landmark memberi tujuan dan rasa "melengkapi koleksi".
- **Ditolak**:
  - Bebas saja: pengguna tidak punya tujuan.
  - Kurasi saja: kurasinya terlalu berat untuk satu orang.
- **Konsekuensi**: Landmark dicocokkan lewat radius lokasi + konfirmasi, bukan pengenalan gambar.

### K-003 · Flutter untuk Android dan iOS sekaligus
- **Tanggal**: 16 Nov 2026
- **Alasan**: Satu basis kode untuk developer solo. Cocok untuk animasi kustom (shader). Plugin cutout native untuk kedua platform tersedia.
- **Ditolak**: Android dulu.
- **Konsekuensi**: Minimum iOS 17. Video share memakai encoder native karena FFmpegKit sudah pensiun.

### K-004 · Satu buku untuk semua kota
- **Tanggal**: 16 Nov 2026
- **Alasan**: Buku menjadi "paspor perjalanan" sekaligus identitas pengguna, sehingga nilai sampul dan tema ikut naik.
- **Ditolak**:
  - Satu buku per kota.
  - Pengguna bebas membuat banyak buku.
- **Konsekuensi**: Buku wajib dibagi per bab kota, punya daftar isi, dan memuat halaman secara bertahap.

### K-005 · Tata letak otomatis yang bisa diatur ulang
- **Tanggal**: 16 Nov 2026
- **Alasan**: Halaman langsung rapi tanpa usaha, tapi pengguna tetap bisa berekspresi.
- **Ditolak**:
  - Otomatis penuh: terasa kaku.
  - Manual penuh: terlalu merepotkan.
- **Konsekuensi**: Halaman yang pernah diatur manual tidak boleh diacak ulang oleh sistem.

### K-006 · Login wajib sejak awal
- **Tanggal**: 16 Nov 2026
- **Alasan**: Data tersinkron, pembelian terikat ke akun, dan fitur follow butuh identitas.
- **Ditolak**: Tanpa akun dengan login opsional.
- **Konsekuensi**:
  - Wajib ada fitur hapus akun dan Sign in with Apple.
  - Biaya storage cloud muncul.
  - Demo buku ditampilkan sebelum layar login untuk mengurangi pengguna yang berhenti.

### K-007 · Belum ada toko di MVP
- **Tanggal**: 16 Nov 2026
- **Alasan**: Fokus membuktikan bahwa produknya disukai lebih dulu.
- **Ditolak**: Kamera berbayar sejak MVP, atau kamera + tema sejak MVP.
- **Konsekuensi**:
  - Skema data sudah siap jual (SKU dan tabel kepemilikan).
  - Kamera terkunci ditampilkan untuk mengukur minat sebelum toko dibuka.

### K-008 · Follow dan melihat buku teman
- **Tanggal**: 16 Nov 2026
- **Alasan**: Memberi alasan untuk mengajak teman. Melengkapi share ke luar aplikasi.
- **Ditolak**:
  - Share ke luar saja.
  - Menunda fitur sosial.
- **Konsekuensi**:
  - Akun privat secara default, follow butuh persetujuan.
  - Buku teman hanya bisa dilihat, tanpa komentar, like, atau DM.
  - Wajib ada fitur lapor dan blokir.

### K-009 · Retensi lewat misi mingguan dan lencana
- **Tanggal**: 16 Nov 2026
- **Alasan**: Misi memberi alasan kembali dalam jangka pendek. Lencana memberi tujuan jangka panjang.
- **Konsekuensi**:
  - Misi dibuat otomatis dari kategori, tidak ditulis manual tiap minggu.
  - Ritme mingguan, bukan harian.
  - Hadiah bersifat kosmetik.

### K-010 · Hapus latar di perangkat
- **Tanggal**: 16 Nov 2026
- **Alasan**: Gratis, privat, dan tidak butuh server.
- **Ditolak**: API hapus latar berbasis cloud, karena berbayar per foto dan foto harus diunggah.
- **Konsekuensi**: Model Android diunduh saat onboarding. Kuas manual disediakan untuk merapikan hasil.

### K-011 · Lokasi disimpan hanya di tingkat kota
- **Tanggal**: 16 Nov 2026
- **Alasan**: Mematuhi UU PDP dan menjaga keamanan pengguna saat buku dilihat orang lain.
- **Konsekuensi**: Koordinat hanya dipakai sesaat di perangkat untuk mencocokkan kota dan landmark. EXIF dihapus saat share.

### K-012 · Prototipe pertama: animasi buka halaman
- **Tanggal**: 16 Nov 2026
- **Alasan**: Ini risiko teknis terbesar sekaligus jantung pengalaman aplikasi.

### K-013 · HQ digabung dengan kode aplikasi dalam satu repo
- **Tanggal**: 16 Nov 2026
- **Keputusan**: Repo ini berisi knowledge base (HQ) dan nanti kode aplikasi Flutter di `app/`. HQ tidak dipisah ke repo sendiri.
- **Alasan**: Developer solo. Satu sesi Claude melihat spesifikasi dan kode sekaligus, sehingga penyimpangan mudah terlihat. Path di CLAUDE.md bisa menunjuk ke kode, dan konvensi Flutter cukup ditaruh di `app/CLAUDE.md` yang baru dimuat saat bekerja di `app/`. Sesi cloud cukup satu repo.
- **Ditolak**: HQ terpisah seperti `inzta-hq`. Di sana repo dipisah karena kodenya milik klien dan dibagikan ke tim lain, alasan yang tidak berlaku di sini.
- **Konsekuensi**:
  - Riwayat git dokumen dan kode bercampur. CI aplikasi nanti memakai filter path.
  - Nama repo `potret-hq` mungkin perlu diganti (Q-012).
  - Dasar persetujuan: analisis di `LAPORAN-ANALISIS.md`, disetujui pemilik 16 Nov 2026 ("Setuju semua, gabung").

### K-014 · Identifier kode dan data berbahasa Inggris
- **Tanggal**: 16 Nov 2026
- **Keputusan**: Nama entitas, field, dan nilai enum di Dart, JSON (`data/`), dan Postgres memakai bahasa Inggris sesuai `docs/produk/glosarium.md`. Dart/JSON `camelCase`, Postgres `snake_case`. Dokumen dan teks UI tetap Bahasa Indonesia.
- **Alasan**: Glosarium v1 sudah memakai nama kelas Inggris (`Finding`, `landmarkId`). Field §5 spesifikasi masih Indonesia (`tahun_lahir`, `radius_m`), jadi perlu satu aturan supaya kode, skema, dan sub-agen tidak mencampur dua bahasa.
- **Ditolak**: Field berbahasa Indonesia mengikuti §5 apa adanya; campuran per lapisan.
- **Konsekuensi**: Tabel pemetaan field §5 → kode ada di glosarium bagian 4. Disetujui pemilik 16 Nov 2026 ("Setuju semua").

### K-015 · HQ tanpa gerbang persetujuan; kualitas lewat checklist mandiri
- **Tanggal**: 16 Nov 2026
- **Keputusan**: Tidak ada gerbang verifikasi, approval berlapis, pre-commit hook, atau CI yang memblokir di HQ. Setiap sub-agen memeriksa sendiri checklist "selesai" di file agennya. Pemeriksaan mekanis (`node scripts/cek-hq.mjs`) dijalankan sukarela.
- **Alasan**: Developer solo tidak butuh pemeriksa dari orang lain. Gerbang di `inzta-hq` lahir dari kebutuhan klien dan tim.
- **Ditolak**: Pasangan pembuat-pemeriksa wajib, ambang skor keyakinan, gerbang per tahap pipeline.
- **Konsekuensi**:
  - Mata kedua tetap tersedia bila diminta (misalnya `/code-review` bawaan Claude Code), tidak wajib.
  - Setiap temuan agen wajib berbukti (`file:baris` atau URL) dan berlabel **terbukti** atau **dugaan**.
  - Tindakan yang tidak bisa dibatalkan (rilis ke toko, hapus data produksi, keluar uang) tetap ditanyakan dulu. Ini perilaku dasar, bukan gerbang.

### K-016 · Perangkat acuan Android dan target 30 fps
- **Tanggal**: 17 Nov 2026
- **Keputusan**: Perangkat acuan Android adalah Infinix Hot 11 Play (Helio G35, GPU PowerVR GE8320, RAM 4 GB, layar 720×1640, Android 11). Target: **konsisten 30 fps** selama animasi page-curl. Diukur di build profile. Lolos bila ≥95% frame (UI dan raster) ≤33,3 ms selama gestur buka halaman, dan tidak ada frame >50 ms setelah shader dipanaskan.
- **Alasan**: Ditetapkan pemilik 17 Nov 2026 ("infinix hot 11 play, target konsisten 30fps"). Spesifikasi perangkat dan perilaku renderer dari `docs/riset/2026-11-17-perangkat-dan-stack.md`: di SoC MediaTek/PowerVR, Flutter kemungkinan memakai Impeller OpenGLES, bukan Vulkan.
- **Ditolak**:
  - 60 fps (asumsi kerja sebelumnya): terlalu tinggi untuk GPU kelas bawah dan tidak diminta pemilik.
  - Perangkat acuan yang lebih kuat: tidak mewakili risiko #1 (Android kelas menengah ke bawah).
- **Konsekuensi**:
  - `FragmentProgram` di-precache sebelum halaman pertama dibuka. UV dibalik di shader untuk backend OpenGLES.
  - Backend renderer yang benar-benar dipakai dicatat dari log perangkat saat prototipe K-012.
  - iPhone (iOS 17+) tetap diukur, tetapi tidak menggantikan hasil di Hot 11 Play.
- **Menjawab**: Q-011

### K-017 · Pengguna 18+ di MVP, perlindungan privasi tingkat anak untuk semua
- **Tanggal**: 17 Nov 2026
- **Keputusan**:
  - Pengguna minimal **18 tahun**.
  - Verifikasi usia berlapis:
    1. deklarasi bulan-tahun lahir saat pendaftaran;
    2. sinyal usia dari platform bila tersedia: Apple Declared Age Range API, dan Google Play Age Signals API begitu tersedia global;
    3. jalur keberatan bila usia dinilai salah.
  - Karena verifikasi ini belum tentu dinilai memadai, **semua pengguna** mendapat pengaturan baku setara perlindungan anak (PP 17/2025 Ps. 22 ayat (4)):
    - akun privat baku;
    - tanpa geolokasi tepat;
    - tanpa pemrofilan: `Event` dicatat agregat, tanpa id pengguna;
    - tanpa dark pattern yang mendorong melonggarkan privasi atau memberi data lebih.
- **Alasan**:
  - Teks asli PP 17/2025 Ps. 1 angka 1 mendefinisikan anak sebagai belum 18 tahun. Pengguna 16–17 hanya boleh dilayani dengan persetujuan orang tua (opt-in 24 jam di usia 16, opt-out 6 jam di usia 17) dan kontrol orang tua lewat akun anak (PP Ps. 9, Ps. 21; Permenkomdigi 9/2026 Ps. 10, Ps. 29; UU PDP Ps. 25).
  - Beban itu setara "mode anak" yang ditolak K-001 untuk developer solo.
  - Deklarasi mandiri tidak disebut sebagai metode verifikasi di teks mana pun.
  - Jaring pengaman Ps. 22 ayat (4) murah karena sebagian besar sudah ada di spesifikasi.
  - Sumber: `docs/riset/2026-11-17-usia-pp-tunas-uu-pdp.md`.
- **Ditolak**:
  - 16+ dengan alur persetujuan dan kontrol orang tua: beban implementasi dan moderasi terlalu berat untuk MVP solo.
  - 18+ tanpa jaring pengaman: bila ada anak yang lolos verifikasi, layanan melanggar Ps. 18, 19, 22.
  - Tahun lahir saja sebagai verifikasi: tidak memakai teknologi sebagaimana diminta PP Ps. 22.
- **Konsekuensi**:
  - Target pengguna: Gen Z usia 18+. Gen Alpha tertua keluar dari target MVP. Visual tetap tidak boleh terasa kekanak-kanakan.
  - "Gerbang usia 16+ (tahun lahir)" di spesifikasi §4.1 tidak berlaku lagi; yang berlaku keputusan ini.
  - Sebelum rilis, wajib ada:
    - info batas usia (pop-up);
    - penilaian mandiri tingkat risiko beserta laporannya ke Komdigi (Permenkomdigi 9/2026 Ps. 4–5);
    - penilaian dampak pelindungan data pribadi;
    - mekanisme pelaporan.
  - Rinciannya di `docs/teknis/rilis.md`.
  - Metrik minat kamera terkunci (K-007) tetap ada, tetapi dihitung agregat per kamera, bukan per akun.
  - Bukan nasihat hukum: periksakan ke konsultan hukum sebelum rilis. 16+ boleh ditinjau ulang setelah MVP lewat keputusan baru.
- **Menggantikan**: K-001
- **Menjawab**: Q-001, Q-002

### K-018 · Simpan hasil verifikasi usia, bukan tahun lahir
- **Tanggal**: 17 Nov 2026
- **Keputusan**: Bulan-tahun lahir hanya diproses di perangkat saat pendaftaran, lalu dibuang. Supabase hanya menyimpan `ageVerificationMethod` (`self_declared` atau `platform_signal`) dan `ageVerifiedAt`. Tidak ada kolom tahun lahir.
- **Alasan**: Data verifikasi hanya untuk verifikasi dan dihapus setelah selesai (PP 17/2025 Ps. 22 ayat (3) huruf e–f). Pemrosesan harus terbatas dan spesifik (UU PDP Ps. 27). Dengan batas 18+ (K-017), tidak perlu tahu kapan pengguna genap 18.
- **Ditolak**:
  - Menyimpan `birth_year` seperti §5 spesifikasi: melebihi kebutuhan.
  - Menyimpan tanggal genap 18: hanya perlu bila ada pengguna di bawah 18.
- **Konsekuensi**: Pemetaan field `User` di glosarium bagian 4 berubah: `birthYear` diganti `ageVerificationMethod` dan `ageVerifiedAt`.
- **Menjawab**: Q-010

### K-019 · Path foto asli hanya disimpan di perangkat
- **Tanggal**: 17 Nov 2026
- **Keputusan**: `localOriginalPath` hanya ada di drift (SQLite perangkat) dan tidak pernah dikirim ke Supabase. Tabel Postgres `finding` tidak punya kolom `local_original_path`. Di perangkat lain, temuan ditampilkan dari cutout dan thumbnail saja.
- **Alasan**: Path perangkat tidak berguna di perangkat lain dan membocorkan struktur folder. Foto asli memang tidak diunggah (spesifikasi §4.9, K-010).
- **Ditolak**: Menyinkronkan path. Mengunggah foto asli: bertentangan dengan §4.9 dan menaikkan biaya storage.
- **Konsekuensi**: Model drift dan Postgres untuk `Finding` berbeda satu field. Sinkronisasi wajib menyaring field ini.
- **Menjawab**: Q-003

### K-020 · Taksonomi kategori v1: 9 kategori dari label ML Kit
- **Tanggal**: 17 Nov 2026
- **Keputusan**:
  - Kategori: `sign` (papan nama dan tulisan), `food`, `drink`, `vehicle`, `animal`, `plant`, `building` (bangunan dan monumen), `object` (barang), dan `other` (lainnya).
  - Pemetaan 174 label ML Kit ada di `data/categories.json`.
  - Aturan pemilihan:
    1. ambil label di atas ambang 0,5 (bawaan ML Kit) dan urutkan menurut confidence di kode;
    2. pilih label terpetakan tertinggi yang bukan "lemah"; label lemah hanya dipakai bila tidak ada label terpetakan lain;
    3. seri dipecah dengan `tieBreakOrder`;
    4. tanpa label terpetakan → `other`.
  - `other` tidak dipakai misi dan lencana.
- **Alasan**:
  - Label map resmi punya 430 label berbahasa Inggris, tanpa label teks, papan nama, mural, atau pohon (`docs/riset/2026-11-17-label-mlkit-kategori.md`).
  - Sembilan kategori menutup contoh di spesifikasi §4.3 dan objek kota Indonesia.
  - Minuman dipisah karena budaya jajan dan ngopi memberi banyak bahan misi.
- **Ditolak**:
  - Kategori `fashion` (pakaian yang dikenakan): mendorong pengguna memotret orang lain. Aksesori (tas, topi, sepatu, kacamata) masuk `object`.
  - Delapan kategori dengan minuman digabung ke makanan: misi jadi kurang beragam.
  - Text Recognition v2 untuk papan nama sejak MVP: menambah model sekitar 4 MB per arsitektur dan satu proses lagi. Dievaluasi setelah uji di perangkat.
- **Konsekuensi**:
  - Label orang (Person, Selfie, Baby), alkohol (Wine, Alcohol), dan dokumen pribadi (Receipt, Passport, Money) sengaja tidak dipetakan.
  - Kategori `sign` lemah di MVP.
  - `Landmark.category` memakai id yang sama.
  - Pemetaan diuji dengan foto kota nyata sebelum `data/categories.json` dianggap stabil; perubahan pemetaan cukup mengedit data, bukan keputusan baru.
- **Menjawab**: Q-004

### K-021 · Palet dan tipografi v1
- **Tanggal**: 17 Nov 2026
- **Keputusan**:
  - Warna:
    - kertas `#F3EEE4` (dasar), `#FBF8F2` (lembar), `#DCD3C3` (garis), `#E6D6A3` (selotip);
    - tinta `#1F1C19` dan `#5F584F`;
    - aksen merah muda tinta stempel `#C2385F` dan biru pulpen `#2F5D8C`;
    - galat `#B42318`, berhasil `#2E7652`.
  - Font: Fraunces (display), Plus Jakarta Sans (teks UI), Caveat (tulisan tangan). Ketiganya berlisensi OFL.
  - Spasi kelipatan 4 px, radius kartu 6 px, rotasi penempatan maksimal ±4°.
  - Nilainya ada di `data/design-tokens.json` v1.0.0.
- **Alasan**:
  - Mengikuti spesifikasi §2: dasar kertas netral, warna ramai dibawa konten.
  - Merah muda dipakai sebagai aksen, bukan dasar, untuk mengakomodasi selera pengguna muda (riset 16 Nov) tanpa terasa kekanak-kanakan.
  - Semua pasangan teks di atas kertas lolos WCAG AA (≥4,5; dihitung 17 Nov 2026).
  - Plus Jakarta Sans buatan Tokotype (Indonesia).
  - Lisensi dicek di `google/fonts` METADATA.pb.
- **Ditolak**:
  - Merah muda sebagai warna dasar: berisiko terasa kekanak-kanakan.
  - Palet neon atau gelap: bertentangan dengan nuansa kertas.
  - Font sistem bawaan: tidak memberi karakter zine.
- **Konsekuensi**:
  - Durasi page-curl tetap placeholder sampai prototipe K-012 diukur.
  - `City.accentColor` per kota diisi saat kurasi.
- **Menjawab**: Q-007

### K-022 · Kota MVP: Bandung
- **Tanggal**: 17 Nov 2026
- **Keputusan**: Kota pertama yang dikurasi (20–30 landmark) adalah **Bandung**.
- **Alasan**: Spesifikasi sudah memakai Bandung sebagai contoh stempel ("Bandung 23/100"). Kotanya padat landmark ikonik dalam radius yang bisa dijalani, dan punya budaya kuliner serta jalanan yang kaya bahan temuan bebas.
- **Ditolak**:
  - Jakarta: terlalu luas untuk 20–30 landmark yang terasa "lengkap".
  - Yogyakarta: kandidat kuat kedua, tetapi tidak dipakai di contoh spesifikasi.
- **Konsekuensi**:
  - Asumsi yang belum dicek: pemilik bisa menyurvei Bandung langsung (spesifikasi §4.4). Bila tidak, ganti lewat keputusan baru sebelum survei dimulai.
  - Kota lain tetap berfungsi tanpa kurasi.
- **Menjawab**: Q-005

### K-023 · Nama aplikasi: Kliping Kota
- **Tanggal**: 17 Nov 2026
- **Keputusan**: Nama aplikasi di toko: **Kliping Kota**. Nama kode `potret` tetap dipakai di repo, kode, dan dokumen internal.
- **Alasan**: Menggambarkan konsep (potong, tempel, koleksi per kota) dalam bahasa Indonesia. Tidak ada aplikasi bernama sama di hasil teratas App Store dan Google Play (`docs/riset/2026-11-17-nama-suara-zona-aman.md`).
- **Ditolak**:
  - "Kliping": sudah dipakai aplikasi lain di kedua toko.
  - "Jepret": dipakai aplikasi foto di Google Play.
  - "Potret", "Tempel", "Tempelan": kata umum yang sulit menonjol.
  - "Gunting": terasa kekanak-kanakan.
  - "Klise": bermakna "basi".
  - "Sudut": sulit ditemukan lewat pencarian.
- **Konsekuensi**:
  - Sebelum mendaftar akun pengembang atau merek: cek PDKI (belum dicek), domain, dan akun media sosial. Bila bentrok, ganti lewat keputusan baru.
  - Bundle ID ditetapkan saat `app/` dibuat.
  - Spesifikasi v1 masih menulis "nama aplikasi belum ada"; yang berlaku keputusan ini.
- **Menjawab**: Q-006

### K-024 · Suara: rekam sendiri, cadangan CC0/Pixabay, semua tercatat
- **Tanggal**: 17 Nov 2026
- **Keputusan**:
  - Suara buka halaman dan suara shutter diutamakan **direkam sendiri** (foley).
  - Cadangan hanya Freesound CC0 atau Pixabay, yang diolah di dalam aplikasi.
  - Lisensi CC BY, CC BY-NC, dan sumber tanpa lisensi jelas dilarang.
  - Setiap file suara dicatat di `data/sounds.json` (sumber, URL, pembuat, lisensi).
- **Alasan**:
  - Suara ikut di video share yang diunggah pengguna ke media sosial. Lisensi CC BY mewajibkan kredit di setiap video, dan NC melarang pemakaian komersial.
  - Pixabay memperingatkan sistem deteksi otomatis media sosial bisa membisukan video.
  - Rekaman sendiri bebas dari masalah lisensi dan sekaligus menjadi identitas suara.
  - Sumber: `docs/riset/2026-11-17-nama-suara-zona-aman.md`.
- **Ditolak**: CC BY (kewajiban kredit ikut ke setiap video pengguna); musik atau efek dari aplikasi lain.
- **Konsekuensi**: `data/sounds.json` dan skemanya dibuat sekarang (masih kosong). `Camera.shutterSound` merujuk file yang tercatat di sana.
- **Menjawab**: Q-008

### K-025 · Pembelian lewat RevenueCat
- **Tanggal**: 17 Nov 2026
- **Keputusan**:
  - Pembelian kosmetik (kamera, tema) memakai RevenueCat (`purchases_flutter`) dengan App User ID = UUID pengguna Supabase.
  - Webhook RevenueCat diterima Supabase Edge Function, yang menulis tabel `Entitlement`.
  - Item dijual sebagai non-consumable.
- **Alasan**:
  - Gratis sampai US$2,5 rb MTR, lalu 1%.
  - Menghapus kebutuhan membangun validasi receipt, restore, dan refund sendiri; untuk developer solo itu pekerjaan terbesar `in_app_purchase`.
  - Sumber: `docs/riset/2026-11-17-perangkat-dan-stack.md`.
- **Ditolak**: `in_app_purchase` saja: perlu backend verifikasi, kredensial Play/App Store, dan Pub/Sub sendiri.
- **Konsekuensi**:
  - Integrasi dikerjakan saat toko dibuka (K-007 tetap).
  - Saat itu cek ulang harga dan versi SDK (syarat non-consumable di Android).
- **Menjawab**: Q-009

### K-026 · Nama repo tetap `potret-hq`
- **Tanggal**: 17 Nov 2026
- **Keputusan**: Repo tidak diganti nama sekarang. Ditinjau ulang saat rilis toko pertama.
- **Alasan**:
  - Nama kode `potret` tetap dipakai internal (K-023).
  - Mengganti nama repo menyentuh clone, sesi cloud, dan tautan, sementara nama publik belum dicek ke PDKI.
  - GitHub mengalihkan nama lama, jadi penggantian nanti tetap murah.
- **Ditolak**: Mengganti sekarang ke `potret` atau `kliping-kota`.
- **Konsekuensi**: Tidak ada perubahan. Akhiran "-hq" dibiarkan walau repo juga akan berisi kode (K-013).
- **Menjawab**: Q-012

### K-027 · Riverpod 3 dan struktur folder per fitur
- **Tanggal**: 17 Nov 2026
- **Keputusan**:
  - State management dan dependency injection: `flutter_riverpod` 3.x, provider ditulis manual tanpa `riverpod_generator`. Drift menjadi satu-satunya pemakai code generation.
  - Struktur:
    - `app/lib/core/`
    - `app/lib/data/` (repositori per entitas, drift dan Supabase)
    - `app/lib/features/<modul>/{ui,state}/`
  - Modul mengikuti glosarium seperti di `docs/teknis/arsitektur.md`.
- **Alasan**:
  - Satu alat untuk state dan DI, aktif dirawat (3.5.0, 6 Nov 2026), dan berstatus Flutter Favorite.
  - Struktur sejalan dengan panduan arsitektur resmi Flutter: UI per fitur, data per tipe.
  - Sumber: `docs/riset/2026-11-17-perangkat-dan-stack.md`.
- **Ditolak**:
  - `flutter_bloc`: boilerplate lebih banyak, rilis terakhir Mei 2025.
  - `provider` + `ChangeNotifier`: DI dan state terpisah.
  - `riverpod_generator`: menambah beban code generation.
- **Konsekuensi**: Konvensi rinci ditulis di `app/CLAUDE.md` saat `app/` dibuat.
- **Menjawab**: Q-013

### K-028 · Arti angka di stempel kota
- **Tanggal**: 17 Nov 2026
- **Keputusan**:
  - "Bandung 23/100" berarti **23 temuan** pengguna di kota itu dari **target 100** (`City.findingTarget`, default 100).
  - Bila melewati target, angka pertama tetap naik (contoh "123/100").
  - Progres landmark ditampilkan terpisah di halaman pembatas ("Landmark 4/25").
- **Alasan**: Kota kurasi hanya punya 20–30 landmark, jadi "/100" tidak cocok sebagai jumlah landmark. Target temuan berlaku juga untuk kota yang belum dikurasi.
- **Ditolak**:
  - Persentase kelengkapan: sulit dijelaskan bila melewati 100.
  - Jumlah landmark: tidak cocok dengan angka 100.
- **Konsekuensi**: Field `findingTarget` ditambahkan ke `data/cities.json` dan skemanya. Kartu share, halaman pembatas, dan lencana memakai definisi ini.
- **Menjawab**: Q-014

### K-029 · Kota MVP: Sukabumi
- **Tanggal**: 17 Nov 2026
- **Keputusan**: Kota pertama yang dikurasi (target 20–30 landmark) adalah **Kota Sukabumi**. Bandung menjadi kandidat kota kurasi kedua setelah MVP (kota kurasi tambahan memang ditunda, spesifikasi §8).
- **Alasan**:
  - Pemilik berdomisili di Kota Sukabumi (17 Nov 2026). Spesifikasi §4.4 meminta kota yang bisa disurvei langsung, dan K-022 sudah menyebut Bandung harus diganti bila syarat itu tidak terpenuhi.
  - Bandung sekitar 3 jam sekali jalan dari Sukabumi tanpa kereta langsung, jadi tidak cocok untuk survei berulang.
  - Kota Sukabumi punya sekitar 21 objek diduga cagar budaya (2023), ditambah bangunan publik dan museum.
  - Kota domisili juga memudahkan uji kategori dengan foto nyata (K-020) dan uji lapangan di Infinix Hot 11 Play (K-016).
  - Sumber: `docs/riset/2026-11-17-kota-mvp-sukabumi.md`.
- **Ditolak**:
  - Bandung: terlalu jauh untuk survei rutin; tetap jadi kandidat kedua.
  - Kabupaten Sukabumi (Geopark Ciletuh, Pelabuhan Ratu): objeknya tersebar jauh dan tidak cocok dengan konsep bab per kota.
- **Konsekuensi**:
  - `data/cities.json` mendapat entri Sukabumi (belum dikurasi). Contoh Bandung–Gedung Sate tetap sebagai entri contoh.
  - Bila kurasi menemukan kurang dari 20 landmark yang layak di dalam Kota Sukabumi, catat sebagai Q- baru. Jangan menambah objek dari luar batas kota diam-diam.
  - Contoh "Bandung 23/100" di spesifikasi dan acuan tetap sah sebagai contoh format.
- **Menggantikan**: K-022

### K-030 · Suara sintesis sendiri boleh dipakai dan dicatat
- **Tanggal**: 18 Nov 2026
- **Keputusan**: Suara yang disintesis sendiri lewat skrip, tanpa bahan pihak ketiga, boleh dipakai di aplikasi. Suara seperti ini dicatat di `data/sounds.json` dengan `source` = `synth`, `license` = `own`, `url` = `null`, dan path skrip pembuatnya disebut di `meta.note` atau di skrip itu sendiri. Rekaman foley tetap diutamakan (K-024).
- **Alasan**:
  - K-024 mewajibkan setiap file suara tercatat, tetapi enum `source` di skema hanya berisi `foley`, `freesound`, dan `pixabay`. Placeholder buka halaman prototipe K-012 jadi tidak bisa dicatat.
  - Sintesis sendiri tidak membawa kewajiban lisensi atau kredit, dan aman dari deteksi otomatis media sosial (alasan yang sama dengan K-024).
  - Prototipe K-012 butuh suara sekarang, sebelum rekaman foley ada.
- **Ditolak**:
  - Mencatat placeholder hanya di `meta.note`: melanggar semangat K-024 (setiap file suara tercatat per entri).
  - Prototipe tanpa suara sampai rekaman ada: suara termasuk lingkup K-012.
  - Memakai Freesound CC0 sebagai placeholder: sah menurut K-024, tetapi tetap butuh pengecekan lisensi per file, sedangkan sintesis tidak.
- **Konsekuensi**:
  - `data/schema/sounds.schema.json`: enum `source` ditambah `synth`.
  - `data/sounds.json`: entri `page-turn-placeholder` (`app/assets/sounds/page-turn-placeholder.wav`, dibuat oleh `app/tool/make_page_turn_sound.py`).
  - Placeholder tetap diganti rekaman foley sebelum rilis, kecuali ada keputusan baru yang menetapkan suara sintesis sebagai versi final.
- **Menjawab**: Q-016

### K-031 · Opsi editor v5 masuk MVP, tepi bawaan Die-cut
- **Tanggal**: 18 Nov 2026
- **Keputusan**:
  - **Sampul**: 8 template (Kobalt, Koran, Jendela, Peta trayek, Perangko, Tinta, Kliping, Karcis), 1–3 stiker temuan per template, dan **set hiasan** buatan sendiri (Karcis, Pos, Coretan; 12 hiasan) yang posisinya diatur template. Penempatan bebas di sampul tetap ditunda (spesifikasi §8).
  - **Halaman**:
    - 4 tepi stiker: putih, tanpa, gunting, bingkai.
    - 6 tinta keterangan: Tinta `#121212`, Kobalt `#3048FF`, Sepia `#6B4226`, Merah cap `#B42318`, Magenta `#C2185B`, Hijau `#276B4A`. Semuanya ≥ 4,5:1 di kertas buku dan selotip.
    - 6 motif selotip, 4 posisi selotip, 4 kertas latar (polos, garis, titik, grid), dan 6 gaya halaman siap pakai.
    - Tombol **Acak tata letak**.
  - **Acak dan K-005**: Acak hanya dijalankan pengguna. Halaman tetap berstatus `isManuallyArranged`, keterangan tidak berubah, dan hasilnya bisa diurungkan. Sistem tetap tidak pernah mengacak sendiri.
  - **Hapus temuan** (permanen, termasuk cutout di cloud, dengan konfirmasi) terpisah dari **Lepas dari halaman** (temuan tetap ada).
  - **Rapikan potongan**:
    - tiga mode: Kuas (Tambah/Hapus, kaca pembesar), Gunting poligon, dan Tepi;
    - lima gaya tepi: Tanpa, Die-cut, Guntingan, Zigzag, Sobek; tebal S/M/L;
    - **gaya tepi bawaan: Die-cut putih**.
- **Alasan**:
  - Pemilik menilai editor sebelumnya kurang variatif dan meminta semua opsi hasil riset masuk MVP (18 Nov 2026).
  - Riset menunjukkan pola "pilihan terkurasi supaya hasil selalu bagus" (preset, palet terbatas, tombol acak) di aplikasi kolase dan buku foto (`docs/riset/2026-11-18-editor-kolase-variatif.md`).
  - Laso poligon dan tepi guntingan/zigzag tidak ditemukan di aplikasi konsumen, jadi keduanya menjadi pembeda (`docs/riset/2026-11-18-ux-potong-latar-dan-gunting.md`).
  - Die-cut putih adalah tepi yang paling dikenal (pola stiker iOS dan Photoroom) dan paling bersih di latar apa pun.
  - Hiasan dibuat sendiri karena hanya itu yang bebas kredit dan cocok tema (`docs/riset/2026-11-18-stiker-hiasan-lisensi.md`).
- **Ditolak**:
  - MVP minimal (hanya opsi berprioritas "wajib" dari riset; Gunting, Guntingan, Zigzag, Sobek, Acak, dan hiasan ditunda): pemilik ingin hasil akhir lebih variatif sejak awal.
  - Guntingan sebagai tepi bawaan: lebih khas, tetapi kurang dikenal dan lebih berat dirender. Tetap tersedia sebagai pilihan.
  - Stiker hiasan dari pustaka luar (OpenMoji, Twemoji, Streamline, emoji): wajib kredit atau melanggar daftar "jangan" v5. Sumber CC0 museum hanya dipakai sebagai acuan bentuk.
- **Konsekuensi**:
  - Spesifikasi v1 §4.3 (hanya kuas manual) dan §4.5 (sampul = template + nama + stiker) diperluas oleh keputusan ini; teks spesifikasi tidak diedit.
  - Glosarium perlu istilah baru (K-014):
    - tepi stiker `edgeStyle` (`none`/`dieCut`/`snipped`/`pinking`/`torn`) dan `edgeWidth`;
    - motif selotip;
    - tinta keterangan;
    - kertas latar;
    - gaya halaman;
    - stiker hiasan;
    - `templateId` di `Book.cover`.
  - Hiasan buatan sendiri dicatat seperti suara (K-024/K-030): data/decorations.json (usulan) dengan lisensi `own`, dikerjakan `desainer-visual`/`kurator-katalog`.
  - Skema drift dan Supabase untuk `Placement` dan `Book.cover` perlu kolom baru (`arsitek-flutter`, `backend-supabase`). Rincian batas atur manual dan isi sampul masih di Q-020 dan Q-021.
  - Risiko performa di Infinix Hot 11 Play (K-016) harus diukur sebelum dikunci: tepi Zigzag/Sobek/Guntingan, kaca pembesar, dan kertas bermotif. Tepi dirender sekali saat simpan, bukan per frame (`animasi-buku`, `kamera-cutout`).
  - Rupa visual opsi-opsi ini mengikuti arah v5, yang masih menunggu Q-017. Bila arah visual berubah, daftar opsinya tetap berlaku.
- **Menjawab**: Q-022

### K-032 · Kartu share MVP: 4 gaya wajib, sisanya bertahap
- **Tanggal**: 18 Nov 2026
- **Keputusan**:
  - **MVP (wajib)**:
    - gaya 1 Halaman Kliping, 2 Video Buka Halaman, 3 Stiker Temuan, 4 Temuan Tunggal;
    - format Story 9:16, Video 9:16, dan Stiker transparan (PNG);
    - chip warna (Kobalt, Tinta, Lime, Kertas, warna Kategori) dan tombol **Acak**;
    - tujuan berurutan WhatsApp, Instagram Stories (API lapisan latar dan lapisan stiker), TikTok (Share Kit), Simpan ke galeri, Lainnya (share sheet). Di MVP tombol WhatsApp membuka WhatsApp lewat share sheet/intent biasa;
    - kalimat privasi di dekat tombol: "Hanya nama kota yang ikut. Lokasi dan EXIF dihapus.";
    - titik masuk menentukan gaya bawaan: Sukses → Temuan Tunggal, Buku → Halaman Kliping.
  - **Bagus (sesudah MVP, prioritas pertama)**: gaya 5 Kartu Pos Kota, 6 Sukabumi-ku dalam 4, 7 Label Pemburu (menunggu Q-024), 8 Tonggak Stempel (cap 25/50/100 dengan aksen emas `#E0A526`); format Feed 3:4; jalur khusus WhatsApp Status bila API-nya terkonfirmasi.
  - **Nanti**: gaya 9 Cuci Cetak Mingguan, 10 Tambah Punyamu (Q-024), carousel, Rekap Tahunan, tautan web penerima (spesifikasi §8).
  - Di layar Bagikan MVP, gaya dan format yang belum tersedia **tidak ditampilkan** (bukan ditampilkan terkunci).
  - **Aturan semua gaya**: stempel kota dan watermark "Kliping Kota · <kamera>" selalu ada dan tidak bisa dimatikan; lokasi hanya nama kota (K-011); tanpa progres landmark (K-028); tanpa nama landmark sampai Q-018 diputuskan; EXIF/GPS dihapus. Di atas warna kategori, cap memakai tinta `#121212`.
  - **Larangan**: tidak ada hadiah, lencana, atau konten yang ditukar dengan berbagi; tidak ada hitung mundur palsu; tidak ada tujuan yang dipilih otomatis; tidak ada posting atas nama pengguna; setelah berbagi, kembali ke layar asal tanpa ajakan berbagi lagi.
- **Alasan**:
  - Pemilik mengikuti usulan prioritas riset (18 Nov 2026): `docs/riset/2026-11-18-kartu-share-viral.md` bagian "Prioritas MVP".
  - Gaya 1–2 sudah diwajibkan spesifikasi §4.8; gaya 3–4 berbiaya rendah dan paling dekat dengan inti aplikasi (stiker temuan). Empat gaya × lima warna × Acak sudah memberi variasi tanpa menambah beban render di Infinix Hot 11 Play (K-016).
  - WhatsApp dipakai 92,7% pengguna internet Indonesia (GWI, lihat riset), jadi diletakkan pertama.
- **Ditolak**:
  - Semua 10 gaya di MVP: menambah kerja render dan uji, sedangkan gaya 9–10 bergantung pada misi (§4.6) dan gaya 7 masih menunggu tinjauan privasi.
  - Satu gaya saja (spesifikasi asli): pemilik menilai kartu share adalah bagian terpenting untuk menarik pengguna dan harus bervariasi.
  - Menampilkan gaya yang belum tersedia sebagai "terkunci": terasa seperti iming-iming dan menambah kebisingan pilihan.
- **Konsekuensi**:
  - Spesifikasi v1 §4.8 (gambar dan video 9:16) diperluas dengan format Stiker transparan, chip warna, Acak, dan 4 gaya; teks spesifikasi tidak diedit.
  - `docs/desain/acuan/kartu-share.md` perlu diperbarui untuk 4 gaya MVP setelah Q-017 diputuskan (`desainer-visual`).
  - Glosarium perlu istilah baru (K-014): gaya kartu share (`shareStyle`: `bookPage`/`pageFlipVideo`/`sticker`/`singleFinding`), varian warna (`shareColorway`), format (`shareFormat`: `story`/`sticker`/`video`).
  - Render kartu dan video share (encoder native, tanpa FFmpegKit, K-003) dikerjakan `animasi-buku`; integrasi Instagram Stories dan TikTok Share Kit perlu dicek status API-nya oleh `peneliti` sebelum implementasi.
  - Mockup kanvas tetap menggambar 10 gaya sebagai arah jangka panjang.
- **Menjawab**: Q-023

### K-033 · Syarat privasi kartu share: Label Pemburu dipilih pengguna
- **Tanggal**: 19 Nov 2026
- **Keputusan**:
  - **Label Pemburu** (gaya 7) hanya dalam varian **dipilih pengguna**:
    - pengguna memilih sendiri kategorinya dari daftar 9 kategori, dengan jumlah temuan di samping tiap kategori dan tanpa pilihan yang sudah terpilih;
    - jumlah dihitung di perangkat hanya saat gaya ini dibuka;
    - hasilnya tidak disimpan, tidak disinkronkan, tidak masuk `Event`, dan tidak dipakai untuk misi, rekomendasi, atau notifikasi;
    - julukan hanya dibentuk dari 9 id kategori (K-020), tidak pernah dari label ML Kit mentah;
    - nadanya tidak mengejek.
    - Versi julukan otomatis dari kategori dominan **tidak dibuat**.
  - **Tambah Punyamu** (gaya 10) boleh dengan syarat: tanpa hadiah untuk berbagi atau untuk teman yang ikut, tanpa teks keterangan bawaan, dibagikan lewat share sheet dengan penerima dipilih pengguna, tanpa username, kode rujukan, penghitung peserta, atau hitung mundur. Judul misi tidak boleh mengajak memotret orang, plat nomor, atau tempat berbahaya.
  - **Cuci Cetak Mingguan** (gaya 9) muncul setelah pekan berakhir, tanpa hari dan jam; rentang tanggal bisa dimatikan.
  - **Semua kartu share**:
    - username tidak tampil secara baku;
    - tanpa jam, dan tanggal paling rinci per pekan;
    - metadata lokasi dihapus dari PNG, JPG, dan MP4, dan penghapusan ini diuji per format;
    - kalimat privasi di layar Bagikan menjadi: "Hanya nama kota yang ikut. Lokasi dan EXIF dihapus. Cek isi foto: plat nomor, nomor rumah, wajah."
  - **Batas K-011**: K-011 mengatur data lokasi buatan aplikasi. Isi foto (plat nomor, nomor rumah, papan nama) adalah tanggung jawab pengguna, dibantu pengingat di layar Bagikan dan alat Rapikan potongan.
- **Alasan**:
  - Tinjauan `penasihat-privasi` (18 Nov): julukan otomatis dari kategori dominan kemungkinan termasuk pemrofilan menurut PP 17/2025 Ps. 19 ayat (4) beserta penjelasannya, sedangkan K-017 menjanjikan tanpa pemrofilan untuk semua pengguna. Varian dipilih pengguna tidak menyimpulkan apa pun dari riwayat secara otomatis.
  - Kalimat privasi lama di K-032 terlalu menenangkan karena isi foto tetap bisa membuka lokasi.
  - Pemilik mengikuti rekomendasi (19 Nov 2026). Rincian: `docs/riset/2026-11-18-tinjauan-privasi-kartu-share.md`.
- **Ditolak**:
  - Label Pemburu otomatis: risiko pemrofilan.
  - Menerima risiko setelah konsultasi hukum: biaya dan ketidakpastian tidak sebanding untuk satu gaya kartu.
  - Menunda Label Pemburu sepenuhnya: varian dipilih pengguna tetap memberi daya tarik label identitas tanpa pemrofilan.
- **Konsekuensi**:
  - Prioritas gaya tetap mengikuti K-032 (gaya 7 sesudah MVP, gaya 9–10 nanti). Kalimat privasi di K-032 diganti oleh kalimat di atas; isi K-032 yang lain tetap.
  - Mockup Label Pemburu dan layar Bagikan diperbarui (layar pilih kategori, kalimat privasi baru, tanpa username).
  - Uji metadata per format masuk checklist rilis (`animasi-buku` untuk video, `kamera-cutout` untuk gambar).
- **Menjawab**: Q-024

### K-034 · Toko di luar MVP; struktur jual kosmetik dan katalog 9 kamera
- **Tanggal**: 19 Nov 2026
- **Keputusan**:
  - **K-007 tetap**: MVP tanpa toko. Etalase kamera MVP menampilkan 4 kamera gratis dan 3 kamera "Segera hadir" (Hujan, Kilat, Layar Tancap) dengan tombol "Kabari saya" yang hanya mencatat minat (`Event`), tanpa notifikasi.
  - **Katalog kamera**: gratis Saku 35 (bawaan), Kotak Pos, Koran, Pagi; berbayar setelah toko dibuka Hujan, Kilat, Layar Tancap, Studio Foto, Warung. Setiap kamera punya overlay bodi sendiri yang memenuhi layar kamera, efek warna (LUT), dan suara rana sendiri. Semua bodi dirancang sendiri tanpa merek.
  - **Saat toko dibuka (di luar MVP)**, yang dijual hanya kosmetik, sekali bayar, non-consumable (K-025), terikat akun:
    - kamera satuan, harga rencana Rp29.000 (Hujan, Kilat, Warung) dan Rp39.000 (Layar Tancap, Studio Foto);
    - paket tema buku (2 template sampul, 6 hiasan, 2 motif selotip, 1 kertas latar), harga rencana Rp19.000;
    - **Pas Kolektor** sekali bayar, harga rencana Rp149.000: semua kamera dan paket tema, termasuk yang terbit setelah membeli.
    - Kamera berbayar bisa dicoba dulu (bodi dan efek) sebelum dibeli; ada Pulihkan pembelian di Toko dan Profil.
  - **Tetap gratis untuk semua**: memotret, hapus latar dan Rapikan, buku dan editornya (K-031), semua kota dan landmark, misi dan lencana, semua kartu share, 4 kamera gratis, sinkronisasi.
  - **Tidak dipakai**: iklan, langganan, kotak acak/gacha, koin atau mata uang virtual, kuota hapus latar, hapus watermark berbayar, hadiah untuk berbagi, harga coret, hitung mundur, pilihan berbayar yang sudah terpilih lebih dulu, notifikasi promo.
  - **Nanti (calon)**: cetak buku fisik, dibayar di luar IAP (barang fisik).
  - Desain toko dibuat lengkap sekarang agar siap dieksekusi saat toko dibuka.
- **Alasan**:
  - Pemilik mengikuti rekomendasi (19 Nov 2026): toko di luar MVP, tetapi halamannya disiapkan.
  - Patokan pasar App Store Indonesia: kamera satuan Rp19–59rb, paket semua Rp179–299rb; pembeli IN/SEA termasuk yang paling jarang membayar (`docs/riset/2026-11-18-monetisasi-kosmetik.md`), jadi harga dibuat terjangkau dan semua fitur inti tetap gratis.
  - Rp25rb bukan titik harga App Store yang teramati; Rp19rb dan Rp29rb ada.
- **Ditolak**:
  - Toko sejak MVP: bertentangan dengan fokus K-007 (membuktikan produk disukai dulu).
  - Langganan: konversi rendah di IN/SEA dan terasa tidak sebanding untuk kosmetik; risiko dark pattern perpanjangan otomatis (Kepmenkomdigi 142/2026 EK06).
  - Gacha, koin, dan hadiah berbagi: dark pattern dan berbobot risiko di Kepmenkomdigi 142/2026.
  - Hapus watermark berbayar: watermark adalah jalur pertumbuhan dan wajib di spesifikasi §4.8.
- **Konsekuensi**:
  - `data/cameras.json` diisi 9 kamera (aset masih placeholder, `sku` null, 3 kamera `isLocked`; Studio Foto dan Warung belum tampil di MVP).
  - Glosarium perlu istilah: paket tema (`ThemePack`), Pas Kolektor (`CollectorPass`), coba dulu (`tryOn`).
  - Spesifikasi §4.2 (3–4 skin gratis, 2–3 terkunci) terpenuhi: 4 gratis, 3 terkunci.
  - Harga adalah harga rencana; cek ulang titik harga App Store dan Play sebelum toko dibuka.
  - Sebelum toko dibuka, `penasihat-privasi` menilai Kepmenkomdigi 142/2026 (EK04 dark pattern pembelian, EK05 pembayaran tanpa verifikasi orang tua). Potongan Pas Kolektor bagi pembeli satuan belum diputuskan (Q-026).
- **Menjawab**: Q-025

### K-035 · Arah visual v5 "Karcis & Kliping"
- **Tanggal**: 19 Nov 2026
- **Keputusan**:
  - Arah visual aplikasi mengikuti v5 "Karcis & Kliping" (`docs/desain/usulan-v5-karcis-kliping.md`):
    - UI digambar seperti barang cetakan: karcis berlubang, cap pos kota, dan coretan stabilo;
    - temuan tampil sebagai stiker ilustrasi bergaya cetak saring;
    - buku berupa kertas.
  - **Warna**:
    - UI putih `#FFFFFF`;
    - Kobalt `#3048FF` untuk aksi;
    - Lime `#D4F25C` hanya untuk stabilo dan penanda;
    - Tinta `#121212` dan `#5B5B66`;
    - kertas buku `#F6F5F1`, kertas redup `#EDEDF0`, selotip `#EBE8DC`;
    - galat `#B42318`.
  - **9 warna kategori** (menjawab Q-019): Bangunan `#FF8A5B`, Makanan `#FF6FA3`, Kendaraan `#FFD84D`, Tanaman `#7FD6A6`, Papan nama `#9DB4FF`, Minuman `#5ED1E0`, Hewan `#C7A6FF`, Barang `#E0C39A`, Lainnya `#D6D6DC`. Teks di atasnya selalu memakai Tinta. Label kategori selalu ikon + teks dengan garis tinta, karena warna kategori < 3:1 terhadap putih.
  - **Huruf**: Anybody (display, lebar 50–150), Plus Jakarta Sans (UI), Nanum Pen Script (keterangan di buku). Ketiganya OFL.
  - **Bentuk**: radius 0/2/4, tanpa bayangan UI, target sentuh ≥ 48 px, kontras teks ≥ 4,5:1.
  - **Gerak**: satu momen gerak, "Cap!", saat temuan ditempel.
  - Uji 5 pengguna (`docs/riset/2026-11-18-kritik-v3-dan-rencana-uji.md`) dijalankan sebelum rilis sebagai pemeriksaan mutu, bukan gerbang (K-015).
- **Alasan**:
  - Pemilik menolak v1–v3 dan menilai v4 "masih AI slop". v5 dibangun dari audit aksesibilitas WCAG 2.2, riset aplikasi berkarakter, dan diagnosis AI slop (riset 18 Nov).
  - Seluruh alur v5 sudah dibuat sebagai mockup dan lolos cek kontras otomatis.
  - Pemilik mengikuti rekomendasi (19 Nov 2026).
- **Ditolak**:
  - Palet kertas hangat dan aksen merah muda K-021 (v1–v3): dinilai kalem dan generik oleh pemilik.
  - v4 "Pop Kota": terasa seperti UI kit generik.
  - Menunggu uji 5 pengguna sebelum memutuskan: menahan kode dan token, padahal uji tetap bisa mengoreksi detail sesudahnya.
- **Konsekuensi**:
  - `data/design-tokens.json` naik ke v2.0.0 dengan nilai di atas; `docs/desain/arah-visual.md` dan `docs/desain/acuan/` diperbarui.
  - Fraunces dan Caveat tidak dipakai lagi.
  - `City.accentColor` Sukabumi memakai Kobalt sampai kurator punya dasar warna kota. Syarat warna kota: putih di atasnya ≥ 4,5 dan Lime di atasnya ≥ 3.
  - Spasi kelipatan 4 px dan rotasi penempatan otomatis maksimal ±4° dari K-021 tetap berlaku.
- **Menggantikan**: K-021
- **Menjawab**: Q-017, Q-019

### K-036 · Kartu share tanpa nama landmark dan progres landmark
- **Tanggal**: 19 Nov 2026
- **Keputusan**: Kartu share dan video share tidak menampilkan nama landmark, nama tempat lain, maupun progres landmark. Lokasi hanya nama kota. Judul kartu adalah keterangan buatan pengguna, atau nama kategori bila keterangannya kosong.
- **Alasan**:
  - Nama tempat membuka lokasi lebih rinci daripada kota (K-011) dan bisa membentuk pola jejak di kartu yang tersebar publik.
  - K-028 menaruh progres landmark di halaman pembatas, bukan di kartu share.
  - Keterangan buatan pengguna sudah memberi karakter pada kartu.
  - Pemilik mengikuti rekomendasi (19 Nov 2026).
- **Ditolak**: Menampilkan nama landmark karena lebih menarik: risikonya privasi, dan kartu sudah bervariasi lewat 10 gaya (K-032).
- **Konsekuensi**: Nama landmark tetap tampil di dalam aplikasi (Temuan, halaman landmark), dan buku teman menampilkan nama kota saja (K-011).
- **Menjawab**: Q-018

### K-037 · Rincian editor halaman dan sampul
- **Tanggal**: 19 Nov 2026
- **Keputusan**:
  - **Atur manual stiker** (K-005, K-031):
    - putar 2° per ketukan, batas ±15° (tata letak otomatis tetap ±4°);
    - ukuran 60–150% dari slot template;
    - geser 4 dp per ketukan, minimal 50% stiker tetap di dalam halaman;
    - urungkan minimal 20 langkah sampai Simpan;
    - semua gerakan punya tombol, tidak hanya seret (WCAG 2.5.7).
  - **Kolom baru `Placement`**:
    - `tapePosition` (`none`/`oneCorner`/`twoCorners`/`top`);
    - `tapePattern` (6 motif selotip K-031);
    - `noteInk` (`ink`/`cobalt`/`sepia`/`stampRed`/`magenta`/`green`, K-031);
    - `hasFrame` (bingkai putih di sekeliling stiker).
  - **Tepi stiker** satu sistem dengan Rapikan potongan (K-031): `Finding.edgeStyle` (`none`/`dieCut`/`snipped`/`pinking`/`torn`, bawaan `dieCut`) dan `Finding.edgeWidth` (`s`/`m`/`l`). Mengubah tepi di editor halaman mengubah temuan itu di semua tempat.
  - **Kolom baru `Page`**: `paperStyle` (`plain`/`lined`/`dotted`/`grid`) dan `stylePresetId` (6 gaya halaman K-031).
  - **Lepas dari halaman** menghapus `Placement`, sedangkan `Finding` tetap ada. Temuan tanpa `Placement` masuk baki "Belum ditempel" di editor halaman dan bab kotanya. Tata letak otomatis tidak menempelkannya lagi; pengguna yang menempelkan kembali.
  - **Isi `Book.cover`**:
    - `templateId` (8 template K-031, ditambah template dari paket tema setelah toko dibuka);
    - `title` maksimal 24 karakter, dengan aturan perkecil atau turun baris per template;
    - `findingIds`: 1–3 temuan berurutan (urutan pilih = posisi);
    - `decorationSetId` (set hiasan K-031).
    - Penempatan bebas di sampul tetap ditunda (spesifikasi §8).
- **Alasan**:
  - Batas menjaga halaman tetap rapi tanpa mengurangi kebebasan.
  - Menyatukan dua daftar tepi K-031 (tepi stiker di halaman dan gaya tepi di Rapikan) menghindari dua sistem yang bertentangan.
  - Pemilik mengikuti rekomendasi (19 Nov 2026).
- **Ditolak**:
  - Putar dan geser bebas tanpa batas: halaman mudah berantakan, dan gerak seret saja tidak aksesibel.
  - Tepi berbeda per halaman: satu temuan bisa tampil dengan dua tepi, membingungkan, dan perlu dua kali render.
  - Temuan yang dilepas otomatis ditempel ulang: melanggar K-005, karena sistem tidak pernah mengatur ulang pilihan pengguna.
- **Konsekuensi**: Glosarium dan skema drift/Supabase mendapat kolom baru (`arsitek-flutter`, `backend-supabase`). Pilihan "bingkai" dari K-031 menjadi `Placement.hasFrame`, bukan gaya tepi.
- **Menjawab**: Q-020, Q-021

### K-038 · Harga Pas Kolektor tetap dan julukan Label Pemburu
- **Tanggal**: 19 Nov 2026
- **Keputusan**:
  - **Pas Kolektor** satu harga untuk semua, tanpa potongan bagi yang sudah membeli satuan. Layarnya menulis terang nilai yang belum dimiliki pengguna, supaya ia bisa menilai sendiri apakah lebih hemat membeli satuan. Ditinjau ulang bila ada keluhan setelah toko dibuka.
  - **Julukan Label Pemburu** per id kategori (K-020, K-033):

    | id | Julukan |
    |---|---|
    | `building` | Pengamat Bangunan |
    | `food` | Pemburu Jajanan |
    | `vehicle` | Pencatat Kendaraan |
    | `plant` | Pengumpul Tanaman |
    | `sign` | Pemburu Papan Nama |
    | `drink` | Pemburu Minuman |
    | `animal` | Sahabat Hewan Jalanan |
    | `object` | Kolektor Benda Acak |
    | `other` | Pencatat Serba-serbi |

  - Kartu boleh menampilkan jumlah temuan milik pengguna sendiri untuk kategori yang dipilihnya (mis. "4 papan nama tertempel di buku"), tanpa perbandingan dengan pengguna lain, persentase, atau peringkat.
- **Alasan**:
  - Harga per pengguna untuk produk non-consumable yang sama tidak tersedia di App Store dan Play. Potongan butuh SKU terpisah dan logika tambahan, terlalu berat untuk developer solo di rilis toko pertama.
  - Julukan bernada netral dan sedikit jenaka menghindari "Pemburu Lainnya" yang janggal.
  - Angka milik sendiri adalah ringkasan pengguna atas kontennya sendiri, bukan peringkat, sedangkan perbandingan antar-pengguna bisa termasuk pemrofilan (K-033).
  - Pemilik mengikuti rekomendasi (19 Nov 2026).
- **Ditolak**:
  - Potongan Pas Kolektor bagi pembeli satuan: rumit di toko aplikasi.
  - Pola "Pemburu <kategori>" untuk semua id: janggal untuk Barang dan Lainnya.
- **Konsekuensi**:
  - Julukan disimpan di `data/categories.json` (`shareLabel`).
  - Mockup `V5PasKolektor` sudah sesuai.
- **Menjawab**: Q-026, Q-027

### K-039 · Jalur teknis tujuan share di MVP
- **Tanggal**: 20 Nov 2026
- **Keputusan**:
  - **Instagram Stories**: platform channel sendiri yang tipis (Kotlin + Swift) mengikuti dokumen Meta "Sharing to Stories": intent `com.instagram.share.ADD_TO_STORY` di Android, `instagram-stories://share` + pasteboard di iOS. Tanpa paket pihak ketiga dan tanpa Facebook SDK. Memakai Meta App ID milik aplikasi (`source_application`).
  - **TikTok**: di MVP lewat intent Android (`ACTION_SEND` + `setPackage` ke `com.zhiliaoapp.musically`, cadangan `com.ss.android.ugc.trill`) dan share sheet di iOS. TikTok Share Kit dipasang setelah aplikasi terbit dan lolos review TikTok. Bagian "TikTok (Share Kit)" di K-032 diganti oleh butir ini; bagian lain K-032 tetap berlaku.
  - **WhatsApp**: intent Android dengan `setPackage("com.whatsapp")`, iOS lewat share sheet. Jalur Share to Status (`wa.me/status`) tidak dipakai di MVP karena belum terdokumentasi resmi.
  - **Simpan dan Lainnya**: `share_plus` dan penyimpanan galeri biasa.
  - **Metadata**: EXIF/GPS dan metadata lain dibuang saat berkas kartu share dibuat (PNG, JPG, MP4), tidak diserahkan ke share sheet atau aplikasi tujuan (K-033). Diuji per format sebelum rilis.
  - **Gaya Stiker Temuan** ke tujuan tanpa lapisan stiker (WhatsApp, TikTok, Lainnya, Simpan) dikirim sebagai PNG transparan apa adanya, sesuai format "Stiker transparan" K-032.
- **Alasan**:
  - Review TikTok Share Kit mensyaratkan aplikasi sudah terbit di toko dan ada video demo, jadi Share Kit tidak mungkin siap saat rilis MVP. TikTok sendiri mendokumentasikan jalur intent Android tanpa client key.
  - Paket Flutter untuk Instagram Stories yang dirawat menarik Facebook SDK di iOS dan sempat tidak dirilis 2 tahun; kode sendiri kecil dan mudah diaudit untuk K-033.
  - Tidak ada sumber yang menyatakan share sheet menghapus EXIF dari berkas buatan aplikasi.
  - Sumber: `docs/riset/2026-11-20-api-share-instagram-tiktok-whatsapp.md`. Diputuskan atas wewenang yang diberikan pemilik (20 Nov 2026: "lakukan sesuai rekomendasi").
- **Ditolak**:
  - `appinio_social_share` untuk semua tujuan: memasang Facebook SDK di iOS, WhatsApp iOS hanya teks, riwayat rilis tidak teratur.
  - Share Kit TikTok di MVP: terhalang syarat review.
  - Menyembunyikan tombol TikTok sampai Share Kit siap: intent/share sheet sudah cukup untuk membuka TikTok dengan berkasnya.
- **Konsekuensi**:
  - Pemilik perlu membuat Meta App ID sebelum fitur Bagikan diuji di perangkat (langkah di riset). Kunci TikTok baru diurus setelah rilis.
  - Kartu Bagikan (§4.8) memakai jalur ini. Batas TikTok yang ambigu ("1100 px" untuk video Android, jumlah gambar minimum) diuji di perangkat.
  - Video Buka Halaman + stiker ke Instagram Stories belum terbukti: Q-028.
  - Pemilik akun developer Meta dan TikTok: Q-029.

### K-040 · Bundle ID `id.klipingkota.app`
- **Tanggal**: 20 Nov 2026
- **Keputusan**:
  - Android `applicationId`/`namespace` dan iOS `PRODUCT_BUNDLE_IDENTIFIER`: **`id.klipingkota.app`** (target tes iOS `id.klipingkota.app.RunnerTests`). Dipasang di `app/` sekarang.
  - Domain yang dianjurkan untuk dibeli pemilik: **klipingkota.id** (utama) dan **klipingkota.com** (pelindung). Pembelian dilakukan pemilik sendiri karena .id butuh identitas pemilik dan ini pengeluaran uang (CLAUDE.md aturan 11).
  - Nama "Kliping Kota" (K-023) tetap dipakai.
- **Alasan**:
  - WIPO Global Brand Database (data DGIP sampai 30 Okt 2026) tidak memuat merek berkata "kliping"; yang terdekat KELILINGKOTA (kelas 43), klip.id (kelas 42), dan Ternak Klip (kelas 35).
  - Tidak ada aplikasi "Kliping Kota" atau ID `id.klipingkota.*` di App Store dan Google Play.
  - Semua domain `klipingkota.*` (.com, .id, .app, .co.id, .my.id, .net, .org) belum terdaftar per 20 Nov 2026.
  - Pola reverse-DNS cocok dengan domain .id yang dianjurkan. `id.potret.app` ditolak karena potret.id milik pihak lain.
  - Bundle ID tidak terlihat pengguna, jadi bila nama publik kelak harus diganti karena merek, ID ini tetap bisa dipakai.
  - Sumber: `docs/riset/2026-11-20-cek-nama-kliping-kota.md`. Diputuskan atas wewenang yang diberikan pemilik (20 Nov 2026: "lakukan sesuai rekomendasi").
- **Ditolak**:
  - `com.klipingkota.app`: sah, tetapi tidak lebih unggul untuk pasar Indonesia.
  - Menunggu domain terbeli dulu: ID belum mengikat sampai unggahan pertama ke toko, dan pemasangan sekarang menghindari migrasi kode nanti.
- **Konsekuensi**:
  - PDKI tidak bisa dicek dari sesi cloud (diblokir Imperva). Pemilik mengecek PDKI langsung di peramban (kata "kliping", "kliping kota", "klipingkota"; kelas 9, 35, 41, 42) dan handle Instagram/Threads @klipingkota. Bila bentrok, nama publik diganti lewat keputusan baru; bundle ID ditinjau hanya bila klipingkota.id gagal dimiliki sebelum unggahan pertama ke toko.
  - Daya pembeda "Kliping Kota" sebagai merek ditanyakan ke konsultan KI bila pemilik mau mendaftarkan merek (masuk konsultasi hukum di kartu kepatuhan).
  - APK prototipe lama (`id.potret.prototype`) terpasang terpisah dari build baru.
- **Menjawab**: Q-015

### K-041 · Aturan kurasi landmark Kota Sukabumi
- **Tanggal**: 20 Nov 2026
- **Keputusan**:
  - Entri contoh Bandung dan Bandung–Gedung Sate **dihapus** dari `data/cities.json`. Kalimat "Contoh Bandung–Gedung Sate tetap sebagai entri contoh" di konsekuensi K-029 tidak berlaku lagi; bagian lain K-029 tetap (Bandung kandidat kota kurasi kedua).
  - Sukabumi menjadi `isCurated: true` setelah **minimal 20 landmark** lolos survei lapangan dan bertanda `verified: true`. Kandidat yang gagal survei (tidak publik, sudah hilang, titik tidak bisa dipastikan) dihapus dari data, bukan dibiarkan tak terverifikasi.
  - **Landmark berdekatan**: bila posisi sesaat berada di dalam dua radius atau lebih, aplikasi menanyakan landmark yang titiknya paling dekat. Radius boleh 30–50 m untuk kawasan rapat (alun-alun), asal tidak tumpang tindih, dan wajib diuji di lokasi dengan Infinix Hot 11 Play.
  - **Sebaran** landmark mengikuti letak objek yang layak. Kecamatan tanpa landmark tidak diisi objek yang dipaksakan; temuan bebas dan misi tetap berlaku di seluruh kota.
- **Alasan**:
  - `data/README.md` dan kartu kurasi mewajibkan entri contoh dihapus sebelum data dipakai; entri itu tidak dipakai skrip mana pun.
  - Ambang 20 sama dengan batas bawah target 20–30 landmark (spesifikasi §4.4, K-029).
  - Titik terdekat adalah aturan paling sederhana dan bisa dijelaskan ke pengguna; tiga landmark di sekitar alun-alun hanya berjarak 69–112 m.
  - Sumber: `docs/riset/2026-11-20-landmark-kota-sukabumi.md`. Diputuskan atas wewenang yang diberikan pemilik (20 Nov 2026: "lakukan sesuai rekomendasi").
- **Ditolak**:
  - Mempertahankan entri contoh Bandung: berisiko ikut terbaca aplikasi.
  - `isCurated: true` hanya setelah semua kandidat lolos: kandidat yang gagal survei akan menahan bab kota tanpa alasan.
  - Menampilkan pilihan semua landmark yang radiusnya kena: menambah langkah di layar Temuan untuk kasus yang jarang.
- **Konsekuensi**:
  - Pemilik menyurvei 21 kandidat memakai checklist di riset 20 Nov, lalu menandai `verified: true` per landmark yang lolos.
  - Kartu deteksi kota (§4.4) memakai aturan titik terdekat.

### K-042 · Fondasi UI v5: modul `home`, komponen bersama, font utuh
- **Tanggal**: 23 Nov 2026
- **Keputusan**:
  - Modul baru **`app/lib/features/home/`** untuk Beranda dan kerangka navigasi (`AppShell`, navigasi bawah 5 tab). Beranda membaca provider modul lain; modul lain tidak mengimpor `home`. Struktur K-027 tetap, ditambah satu modul ini.
  - Komponen bersama v5 tinggal di `app/lib/core/widgets/`: `AppButton`, `Ticket` (karcis berlubang), `CityStamp` (cap pos kota), `Highlight`/`HighlightedText` (coretan stabilo), `CategoryLabel`, `AppNavigationBar`, `AppIcon`. Ikon digambar dari path SVG mockup v5 lewat pengurai kecil (`core/graphics/svg_path.dart`), tanpa paket ikon atau SVG.
  - Id kategori di Dart bernama **`CategoryId`** (`Category` bentrok dengan anotasi bawaan Flutter). Nilainya tetap id di `data/categories.json`.
  - **Nanum Pen Script dibundel utuh** (±3,2 MB), tidak di-subset seperti usulan v5 §3.2. Lisensinya memuat *Reserved Font Name* "Nanum", dan subset adalah versi modifikasi yang wajib diganti nama.
  - Cap pos kota untuk sementara digambar vektor bersih. Efek tinta tidak rata menyusul sebagai `stampAsset` PNG per kota (usulan v5 §3.4).
- **Alasan**:
  - Beranda tidak milik satu modul glosarium: ia menggabungkan progres kota, misi, dan temuan. Menaruhnya di modul tersendiri menghindari modul fitur saling mengimpor UI.
  - Mengganti nama font hanya untuk menghemat ±3 MB menambah beban lisensi; keputusan ukuran aplikasi bisa diambil nanti.
  - Diputuskan atas wewenang yang diberikan pemilik (20 Nov 2026: "lakukan sesuai rekomendasi").
- **Ditolak**:
  - Beranda di `core/`: `core` tidak boleh bergantung pada fitur.
  - Paket `flutter_svg` untuk ikon: menambah dependensi untuk 16 ikon garis sederhana.
- **Konsekuensi**:
  - `docs/teknis/arsitektur.md` §2 dan `app/CLAUDE.md` mencatat modul `home` dan komponen bersama.
  - Stiker di Beranda memakai aset contoh (`app/assets/demo/`) sampai `FindingRepository` ada.

### K-043 · Id hiasan, motif selotip, dan kertas latar
- **Tanggal**: 23 Nov 2026
- **Keputusan**:
  - Nilai `Placement.tapePattern`: `plain` (Polos), `striped` (Garis), `grid` (Grid), `halftone` (Raster), `ticket` (Karcis), `text` (Teks).
  - Nilai `Book.cover.decorationSetId`: `ticket` (Karcis), `post` (Pos), `scribble` (Coretan). Masing-masing 4 hiasan; daftar dan urutannya di `data/decorations.json`.
  - `Page.paperStyle` tetap `plain`/`lined`/`dotted`/`grid` (K-037).
  - Hiasan "Cap Sukabumi" di mockup menjadi **Cap pos** umum, tanpa nama kota dan tanpa tanggal. Cap kota yang sebenarnya digambar aplikasi (`CityStamp`).
  - Aset dibuat oleh skrip `app/tool/make_decorations.py` (sumber `script`, lisensi `own`), sebagai SVG dasar tanpa teks, filter, atau pattern. Grain dan bayangan ditambahkan aplikasi.
- **Alasan**:
  - Nilai ini disimpan di drift dan Supabase, jadi harus tetap sejak awal.
  - Aset statis berisi nama satu kota tidak berlaku untuk kota lain; tanggal di hiasan bertentangan dengan semangat K-033.
  - SVG dasar bisa dirender `flutter_svg`/`vector_graphics` tanpa kejutan, dan skrip membuat aset bisa dibuat ulang bila arah visual berubah.
  - Diputuskan atas wewenang yang diberikan pemilik (20 Nov 2026: "lakukan sesuai rekomendasi").
- **Ditolak**:
  - Hiasan cap berisi nama kota: harus dibuat ulang per kota.
  - SVG dengan `<text>` dan filter tinta seperti mockup: bergantung font sistem dan tidak didukung renderer SVG Flutter.
- **Konsekuensi**:
  - `data/decorations.json` + skema; `cek-hq` memeriksa jumlah (12/6/4), isi set, dan keberadaan file.
  - Editor halaman dan sampul (kartu terpisah) perlu renderer SVG; paket dipilih saat kartu itu dikerjakan.

### K-044 · Format aset kamera: overlay, layout, LUT, ilustrasi etalase
- **Tanggal**: 26 Nov 2026
- **Keputusan**:
  - **Overlay** (`overlay.png`): bodi kamera layar penuh 1170×2532 (3× kanvas acuan 390×844), jendela bidik transparan. Tombol tidak digambar di overlay; aplikasi menggambarnya sebagai widget asli (bisa diakses pembaca layar) di posisi `layout.json`. Papan nama kamera tercetak di bodi; aplikasi menambah judul "Kamera <nama>" untuk pembaca layar.
  - **Layout** (`layout.json`, field baru `Camera.layout`): kanvas acuan, persegi jendela bidik dan radiusnya, persegi 9 kontrol (tutup, lampu kilat, penghitung, Timer, Zoom, Balik, temuan terakhir, rana, Ganti kamera), gaya kontrol per kamera, kekuatan butir, dan `stretchBand`. Layar yang lebih tinggi/pendek dari 390×844 hanya meregang pita itu (sisi jendela bidik yang lurus); atas dan bawah bodi tetap.
  - **LUT** (`lut.png`): 3D 64³ dalam 512×512, 8×8 petak 64×64; petak ke-b = biru b, di dalam petak x = merah, y = hijau. Butir bukan bagian LUT (`layout.json` `effect.grain`, digambar shader).
  - **Ilustrasi etalase** (`shelf.png`, field baru `Camera.shelfImage`): tampak depan 640×440 transparan untuk 7 kamera yang tampil di MVP.
  - **Catatan efek** (field baru `Camera.effectName`): teks di etalase ("CCD hangat", "Warna pop cerah", "Hitam-putih kasar", "Pastel pudar"); null untuk kamera berbayar sampai kartu Toko.
  - Aset dibuat dari mockup v5 lewat `app/tool/render_camera_art.cjs` (Chromium) dan `app/tool/make_camera_assets.py`; sumber bodi dan ilustrasi disimpan di `app/tool/camera_src/`.
  - Tombol lampu kilat Saku 35 dipindah ke x=262: di mockup tertimpa penghitung film.
- **Alasan**:
  - Tombol sebagai widget memenuhi target sentuh, label, dan status (K-035), dan bisa berubah (Timer, Zoom, penghitung) tanpa membuat ulang gambar.
  - Layar ponsel berbeda rasio (Infinix 720×1640 lebih tinggi dari kanvas acuan); meregang seluruh gambar akan membuat rana dan lensa lonjong.
  - LUT 64³ dalam petak 8×8 adalah format umum shader seluler dan cukup halus untuk kurva warna yang dipakai.
  - Diputuskan atas wewenang yang diberikan pemilik (20 Nov 2026: "lakukan sesuai rekomendasi").
- **Ditolak**:
  - Overlay dengan tombol tercetak: tidak aksesibel dan tidak bisa menunjukkan status.
  - Overlay terpisah per rasio layar: berlipat ganda per kamera.
  - LUT 33³ dalam strip: lebih kasar, tidak ada keuntungan ukuran berarti.
- **Konsekuensi**:
  - `data/cameras.json` dan skemanya mendapat `layout`, `shelfImage`, `effectName`; `cek-hq` memeriksa file aset kamera gratis dan ilustrasi etalase.
  - Kartu Kamera berbodi membaca `layout.json`, menerapkan LUT dan butir lewat shader, dan mengukur pratinjau ≥ 30 fps di Infinix Hot 11 Play.
  - Suara rana menunggu kartu Rekam suara.

### K-045 · Kamera berbodi: Event agregat, pengaturan lokal, izin, dan suara rana sementara
- **Tanggal**: 9 Des 2026
- **Keputusan**:
  - **`Event`** disimpan sebagai hitungan agregat: `name`, `itemId`, `day` (`yyyy-MM-dd`), `count`; tanpa id pengguna dan tanpa jam. Nama peristiwa berupa daftar tertutup di kode; yang pertama `cameraNotifyInterest` ("Kabari saya", K-034). Disimpan di drift dulu (Supabase ditahan).
  - **Pengaturan lokal** (`local_settings`, kunci–nilai, tidak tersinkron) menyimpan kamera terakhir dipakai.
  - **Izin**: aplikasi hanya meminta `CAMERA`. `RECORD_AUDIO`, `WRITE_EXTERNAL_STORAGE`, dan `READ_EXTERNAL_STORAGE` yang dibawa paket `camera` dibuang di manifest; pratinjau dibuat tanpa audio. iOS hanya `NSCameraUsageDescription`.
  - **Foto dari rana** disimpan di folder sementara aplikasi dan dihapus bila tidak dijadikan temuan. Sampai kartu Hapus latar selesai, rana membuka layar sementara yang menampilkan foto lalu menghapusnya saat ditutup.
  - **Suara rana** 4 kamera gratis sementara disintesis sendiri (`app/tool/make_shutter_sounds.py`, K-030), tercatat di `data/sounds.json`; diganti rekaman di kartu Rekam suara.
  - **Efek**: LUT dan butir lewat `ImageFilter.shader` bila Impeller tersedia; selain itu perkiraan matriks warna tanpa butir. Butir berganti ±15 kali per detik.
- **Alasan**:
  - Hitungan per hari tanpa id dan jam tetap menjawab "kamera mana yang diminati" tanpa membuka pola pemakaian per orang (K-017, PP 17/2025 Ps. 19).
  - Izin yang tidak dipakai tetap harus dideklarasikan di Play Data safety dan membuat pengguna curiga.
  - Kamera bisa dicoba di perangkat sekarang tanpa menunggu rekaman suara dan hapus latar.
  - Diputuskan atas wewenang yang diberikan pemilik (20 Nov 2026: "lakukan sesuai rekomendasi").
- **Ditolak**:
  - Mencatat setiap ketukan dengan waktu: lebih dari yang dibutuhkan.
  - `shared_preferences` untuk kamera terpilih: menambah paket, padahal drift sudah ada.
- **Konsekuensi**:
  - Skema drift versi 2 (tabel `events`, `local_settings`), dengan migrasi dari versi 1 yang diuji.
  - Pengukuran pratinjau ≥ 30 fps di Infinix Hot 11 Play dilakukan pemilik dengan APK profile.
  - Glosarium: field `Event` ditetapkan.
