import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class FreeMapScreen extends StatefulWidget {
  final double accidentLat;
  final double accidentLng;

  const FreeMapScreen({
    super.key,
    required this.accidentLat,
    required this.accidentLng,
  });

  @override
  State<FreeMapScreen> createState() => _FreeMapScreenState();
}

class _FreeMapScreenState extends State<FreeMapScreen> {
  LatLng? currentLocation;
  List<LatLng> routePoints = [];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    currentLocation = LatLng(position.latitude, position.longitude);

    await _fetchRoute();
    setState(() {});
  }

  Future<void> _fetchRoute() async {
    final url =
        'https://router.project-osrm.org/route/v1/driving/'
        '${currentLocation!.longitude},${currentLocation!.latitude};'
        '${widget.accidentLng},${widget.accidentLat}'
        '?overview=full&geometries=geojson';

    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);

    final coords = data['routes'][0]['geometry']['coordinates'] as List;

    routePoints = coords
        .map((c) => LatLng(c[1] as double, c[0] as double))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (currentLocation == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Navigation to Accident')),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: currentLocation!,
          initialZoom: 14,
        ),
        children: [
          TileLayer(
            urlTemplate:
                'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
            subdomains: const ['a', 'b', 'c'],
          ),

          PolylineLayer(
            polylines: [
              Polyline(
                points: routePoints,
                strokeWidth: 4,
                color: Colors.blue,
              ),
            ],
          ),

          MarkerLayer(
            markers: [
              Marker(
                point: currentLocation!,
                width: 40,
                height: 40,
                child: const Icon(Icons.my_location,
                    color: Colors.blue, size: 30),
              ),
              Marker(
                point:
                    LatLng(widget.accidentLat, widget.accidentLng),
                width: 40,
                height: 40,
                child:
                    const Icon(Icons.location_on, color: Colors.red, size: 35),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
