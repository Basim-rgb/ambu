import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AmbulanceHome extends StatefulWidget {
  final Map<String, dynamic> ambulance;
  const AmbulanceHome({super.key, required this.ambulance});

  @override
  State<AmbulanceHome> createState() => _AmbulanceHomeState();
}

class _AmbulanceHomeState extends State<AmbulanceHome> {
  StreamSubscription<Position>? positionSubscription;
  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _startLocationTracking();
  }

  Future<void> _startLocationTracking() async {
    // Permission handling
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location permission required')),
      );
      return;
    }

    positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((position) async {
      try {
        await supabase.from('ambulances').update({
          'location_lat': position.latitude,
          'location_lng': position.longitude,
        }).eq('id', widget.ambulance['id']);
      } catch (e) {
        debugPrint('Location update error: $e');
      }
    });
  }

  @override
  void dispose() {
    positionSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, ${widget.ambulance['name']}'),
      ),
      body: const Center(
        child: Text(
          'Live location tracking enabled.',
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
