import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/report.dart' as model;

/// State global sederhana (tanpa backend) untuk menyimpan progres user
/// seperti jumlah laporan dan poin, supaya bisa diakses & di-update
/// dari halaman manapun (misal CameraScreen) dan otomatis tercermin
/// di halaman lain (misal StatisticsScreen, ProfileScreen, RiwayatLaporanScreen).
class AppState extends ChangeNotifier {
  AppState._internal();

  static final AppState instance = AppState._internal();

  int totalReports = 0;
  int totalPoints = 0;
  String? lastReportImagePath;

  /// Versi web dari lastReportImagePath (di web tidak ada path file).
  Uint8List? lastReportImageBytes;

  /// Hitungan laporan BERFOTO yang benar-benar dikirim di sesi ini,
  /// terpisah dari totalReports (yang masih ikut angka data contoh).
  int sessionPhotoReports = 0;

  /// Daftar laporan yang benar-benar dikirim user di sesi ini.
  /// Dipakai oleh RiwayatLaporanScreen untuk menampilkan riwayat.
  /// Catatan: ini baru tersimpan di memori (hilang saat app ditutup).
  /// Kalau butuh permanen, ini perlu di-upgrade ke SharedPreferences/DB.
  final List<model.Report> sessionReports = [];

  /// Dipanggil setiap kali user berhasil mengirim laporan baru.
  /// [report] opsional — kalau diisi, laporan lengkap ikut tersimpan
  /// ke sessionReports supaya muncul di Riwayat Laporan.
  /// [imageBytes] dipakai khusus saat berjalan di WEB (lihat catatan
  /// di model Report mengenai kenapa imagePath saja tidak cukup).
  void addReport({
    int xp = 15,
    String? imagePath,
    Uint8List? imageBytes,
    model.Report? report,
  }) {
    totalReports += 1;
    totalPoints += xp;
    if (imagePath != null) {
      lastReportImagePath = imagePath;
      sessionPhotoReports += 1;
    }
    if (imageBytes != null) {
      lastReportImageBytes = imageBytes;
      sessionPhotoReports += 1;
    }
    if (report != null) {
      // Taruh laporan terbaru di paling atas
      sessionReports.insert(0, report);
    }
    notifyListeners();
  }
}