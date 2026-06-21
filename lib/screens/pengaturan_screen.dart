import 'package:flutter/material.dart';

class PengaturanScreen extends StatefulWidget {
  final String initialUsername;
  final String initialLocation;

  const PengaturanScreen({
    super.key,
    required this.initialUsername,
    required this.initialLocation,
  });

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  static const _green = Color(0xFF1B6B3A);

  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  bool _notifikasiAktif = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialUsername);
    _locationController = TextEditingController(text: widget.initialLocation);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _simpan() {
    // Catatan: ini baru menyimpan ke state lokal halaman ini.
    // Supaya tersimpan permanen lintas sesi, perlu disambungkan ke
    // SharedPreferences atau backend. Untuk sekarang, kita kembalikan
    // nilainya ke ProfileScreen lewat Navigator.pop().
    Navigator.pop(context, {
      'username': _nameController.text.trim(),
      'location': _locationController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        backgroundColor: _green,
        foregroundColor: Colors.white,
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Profil',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8),
              ],
            ),
            child: Column(
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Lokasi',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Notifikasi',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8),
              ],
            ),
            child: SwitchListTile(
              activeTrackColor: _green,
              title: const Text('Notifikasi Aplikasi'),
              subtitle: const Text(
                'Dapatkan pemberitahuan saat laporan diproses',
                style: TextStyle(fontSize: 12),
              ),
              value: _notifikasiAktif,
              onChanged: (value) => setState(() => _notifikasiAktif = value),
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _simpan,
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}