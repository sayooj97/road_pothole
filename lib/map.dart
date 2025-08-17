import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();
  // Center roughly over India; zoom so the whole country is visible.
  static const _indiaCenter = LatLng(22.5937, 78.9629);
  static const _startZoom = 4.5;

  List<_Pothole> _potholes = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchPotholes();
  }

  Future<void> _fetchPotholes() async {
    setState(() { _loading = true; _error = null; });
    try {
      // Replace with your real endpoint
      final uri = Uri.parse('https://your-server.com/api/potholes');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        final pts = data.map((e) => _Pothole(
          lat: (e['lat'] as num).toDouble(),
          lng: (e['lng'] as num).toDouble(),
          severity: (e['severity'] as String).toLowerCase(),
        )).toList();
        setState(() => _potholes = pts);
      } else {
        setState(() => _error = 'Server ${res.statusCode}');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Color _colorForSeverity(String s) {
    switch (s) {
      case 'high':   return Colors.red;
      case 'medium': return Colors.orange;
      case 'low':    return Colors.yellow;
      default:       return Colors.blueGrey; // unknown
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _indiaCenter,
            initialZoom: _startZoom,
            minZoom: 3,
            maxZoom: 18,
          ),
          children: [
            // Free OSM tiles, no API key
            TileLayer(
              urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
              subdomains: const ['a','b','c'],
              userAgentPackageName: 'com.example.smart_pothole_reporter',
            ),

            // Colored markers by severity
            MarkerLayer(
              markers: _potholes.map((p) {
                return Marker(
                  width: 36,
                  height: 36,
                  point: LatLng(p.lat, p.lng),
                  alignment: Alignment.center,
                  child: _SeverityDot(color: _colorForSeverity(p.severity)),
                );
              }).toList(),
            ),
          ],
        ),

        // Top-right refresh button
        Positioned(
          right: 12,
          top: 12,
          child: Column(
            children: [
              FloatingActionButton.small(
                heroTag: 'refresh',
                onPressed: _fetchPotholes,
                child: const Icon(Icons.refresh),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.small(
                heroTag: 'india',
                onPressed: () => _mapController.move(_indiaCenter, _startZoom),
                child: const Icon(Icons.flag),
              ),
            ],
          ),
        ),

        // Bottom-left legend
        Positioned(
          left: 12,
          bottom: 12,
          child: _LegendCard(),
        ),

        if (_loading)
          const Positioned.fill(
            child: IgnorePointer(
              ignoring: true,
              child: Center(child: CircularProgressIndicator()),
            ),
          ),

        if (_error != null)
          Positioned(
            top: 60,
            left: 12,
            right: 12,
            child: Material(
              color: Colors.red.shade700,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(
                  'Error: $_error',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SeverityDot extends StatelessWidget {
  final Color color;
  const _SeverityDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18, height: 18,
      decoration: BoxDecoration(
        color: color.withOpacity(0.9),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(blurRadius: 4, offset: Offset(0,1))],
      ),
    );
  }
}

class _LegendCard extends StatelessWidget {
  const _LegendCard();

  @override
  Widget build(BuildContext context) {
    Widget row(Color c, String label) => Row(
      children: [
        Container(width: 14, height: 14, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label),
      ],
    );

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            row(Colors.red, 'High'),
            const SizedBox(height: 6),
            row(Colors.orange, 'Medium'),
            const SizedBox(height: 6),
            row(Colors.yellow, 'Low'),
          ],
        ),
      ),
    );
  }
}

class _Pothole {
  final double lat;
  final double lng;
  final String severity;
  _Pothole({required this.lat, required this.lng, required this.severity});
}
