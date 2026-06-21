import 'package:flutter/material.dart';

class BantuanScreen extends StatelessWidget {
  const BantuanScreen({super.key});

  static const _green = Color(0xFF1B6B3A);

  static const List<Map<String, String>> _faqs = [
    {
      'q': 'Bagaimana cara membuat laporan?',
      'a': 'Buka menu Kamera, ambil foto kondisi pencemaran, pilih kategori (Sampah Padat, Limbah Cair, atau Polusi Udara), lalu tekan tombol kirim.',
    },
    {
      'q': 'Apa itu Poin EcoScan?',
      'a': 'Poin EcoScan didapat setiap kali kamu berhasil mengirim laporan. Poin ini menentukan level kamu di aplikasi.',
    },
    {
      'q': 'Kenapa lokasi GPS saya tidak akurat?',
      'a': 'Pastikan izin lokasi aplikasi sudah diaktifkan di pengaturan HP kamu, dan kamu berada di area dengan sinyal GPS yang baik.',
    },
    {
      'q': 'Apakah laporan saya akan ditindaklanjuti?',
      'a': 'Setiap laporan yang masuk akan diteruskan ke pihak terkait untuk diproses lebih lanjut.',
    },
    {
      'q': 'Bagaimana cara melihat riwayat laporan saya?',
      'a': 'Buka menu Profil, lalu pilih "Riwayat Laporan" untuk melihat semua laporan yang sudah kamu kirim.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        backgroundColor: _green,
        foregroundColor: Colors.white,
        title: const Text('Bantuan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _green,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.support_agent, color: Colors.white, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Punya pertanyaan? Cek FAQ di bawah ini.',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'PERTANYAAN UMUM',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _green, letterSpacing: 1),
          ),
          const SizedBox(height: 10),
          ..._faqs.map((faq) => _FaqTile(question: faq['q']!, answer: faq['a']!)),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqTile({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6),
        ],
      ),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            answer,
            style: const TextStyle(fontSize: 12, color: Colors.grey, height: 1.5),
          ),
        ],
      ),
    );
  }
}