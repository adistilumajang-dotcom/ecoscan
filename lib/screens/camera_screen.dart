import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart' show XFile;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/report.dart';
import '../services/app_state.dart'; // 👈 Mengimpor state global Laporan & Poin
import 'report_detail_screen.dart'; // 👈 Mengimpor halaman detail laporan
import 'camera_capture_screen.dart'; // 👈 Halaman kamera kustom (depan/belakang, tidak mirror)

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  // Untuk mobile/desktop: simpan File seperti biasa.
  File? _pickedFile;

  // Untuk web: File tidak bisa dipakai, jadi simpan bytes-nya di sini.
  Uint8List? _pickedBytes;

  PolutionCategory? _selectedCategory;
  bool _isSubmitting = false;

  // Simulasi data koordinat GPS Sidoarjo
  final double _currentLatitude = -7.4448;
  final double _currentLongitude = 112.7180;
  final String _gpsCoords = '-7.4448° S, 112.7180° E';
  final String _timestamp = '25 Mei 2026 · 09:42:47';
  final String _address = 'Kec. Gedangan, Sidoarjo';

  // Titik tujuan simulasi rute (dipakai juga oleh ReportDetailScreen)
  final double _targetLatitude = -7.4560;
  final double _targetLongitude = 112.7250;

  // Helper: cek apakah sudah ada foto yang dipilih (web atau non-web)
  bool get _hasImage => kIsWeb ? _pickedBytes != null : _pickedFile != null;

  // ===================== LINGKARAN / KOTAK PREVIEW -> KAMERA ASLI =====================
  Future<void> _openCamera() async {
    // Permission.camera tidak relevan/tidak didukung di web (browser yang
    // akan menampilkan dialog izin kameranya sendiri saat preview dibuka).
    if (!kIsWeb) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        _showSnack('Izin kamera dibutuhkan untuk mengambil foto.');
        return;
      }
    }

    final XFile? hasilFoto = await Navigator.push<XFile>(
      context,
      MaterialPageRoute(builder: (_) => const CameraCaptureScreen()),
    );

    if (hasilFoto == null) return;

    if (kIsWeb) {
      final bytes = await hasilFoto.readAsBytes();
      setState(() {
        _pickedBytes = bytes;
        _pickedFile = null;
      });
    } else {
      setState(() {
        _pickedFile = File(hasilFoto.path);
        _pickedBytes = null;
      });
    }
  }

  // ===================== KOTAK KIRI BAWAH -> FILE EXPLORER ASLI =====================
  Future<void> _pickFromFileExplorer() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: kIsWeb, // di web wajib true supaya `bytes` terisi
      );

      if (result == null) return;

      final pickedFile = result.files.single;

      if (kIsWeb) {
        if (pickedFile.bytes != null) {
          setState(() {
            _pickedBytes = pickedFile.bytes;
            _pickedFile = null;
          });
        } else {
          _showSnack('Gagal membaca file di web.');
        }
      } else {
        if (pickedFile.path != null) {
          setState(() {
            _pickedFile = File(pickedFile.path!);
            _pickedBytes = null;
          });
        } else {
          _showSnack('Gagal mendapatkan path file.');
        }
      }
    } catch (e) {
      _showSnack('Gagal membuka file explorer: $e');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // Dipanggil saat badge "GPS aktif" diklik.
  // Menampilkan detail koordinat, alamat, dan waktu pengambilan lokasi.
  void _showGpsDetail() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.gps_fixed, color: Color(0xFF1B6B3A), size: 20),
            SizedBox(width: 8),
            Text('Detail Lokasi GPS', style: TextStyle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _gpsDetailRow('Koordinat', _gpsCoords),
            const SizedBox(height: 10),
            _gpsDetailRow('Alamat', _address),
            const SizedBox(height: 10),
            _gpsDetailRow('Waktu', _timestamp),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: Color(0xFF1B6B3A))),
          ),
        ],
      ),
    );
  }

  Widget _gpsDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Future<void> _submitReport() async {
    if (!_hasImage) {
      _showSnack('Mohon ambil foto terlebih dahulu');
      return;
    }
    if (_selectedCategory == null) {
      _showSnack('Mohon pilih kategori pencemaran');
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isSubmitting = false);

    // Susun objek laporan lengkap, lalu simpan ke AppState supaya
    // muncul di Riwayat Laporan & badge foto ikut terupdate.
    final newReport = Report(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _selectedCategory == PolutionCategory.solidWaste
          ? 'Sampah Padat'
          : _selectedCategory == PolutionCategory.liquidWaste
              ? 'Limbah Cair'
              : 'Polusi Udara',
      location: _address,
      distanceKm: 0,
      reportedAt: DateTime.now(),
      severity: ReportSeverity.moderate,
      category: _selectedCategory!,
      latitude: _currentLatitude,
      longitude: _currentLongitude,
      imagePath: kIsWeb ? null : _pickedFile?.path,
      imageBytes: kIsWeb ? _pickedBytes : null,
    );

    AppState.instance.addReport(
      imagePath: kIsWeb ? null : _pickedFile?.path,
      imageBytes: kIsWeb ? _pickedBytes : null,
      report: newReport,
    );

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: Color(0xFF1B6B3A), size: 36),
            ),
            const SizedBox(height: 16),
            const Text(
              'Laporan Berhasil!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Laporan Anda telah dikirim dan sedang diproses. Terima kasih!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 6),
            const Text(
              '+15 XP diperoleh!',
              style: TextStyle(color: Color(0xFF1B6B3A), fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Tutup Dialog Pop-up

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ReportDetailScreen(
                      imagePath: kIsWeb ? null : _pickedFile?.path,
                      imageBytes: kIsWeb ? _pickedBytes : null,
                      category: _selectedCategory!,
                      address: _address,
                      gpsCoords: _gpsCoords,
                      timestamp: _timestamp,
                      userLat: _currentLatitude,
                      userLng: _currentLongitude,
                      targetLat: _targetLatitude,
                      targetLng: _targetLongitude,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B6B3A),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Lihat Detail Laporan', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Foto Laporan', style: TextStyle(color: Colors.white, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                GestureDetector(
                  onTap: _openCamera,
                  child: Container(
                    width: double.infinity,
                    color: const Color(0xFF1A1A1A),
                    child: _buildPreview(),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: _showGpsDetail,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B6B3A),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.gps_fixed, color: Colors.white, size: 12),
                          SizedBox(width: 4),
                          Text('GPS aktif', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _GeoRow(icon: Icons.location_on, text: _gpsCoords),
                        const SizedBox(height: 2),
                        _GeoRow(icon: Icons.access_time, text: _timestamp),
                        const SizedBox(height: 2),
                        _GeoRow(icon: Icons.place_outlined, text: _address),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: const Color(0xFF0D0D0D),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Kategori pencemaran', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: PolutionCategory.values.map((cat) {
                          final labels = {
                            PolutionCategory.solidWaste: 'Sampah Padat',
                            PolutionCategory.liquidWaste: 'Limbah Cair',
                            PolutionCategory.airPollution: 'Polusi Udara',
                          };
                          final isSelected = _selectedCategory == cat;
                          return ChoiceChip(
                            label: Text(labels[cat]!, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : Colors.white70)),
                            selected: isSelected,
                            onSelected: (bool selected) {
                              setState(() => _selectedCategory = selected ? cat : null);
                            },
                            selectedColor: const Color(0xFF1B6B3A),
                            backgroundColor: Colors.white12,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Kotak kiri bawah -> buka file explorer asli
                      IconButton(
                        onPressed: _pickFromFileExplorer,
                        icon: const Icon(Icons.photo_library_outlined, color: Colors.white70, size: 28),
                      ),
                      // Lingkaran tengah -> buka kamera asli (depan/belakang, tidak mirror)
                      GestureDetector(
                        onTap: _openCamera,
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                          child: Container(margin: const EdgeInsets.all(4), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                        ),
                      ),
                      IconButton(
                        onPressed: _isSubmitting ? null : _submitReport,
                        icon: _isSubmitting
                            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Color(0xFF1B6B3A), strokeWidth: 2))
                            : const Icon(Icons.send_outlined, color: Color(0xFF4CAF50), size: 28),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Menentukan widget preview foto sesuai platform:
  // - Web: pakai Image.memory dari bytes
  // - Mobile/Desktop: pakai Image.file dari File
  Widget _buildPreview() {
    if (kIsWeb && _pickedBytes != null) {
      return Image.memory(_pickedBytes!, fit: BoxFit.cover, width: double.infinity);
    }
    if (!kIsWeb && _pickedFile != null) {
      return Image.file(_pickedFile!, fit: BoxFit.cover, width: double.infinity);
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white30, width: 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.image_outlined, color: Colors.white30, size: 36),
        ),
        const SizedBox(height: 12),
        const Text('Ketuk untuk ambil foto', style: TextStyle(color: Colors.white38)),
      ],
    );
  }
}

class _GeoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _GeoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white60, size: 12),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}