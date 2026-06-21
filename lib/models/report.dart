import 'dart:typed_data';
import 'package:flutter/material.dart';
enum PolutionCategory { solidWaste, liquidWaste, airPollution }
enum ReportSeverity { critical, moderate, low }

class Report {
  final String id;
  final String title;
  final String location;
  final double distanceKm;
  final DateTime reportedAt;
  final ReportSeverity severity;
  final PolutionCategory category;
  final double latitude;
  final double longitude;
  String? imagePath;

  /// Bytes foto laporan, dipakai khusus saat aplikasi berjalan di WEB
  /// (di web, `dart:io.File` & `imagePath` tidak bisa dipakai untuk
  /// menampilkan gambar yang baru dipilih/difoto user).
  Uint8List? imageBytes;

  Report({
    required this.id,
    required this.title,
    required this.location,
    required this.distanceKm,
    required this.reportedAt,
    required this.severity,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.imagePath,
    this.imageBytes,
  });

  String get severityLabel {
    switch (severity) {
      case ReportSeverity.critical:
        return 'Kritis';
      case ReportSeverity.moderate:
        return 'Sedang';
      case ReportSeverity.low:
        return 'Rendah';
    }
  }

  Color get severityColor {
    switch (severity) {
      case ReportSeverity.critical:
        return const Color(0xFFD32F2F);
      case ReportSeverity.moderate:
        return const Color(0xFFF57C00);
      case ReportSeverity.low:
        return const Color(0xFF388E3C);
    }
  }

  String get categoryLabel {
    switch (category) {
      case PolutionCategory.solidWaste:
        return 'Sampah Padat';
      case PolutionCategory.liquidWaste:
        return 'Limbah Cair';
      case PolutionCategory.airPollution:
        return 'Polusi Udara';
    }
  }

  String get timeAgo {
    final diff = DateTime.now().difference(reportedAt);
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }
}

class UserStats {
  final int totalReports;
  final int totalPoints;
  final int totalBadges;
  final int currentXP;
  final int maxXP;
  final String levelTitle;
  final List<Badge> badges;
  final List<int> monthlyReports;

  const UserStats({
    required this.totalReports,
    required this.totalPoints,
    required this.totalBadges,
    required this.currentXP,
    required this.maxXP,
    required this.levelTitle,
    required this.badges,
    required this.monthlyReports,
  });
}

class Badge {
  final String name;
  final String emoji;
  final String description;
  final bool earned;

  const Badge({
    required this.name,
    required this.emoji,
    required this.description,
    required this.earned,
  });
}

// ---- Sample Data ----


final List<Report> sampleReports = [
  Report(
    id: '1',
    title: 'Sampah plastik — Jl. Raya Gedangan',
    location: 'Kec. Gedangan, Sidoarjo',
    distanceKm: 0.3,
    reportedAt: DateTime.now().subtract(const Duration(minutes: 12)),
    severity: ReportSeverity.critical,
    category: PolutionCategory.solidWaste,
    latitude: -7.4448,
    longitude: 112.7170,
  ),
  Report(
    id: '2',
    title: 'Limbah cair — Kali Porong',
    location: 'Kec. Porong, Sidoarjo',
    distanceKm: 1.2,
    reportedAt: DateTime.now().subtract(const Duration(hours: 1)),
    severity: ReportSeverity.moderate,
    category: PolutionCategory.liquidWaste,
    latitude: -7.5300,
    longitude: 112.7400,
  ),
  Report(
    id: '3',
    title: 'Asap pabrik — Kawasan Industri',
    location: 'Kec. Buduran, Sidoarjo',
    distanceKm: 2.5,
    reportedAt: DateTime.now().subtract(const Duration(hours: 3)),
    severity: ReportSeverity.moderate,
    category: PolutionCategory.airPollution,
    latitude: -7.4600,
    longitude: 112.7300,
  ),
  Report(
    id: '4',
    title: 'Tumpukan sampah — Pasar Larangan',
    location: 'Kec. Candi, Sidoarjo',
    distanceKm: 3.1,
    reportedAt: DateTime.now().subtract(const Duration(hours: 5)),
    severity: ReportSeverity.low,
    category: PolutionCategory.solidWaste,
    latitude: -7.4700,
    longitude: 112.7100,
  ),
];

const UserStats sampleUserStats = UserStats(
  totalReports: 24,
  totalPoints: 380,
  totalBadges: 0,
  currentXP: 380,
  maxXP: 500,
  levelTitle: 'Pemula Hijau',
  monthlyReports: [4, 2, 5, 3, 7, 6],
  badges: [],
);