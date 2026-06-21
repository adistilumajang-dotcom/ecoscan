# EcoScan - Aplikasi Pelaporan Lingkungan

Aplikasi Flutter untuk pelaporan pencemaran lingkungan di Sidoarjo, Jawa Timur.

## Fitur

- 🏠 **Beranda** — Peta interaktif laporan aktif + daftar laporan terbaru
- 📷 **Kamera + Geo-tag** — Foto laporan dengan koordinat GPS otomatis
- 📊 **Statistik** — Grafik tren laporan & sistem level/XP
- 🏆 **Gamifikasi** — Badge pencapaian & poin EcoScan
- 👤 **Profil** — Riwayat laporan & pengaturan akun

## Struktur Proyek

```
lib/
├── main.dart              # Entry point + navigasi utama
├── models/
│   └── report.dart        # Model data laporan & user stats
├── screens/
│   ├── home_screen.dart   # Beranda
│   ├── camera_screen.dart # Kamera & Geo-tag
│   ├── camera_capture_screen.dart # Halaman kamera kustom (depan/belakang, tidak mirror)
│   ├── map_screen.dart    # Peta lengkap
│   ├── statistics_screen.dart # Statistik & gamifikasi
│   └── profile_screen.dart    # Profil pengguna
└── widgets/
    ├── report_card.dart   # Kartu laporan
    └── map_preview.dart   # Preview peta
```

## Setup & Instalasi

### Prasyarat
- Flutter SDK >= 3.0.0
- Android Studio / VS Code
- Android SDK (untuk Android) atau Xcode (untuk iOS)

### Langkah Instalasi

1. **Clone / copy project**
   ```bash
   cd ecoscan
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Jalankan aplikasi**
   ```bash
   flutter run
   ```

### Untuk Kamera & Lokasi (Android)

Tambahkan permission di `android/app/src/main/AndroidManifest.xml` (sudah ada di project ini):

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-feature android:name="android.hardware.camera" android:required="false" />
<uses-feature android:name="android.hardware.camera.front" android:required="false" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
```

Pastikan juga `minSdkVersion` di `android/app/build.gradle` minimal **21**.

Untuk Android 13+, tambahkan di `pubspec.yaml`:
```yaml
# Sudah ada di pubspec.yaml
permission_handler: ^11.1.0
camera: ^0.10.6
file_picker: ^8.1.2
image: ^4.2.0
```

### Untuk iOS

Tambahkan di `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>EcoScan membutuhkan akses kamera untuk foto laporan</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>EcoScan membutuhkan lokasi untuk geo-tag laporan</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>EcoScan membutuhkan akses galeri untuk pilih foto</string>
```

## Dependencies Utama

| Package | Fungsi |
|---------|--------|
| `camera` | Buka kamera asli, bisa switch kamera depan/belakang |
| `file_picker` | Pilih foto, gambar, atau file dari file explorer |
| `image` | Koreksi foto kamera depan agar tidak mirror/selfie |
| `geolocator` | Akses GPS/lokasi |
| `permission_handler` | Kelola izin runtime |
| `intl` | Format tanggal & angka |
| `fl_chart` | Grafik batang statistik |

> Catatan: `image_picker` sudah tidak dipakai lagi di `camera_screen.dart` (diganti `camera` + `file_picker`). Hapus dari `pubspec.yaml` hanya jika tidak dipakai di file lain (misalnya `profile_screen.dart`).

## Catatan

- Peta menggunakan simulasi (CustomPainter). Untuk peta nyata, integrasikan `google_maps_flutter` dengan API key Google Maps.
- Data laporan saat ini menggunakan data dummy. Untuk production, hubungkan ke REST API / Firebase.
- GPS coordinates ditampilkan sebagai simulasi. Aktifkan `geolocator` di `camera_screen.dart` untuk GPS nyata.
- Tombol lingkaran & kotak preview foto di `camera_screen.dart` membuka kamera asli lewat `camera_capture_screen.dart`. Tombol ikon galeri di pojok kiri bawah membuka file explorer asli lewat `file_picker`.
- Hasil foto dari kamera depan otomatis dikoreksi (flip horizontal) agar tidak tampil terbalik/mirror seperti efek selfie.

## Pengembangan Selanjutnya

- [ ] Integrasi Google Maps nyata
- [ ] Backend API (Firebase / REST)
- [ ] Push notifikasi laporan baru
- [ ] Sistem komentar & verifikasi laporan
- [ ] Export laporan ke PDF
- [ ] Leaderboard komunitas