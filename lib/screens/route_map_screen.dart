import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class RouteMapScreen extends StatelessWidget {
  final double userLat;
  final double userLng;
  final double targetLat;
  final double targetLng;
  final String address;

  const RouteMapScreen({
    super.key,
    required this.userLat,
    required this.userLng,
    required this.targetLat,
    required this.targetLng,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    final userPoint = LatLng(userLat, userLng);
    final targetPoint = LatLng(targetLat, targetLng);
    final bounds = LatLngBounds.fromPoints([userPoint, targetPoint]);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rute ke Lokasi Laporan'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCameraFit: CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.all(60),
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.ecoscan',
          ),
          PolylineLayer(
            polylines: [
              Polyline(
                points: [userPoint, targetPoint],
                strokeWidth: 4,
                color: const Color(0xFF1B6B3A),
              ),
            ],
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: userPoint,
                width: 40,
                height: 40,
                child: const Icon(Icons.my_location, color: Colors.blue, size: 32),
              ),
              Marker(
                point: targetPoint,
                width: 40,
                height: 40,
                child: const Icon(Icons.location_on, color: Colors.red, size: 36),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Text(
            'Tujuan: $address',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}