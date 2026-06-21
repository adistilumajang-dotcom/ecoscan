import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DetailMapScreen extends StatefulWidget {
  final double userLat; 
  final double userLng;
  final double targetLat; 
  final double targetLng;

  const DetailMapScreen({
    super.key,
    required this.userLat,
    required this.userLng,
    required this.targetLat,
    required this.targetLng,
  });

  @override
  State<DetailMapScreen> createState() => _DetailMapScreenState();
}

class _DetailMapScreenState extends State<DetailMapScreen> {
  late GoogleMapController _mapController;
  final Set<Polyline> _polylines = {};
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _initMapData();
  }

  void _initMapData() {
    LatLng lokasiUser = LatLng(widget.userLat, widget.userLng);
    LatLng lokasiTarget = LatLng(widget.targetLat, widget.targetLng);

    // 1. Tambahkan Marker Biru untuk posisi user & Merah untuk target laporan
    _markers.add(
      Marker(
        markerId: const MarkerId('lokasi_user'),
        position: lokasiUser,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: const InfoWindow(title: 'Lokasi Anda'),
      ),
    );

    _markers.add(
      Marker(
        markerId: const MarkerId('lokasi_target'),
        position: lokasiTarget,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: const InfoWindow(title: 'Titik Laporan Pencemaran'),
      ),
    );

    // 2. Tambahkan Garis Rute Biru (Polyline)
    _polylines.add(
      Polyline(
        polylineId: const PolylineId('rute_perjalanan'),
        visible: true,
        points: [lokasiUser, lokasiTarget],
        width: 6,
        color: const Color(0xFF2196F3), // Warna biru khas rute navigasi
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rute Menuju Lokasi Laporan'),
        backgroundColor: const Color(0xFF1B6B3A),
        foregroundColor: Colors.white,
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(widget.userLat, widget.userLng),
          zoom: 15.0, // Mengatur kealusan detail map
        ),
        mapType: MapType.normal,
        markers: _markers,
        polylines: _polylines,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        zoomControlsEnabled: true,
        onMapCreated: (GoogleMapController controller) {
          _mapController = controller;
        },
      ),
    );
  }
}