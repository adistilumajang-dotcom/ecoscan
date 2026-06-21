import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart'; // FIXED: was 'latlong2/latlong2.dart'
import '../models/report.dart';
import '../widgets/report_card.dart';
import '../screens/camera_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  ReportSeverity? _filterSeverity;
  final LatLng _sidoarjoCenter = const LatLng(-7.4478, 112.7183);

  List<Report> get _filteredReports => _filterSeverity == null
      ? sampleReports
      : sampleReports.where((r) => r.severity == _filterSeverity).toList();

  List<Marker> _createMarkers() {
    final mockCoordinates = [
      const LatLng(-7.4326, 112.7231),
      const LatLng(-7.4723, 112.7012),
      const LatLng(-7.4520, 112.7150),
      const LatLng(-7.4410, 112.7310),
    ];

    return _filteredReports.asMap().entries.map((e) {
      final index = e.key;
      final report = e.value;
      final position = index < mockCoordinates.length ? mockCoordinates[index] : _sidoarjoCenter;

      Color markerColor = Colors.green;
      if (report.severity == ReportSeverity.critical) {
        markerColor = Colors.red;
      } else if (report.severity == ReportSeverity.moderate) {
        markerColor = Colors.orange;
      }

      return Marker(
        point: position,
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _showReportDetail(report),
          child: Icon(Icons.location_on, color: markerColor, size: 35),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B6B3A),
        title: const Text('Peta Laporan (OpenStreetMap)', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        actions: [IconButton(icon: const Icon(Icons.filter_list, color: Colors.white), onPressed: _showFilterSheet)],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: _sidoarjoCenter, // MEMAKAI INITIALCENTER AGAR TIDAK DEPRECATED
                initialZoom: 13.0,             // MEMAKAI INITIALZOOM AGAR TIDAK DEPRECATED
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.ecoscan',
                ),
                MarkerLayer(markers: _createMarkers()),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    child: Row(
                      children: [
                        Text('${_filteredReports.length} Laporan ditemukan', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF1B6B3A))),
                        const Spacer(),
                        if (_filterSeverity != null)
                          GestureDetector(
                            onTap: () => setState(() => _filterSeverity = null),
                            child: const Row(
                              children: [
                                Text('Reset filter', style: TextStyle(fontSize: 11, color: Color(0xFF1B6B3A))),
                                SizedBox(width: 2),
                                Icon(Icons.close, size: 12, color: Color(0xFF1B6B3A)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredReports.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) => ReportCard(report: _filteredReports[i]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CameraScreen())),
        backgroundColor: const Color(0xFF1B6B3A),
        child: const Icon(Icons.add_a_photo, color: Colors.white),
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filter berdasarkan tingkat keparahan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 16),
            ...ReportSeverity.values.map((s) {
              final colors = {
                ReportSeverity.critical: const Color(0xFFD32F2F),
                ReportSeverity.moderate: const Color(0xFFF57C00),
                ReportSeverity.low: const Color(0xFF388E3C),
              };
              final labels = {
                ReportSeverity.critical: 'Kritis',
                ReportSeverity.moderate: 'Sedang',
                ReportSeverity.low: 'Rendah',
              };
              return ListTile(
                leading: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(color: colors[s], shape: BoxShape.circle),
                ),
                title: Text(labels[s]!),
                onTap: () {
                  setState(() => _filterSeverity = s);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showReportDetail(Report report) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(report.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text('📍 ${report.location}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
            Text('🏷 ${report.categoryLabel}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
            Text('⏱ ${report.timeAgo}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: report.severityColor, borderRadius: BorderRadius.circular(6)),
              child: Text(report.severityLabel, style: const TextStyle(color: Colors.white, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}