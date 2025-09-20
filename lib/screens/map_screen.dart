import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:traveling_app/services/weather_service.dart';

class MapScreen extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String title;

  const MapScreen({
    required this.latitude,
    required this.longitude,
    required this.title,
    Key? key,
  }) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  late final MapController _mapController;
  double _zoom = 13.0;
  List<Marker> _extraMarkers = [];
  List<LatLng> _polylinePoints = [];

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  bool _showFabMenu = false;
  int _mapStyleIndex = 0;

  final WeatherService _weatherService = WeatherService();
  Map<String, dynamic>? _weatherData;
  bool _loadingWeather = true;

  final List<String> _mapStyles = [
    "https://tile.openstreetmap.org/{z}/{x}/{y}.png", // default street
    "https://tiles.stadiamaps.com/tiles/alidade_dark/{z}/{x}/{y}{r}.png", // dark
    "https://tiles.stadiamaps.com/tiles/satellite/{z}/{x}/{y}{r}.jpg", // satellite
  ];

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation =
        Tween<double>(begin: 0.8, end: 1.3).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _fetchWeather();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _fetchWeather() async {
    setState(() => _loadingWeather = true);
    final data = await _weatherService.fetchWeather(
      widget.latitude,
      widget.longitude,
    );
    setState(() {
      _weatherData = data;
      _loadingWeather = false;
    });
  }

  void _zoomIn() {
    setState(() {
      _zoom = (_zoom + 1).clamp(1.0, 18.0);
      _mapController.move(LatLng(widget.latitude, widget.longitude), _zoom);
    });
  }

  void _zoomOut() {
    setState(() {
      _zoom = (_zoom - 1).clamp(1.0, 18.0);
      _mapController.move(LatLng(widget.latitude, widget.longitude), _zoom);
    });
  }

  void _resetNorth() {
    _mapController.rotate(0);
  }

  void _addMarker(LatLng point) {
    setState(() {
      _extraMarkers.add(
        Marker(
          width: 35,
          height: 35,
          point: point,
          child: const Icon(Icons.location_on, color: Colors.blue, size: 35),
        ),
      );
      _polylinePoints.add(point);
    });
  }

  void _toggleMapStyle() {
    setState(() {
      _mapStyleIndex = (_mapStyleIndex + 1) % _mapStyles.length;
    });
  }

  void _showInfoCard() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        height: 220,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "📍 Lat: ${widget.latitude.toStringAsFixed(5)}, "
              "Lng: ${widget.longitude.toStringAsFixed(5)}",
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 15),
            if (_loadingWeather)
              const Center(child: CircularProgressIndicator())
            else if (_weatherData != null)
              Row(
                children: [
                  const Icon(Icons.cloud, color: Colors.blueAccent),
                  const SizedBox(width: 8),
                  Text(
                    "${_weatherData!["main"]["temp"].round()}°C, ${_weatherData!["weather"][0]["description"]}",
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ],
              )
            else
              const Text("⚠️ Weather unavailable"),
          ],
        ),
      ),
    );
  }

  Widget _buildFab(IconData icon, VoidCallback onTap,
      {Color color = Colors.indigo}) {
    return FloatingActionButton(
      heroTag: icon.toString(),
      mini: true,
      backgroundColor: Colors.white,
      onPressed: onTap,
      child: Icon(icon, color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo, Colors.deepPurple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchWeather,
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showInfoCard,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_loadingWeather)
            const LinearProgressIndicator(minHeight: 3)
          else if (_weatherData != null)
            Container(
              width: double.infinity,
              color: Colors.indigo.withOpacity(0.1),
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wb_sunny, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(
                    "${_weatherData!["main"]["temp"].round()}°C • ${_weatherData!["weather"][0]["description"]}",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.indigo,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LatLng(widget.latitude, widget.longitude),
                initialZoom: _zoom,
                minZoom: 1,
                maxZoom: 18,
                onLongPress: (tapPos, point) => _addMarker(point),
              ),
              children: [
                TileLayer(
                  urlTemplate: _mapStyles[_mapStyleIndex],
                  userAgentPackageName: 'com.example.traveling_app',
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [
                        LatLng(widget.latitude, widget.longitude),
                        ..._polylinePoints
                      ],
                      strokeWidth: 4,
                      color: Colors.deepOrange,
                    )
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      width: 55,
                      height: 55,
                      point: LatLng(widget.latitude, widget.longitude),
                      child: ScaleTransition(
                        scale: _pulseAnimation,
                        child: const Icon(Icons.location_pin,
                            color: Colors.red, size: 50),
                      ),
                    ),
                    ..._extraMarkers,
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_showFabMenu) ...[
            _buildFab(Icons.add, _zoomIn),
            _buildFab(Icons.remove, _zoomOut),
            _buildFab(Icons.explore, _resetNorth, color: Colors.orange),
            _buildFab(Icons.layers, _toggleMapStyle, color: Colors.green),
          ],
          FloatingActionButton(
            heroTag: "mainFab",
            backgroundColor: Colors.indigo,
            onPressed: () {
              setState(() => _showFabMenu = !_showFabMenu);
            },
            child: Icon(_showFabMenu ? Icons.close : Icons.menu),
          ),
        ],
      ),
    );
  }
}
