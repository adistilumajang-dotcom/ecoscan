import 'dart:math' as math;
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart' show kIsWeb, compute;
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

/// Halaman kamera kustom.
/// - Bisa switch kamera depan <-> belakang
/// - Preview & hasil foto TIDAK di-mirror (beda dari kamera selfie standar)
/// - Aman dipakai di mobile, desktop, MAUPUN web (return XFile, bukan File)
///
/// Cara pakai (dari halaman lain):
///   final XFile? hasilFoto = await Navigator.push<XFile>(
///     context,
///     MaterialPageRoute(builder: (_) => const CameraCaptureScreen()),
///   );
///
///   // Untuk dapatkan bytes (aman di SEMUA platform, termasuk web):
///   final bytes = await hasilFoto.readAsBytes();
///
///   // Untuk dapatkan File (HANYA valid di non-web):
///   if (!kIsWeb) {
///     final file = File(hasilFoto.path);
///   }
class CameraCaptureScreen extends StatefulWidget {
  const CameraCaptureScreen({super.key});

  @override
  State<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends State<CameraCaptureScreen>
    with WidgetsBindingObserver {
  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  int _selectedCameraIndex = 0;
  bool _isInitialized = false;
  bool _isCapturing = false;
  String? _errorMessage;

  bool get _isFrontCamera =>
      _cameras.isNotEmpty &&
      _cameras[_selectedCameraIndex].lensDirection ==
          CameraLensDirection.front;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  // Pause/resume kamera saat app di-background agar tidak crash di iOS/Android
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _startCamera(_selectedCameraIndex);
    }
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _errorMessage = 'Tidak ada kamera yang ditemukan.');
        return;
      }

      // Default ke kamera belakang
      int backIndex = _cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      _selectedCameraIndex = backIndex == -1 ? 0 : backIndex;

      await _startCamera(_selectedCameraIndex);
    } catch (e) {
      setState(() => _errorMessage = 'Gagal membuka kamera: $e');
    }
  }

  Future<void> _startCamera(int index) async {
    final previousController = _controller;

    final newController = CameraController(
      _cameras[index],
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    try {
      await newController.initialize();
    } catch (e) {
      setState(() => _errorMessage = 'Gagal inisialisasi kamera: $e');
      return;
    }

    await previousController?.dispose();
    if (!mounted) return;

    setState(() {
      _controller = newController;
      _selectedCameraIndex = index;
      _isInitialized = true;
      _errorMessage = null;
    });
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _isCapturing) return;
    final newIndex = (_selectedCameraIndex + 1) % _cameras.length;
    setState(() => _isInitialized = false);
    await _startCamera(newIndex);
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (_isCapturing) return;

    setState(() => _isCapturing = true);
    try {
      final bool wasFront = _isFrontCamera;
      final XFile shot = await controller.takePicture();

      // Selalu kerja lewat bytes (BUKAN dart:io File) di tahap ini,
      // supaya satu jalur kode ini aman untuk mobile, desktop, dan web.
      Uint8List finalBytes = await shot.readAsBytes();

      // Kamera depan sering menyimpan hasil foto dalam keadaan mirror
      // (terbalik horizontal). Bagian ini membalik ulang agar foto
      // hasil akhir TIDAK mirror / tidak seperti efek selfie.
      if (wasFront) {
        finalBytes = kIsWeb
            ? _flipImageBytes(finalBytes) // compute/isolate tak didukung di web
            : await compute(_flipImageBytes, finalBytes);
      }

      final XFile resultXFile = await _bytesToXFile(finalBytes, shot.name);

      if (!mounted) return;
      Navigator.pop(context, resultXFile);
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal mengambil foto: $e';
        _isCapturing = false;
      });
    }
  }

  /// Mengubah bytes menjadi XFile dengan aman di semua platform.
  /// - Web: XFile.fromData (murni di memori, tidak butuh filesystem)
  /// - Mobile/Desktop: ditulis ke file sementara di disk, lalu dibungkus XFile
  Future<XFile> _bytesToXFile(Uint8List bytes, String fileName) async {
    if (kIsWeb) {
      return XFile.fromData(bytes, mimeType: 'image/jpeg', name: fileName);
    }

    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/capture_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final xfile = XFile.fromData(bytes, mimeType: 'image/jpeg', name: fileName);
    await xfile.saveTo(path);
    return XFile(path);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(child: _buildPreview()),

            // Tombol close (kiri atas)
            Positioned(
              top: 8,
              left: 8,
              child: _circleIconButton(
                icon: Icons.close,
                onTap: () => Navigator.pop(context),
              ),
            ),

            // Tombol switch kamera depan/belakang (kanan atas)
            if (_cameras.length > 1)
              Positioned(
                top: 8,
                right: 8,
                child: _circleIconButton(
                  icon: Icons.cameraswitch_outlined,
                  onTap: _switchCamera,
                ),
              ),

            if (_errorMessage != null)
              Positioned(
                bottom: 140,
                left: 24,
                right: 24,
                child: Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),

            // Tombol shutter (bawah tengah)
            Positioned(
              bottom: 28,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: _capture,
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isCapturing ? Colors.grey : Colors.white,
                        ),
                        child: _isCapturing
                            ? const Padding(
                                padding: EdgeInsets.all(18),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black54,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview() {
    final controller = _controller;
    if (!_isInitialized || controller == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    final preview = FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        // previewSize dari kamera biasanya dalam orientasi landscape,
        // jadi width/height ditukar agar pas untuk tampilan portrait.
        width: controller.value.previewSize!.height,
        height: controller.value.previewSize!.width,
        child: CameraPreview(controller),
      ),
    );

    // Kamera depan biasanya tampil mirror secara natural di preview.
    // Transform di bawah ini membalik ulang agar preview juga TIDAK
    // mirror, supaya hasilnya konsisten dengan foto belakang.
    if (_isFrontCamera) {
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.rotationY(math.pi),
        child: preview,
      );
    }
    return preview;
  }

  Widget _circleIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black45,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 26),
      ),
    );
  }
}

/// Flip horizontal gambar (dipakai untuk foto dari kamera depan).
/// Di non-web dijalankan lewat `compute` (isolate terpisah) supaya
/// tidak bikin UI lag. Di web dijalankan langsung di main thread
/// karena `compute` tidak benar-benar memakai isolate terpisah di sana.
Uint8List _flipImageBytes(Uint8List bytes) {
  final original = img.decodeImage(bytes);
  if (original == null) return bytes;
  final flipped = img.flipHorizontal(original);
  return Uint8List.fromList(img.encodeJpg(flipped, quality: 92));
}