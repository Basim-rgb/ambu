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
  late Stream<Position> positionStream;

  @override
  void initState() {
    super.initState();

    positionStream = Geolocator.getPositionStream(
        desiredAccuracy: LocationAccuracy.high, distanceFilter: 10);

    positionStream.listen((position) {
      Supabase.instance.client.from('ambulances').update({
        'location_lat': position.latitude,
        'location_lng': position.longitude,
      }).eq('id', widget.ambulance['id']).execute();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Welcome, ${widget.ambulance['name']}')),
      body: const Center(
        child: Text('Live location tracking enabled.'),
      ),
    );
  }
}
