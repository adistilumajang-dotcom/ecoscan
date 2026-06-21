import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/report.dart';
import 'route_map_screen.dart';

class ReportDetailScreen extends StatelessWidget {
  final String? imagePath;

  /// Bytes foto, dipakai saat aplikasi berjalan di WEB (imagePath
  /// akan null di web karena dart:io.File tidak tersedia di sana).
  final Uint8List? imageBytes;

  final PolutionCategory category;
  final String address;
  final String gpsCoords;
  final String timestamp;
  final int xpEarned;

  // Koordinat untuk tombol "Lihat Rute di Peta"
  final double userLat;
  final double userLng;
  final double targetLat;
  final double targetLng;

  const ReportDetailScreen({
    super.key,
    required this.imagePath,
    this.imageBytes,
    required this.category,
    required this.address,
    required this.gpsCoords,
    required this.timestamp,
    required this.userLat,
    required this.userLng,
    required this.targetLat,
    required this.targetLng,
    this.xpEarned = 15,
  });

  static const _green = Color(0xFF1B6B3A);

  static const Map<PolutionCategory, String> _labels = {
    PolutionCategory.solidWaste: 'Sampah Padat',
    PolutionCategory.liquidWaste: 'Limbah Cair',
    PolutionCategory.airPollution: 'Polusi Udara',
  };

  IconData _categoryIcon(PolutionCategory cat) {
    switch (cat) {
      case PolutionCategory.solidWaste:
        return Icons.delete_outline;
      case PolutionCategory.liquidWaste:
        return Icons.water_drop_outlined;
      case PolutionCategory.airPollution:
        return Icons.air;
    }
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey[500]),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Menentukan widget foto yang ditampilkan:
  // - Web: pakai imageBytes lewat Image.memory
  // - Non-web: pakai imagePath lewat Image.file
  // - Kalau keduanya kosong: tampilkan ikon placeholder
  Widget _buildImage() {
    if (kIsWeb && imageBytes != null) {
      return Image.memory(imageBytes!, fit: BoxFit.cover, width: double.infinity);
    }
    if (!kIsWeb && imagePath != null) {
      return Image.file(File(imagePath!), fit: BoxFit.cover, width: double.infinity);
    }
    return const Icon(Icons.image_outlined, size: 48, color: Colors.grey);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        title: const Text('Detail Laporan', style: TextStyle(fontSize: 16)),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Foto laporan
          Stack(
            children: [
              Container(
                height: 220,
                width: double.infinity,
                color: Colors.grey[300],
                child: _buildImage(),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Sedang Diproses',
                    style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kategori + XP
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(_categoryIcon(category), color: _green),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _labels[category]!,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '+$xpEarned XP diperoleh',
                            style: const TextStyle(
                              fontSize: 12,
                              color: _green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _infoRow(Icons.place_outlined, 'Lokasi', address),
                      const Divider(height: 1),
                      _infoRow(Icons.location_on_outlined, 'Koordinat GPS', gpsCoords),
                      const Divider(height: 1),
                      _infoRow(Icons.access_time, 'Waktu Laporan', timestamp),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RouteMapScreen(
                            userLat: userLat,
                            userLng: userLng,
                            targetLat: targetLat,
                            targetLng: targetLng,
                            address: address,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Lihat Rute di Peta'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}