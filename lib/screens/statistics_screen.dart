import 'package:flutter/material.dart';
import '../models/report.dart' as model;
import '../services/app_state.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  // Sistem level sederhana berdasarkan akumulasi Poin EcoScan.
  // Setiap level punya ambang batas (ceiling) XP-nya sendiri.
  static const List<int> _levelCeilings = [100, 300, 500, 1000];
  static const List<String> _levelTitles = [
    'Pemula Hijau',
    'Peduli Lingkungan',
    'Pejuang Lingkungan',
    'EcoHero',
    'Eco Legend',
  ];

  _LevelInfo _calculateLevel(int totalXP) {
    int floor = 0;
    for (var i = 0; i < _levelCeilings.length; i++) {
      final ceil = _levelCeilings[i];
      if (totalXP < ceil) {
        return _LevelInfo(
          title: _levelTitles[i],
          xpInLevel: totalXP - floor,
          xpNeededForLevel: ceil - floor,
          isMaxLevel: false,
        );
      }
      floor = ceil;
    }
    // Sudah di level paling tinggi
    return _LevelInfo(
      title: _levelTitles.last,
      xpInLevel: totalXP - floor,
      xpNeededForLevel: 0,
      isMaxLevel: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = model.sampleUserStats;

    // Susun ulang daftar badge: badge "Foto Laporan" dibuat dinamis
    // (angka & status earned ikut laporan asli), badge lain tetap statis.
    // (Catatan: badge tile sendiri sudah tidak ditampilkan, tapi hitungan
    // earnedBadgeCount tetap dipakai untuk kotak statistik "Badge" di atas.)
    final dynamicBadges = stats.badges.map((b) {
      if (b.name.contains('Foto Laporan')) {
        final count = AppState.instance.sessionPhotoReports;
        return model.Badge(
          name: '$count Foto Laporan',
          emoji: b.emoji,
          description: '$count laporan dengan foto',
          earned: count > 0,
        );
      }
      return b;
    }).toList();
    final earnedBadgeCount = dynamicBadges.where((b) => b.earned).length;
    final level = _calculateLevel(AppState.instance.totalPoints);
    return AnimatedBuilder(
      animation: AppState.instance,
      builder: (context, _) => Scaffold(
        backgroundColor: Colors.grey[50],
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: const Color(0xFF1B6B3A),
              title: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Statistik & Profil',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold)),
                  Text('Kontribusimu bulan ini',
                      style: TextStyle(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats row
                    Row(
                      children: [
                        _StatBox(
                            value: '${AppState.instance.totalReports}',
                            label: 'Laporan',
                            color: const Color(0xFF1B6B3A)),
                        const SizedBox(width: 12),
                        _StatBox(
                            value: '${AppState.instance.totalPoints}',
                            label: 'Poin EcoScan',
                            color: const Color(0xFF2E7D32)),
                        const SizedBox(width: 12),
                        _StatBox(
                            value: '$earnedBadgeCount',
                            label: 'Badge',
                            color: const Color(0xFF388E3C)),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Level card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8)
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('LEVEL PENGGUNA',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1B6B3A),
                                  letterSpacing: 1)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE8F5E9),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.eco,
                                    color: Color(0xFF1B6B3A), size: 22),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(level.title,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14)),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            child: LinearProgressIndicator(
                                              value: level.isMaxLevel
                                                  ? 1.0
                                                  : level.xpInLevel /
                                                      level.xpNeededForLevel,
                                              backgroundColor:
                                                  Colors.grey[200],
                                              color:
                                                  const Color(0xFF1B6B3A),
                                              minHeight: 8,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          level.isMaxLevel
                                              ? '${level.xpInLevel} XP'
                                              : '${level.xpInLevel} / ${level.xpNeededForLevel} XP',
                                          style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            level.isMaxLevel
                                ? '🎉 Level tertinggi tercapai!'
                                : '${level.xpNeededForLevel - level.xpInLevel} XP lagi untuk naik level',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Chart
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8)
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('TREN LAPORAN WILAYAH',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1B6B3A),
                                  letterSpacing: 1)),
                          const SizedBox(height: 16),
                          _BarChart(data: stats.monthlyReports),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              'Jan',
                              'Feb',
                              'Mar',
                              'Apr',
                              'Mei',
                              'Jun'
                            ]
                                .map((m) => Text(m,
                                    style: const TextStyle(
                                        fontSize: 10, color: Colors.grey)))
                                .toList(),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelInfo {
  final String title;
  final int xpInLevel;
  final int xpNeededForLevel;
  final bool isMaxLevel;

  const _LevelInfo({
    required this.title,
    required this.xpInLevel,
    required this.xpNeededForLevel,
    required this.isMaxLevel,
  });
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatBox(
      {required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)
          ],
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: color)),
            const SizedBox(height: 4),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  final List<int> data;
  const _BarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final maxVal = data.reduce((a, b) => a > b ? a : b);
    return SizedBox(
      height: 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: data.asMap().entries.map((e) {
          final isLast = e.key == data.length - 1;
          final ratio = e.value / maxVal;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: 100 * ratio,
                    decoration: BoxDecoration(
                      color: isLast
                          ? const Color(0xFF1B6B3A)
                          : const Color(0xFFB2DFDB),
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}