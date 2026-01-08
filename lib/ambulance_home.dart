import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:video_player/video_player.dart';
import 'free_map_screen.dart';

class AmbulanceHome extends StatefulWidget {
  final Map<String, dynamic> ambulance;
  const AmbulanceHome({super.key, required this.ambulance});

  @override
  State<AmbulanceHome> createState() => _AmbulanceHomeState();
}

class _AmbulanceHomeState extends State<AmbulanceHome> {
  // 🚑 Supabase client (ambulance project)
  final SupabaseClient supabase = Supabase.instance.client;

  // 🚨 Supabase client (accident project)
  final SupabaseClient accidentSupabase = SupabaseClient(
    'https://fhqiewinlrphsaottdwe.supabase.co',
    'sb_publishable_bqccpo7V4lW_80gLJlcpaA_enoJKY1q',
  );

  StreamSubscription<Position>? positionSubscription;

  Map<String, dynamic>? accident;
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    _startLocationTracking();
    _fetchLatestAccident();
  }

  // 🚑 Live ambulance location tracking
  Future<void> _startLocationTracking() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) async {
      try {
        await supabase.from('ambulances').update({
          'location_lat': position.latitude,
          'location_lng': position.longitude,
        }).eq('id', widget.ambulance['id']);
      } catch (e) {
        debugPrint('Ambulance location update error: $e');
      }
    });
  }

  // 🚨 Fetch latest accident (location + video)
  Future<void> _fetchLatestAccident() async {
    try {
      final data = await accidentSupabase
          .from('accidents')
          .select('latitude, longitude, video_url, timestamp')
          .order('timestamp', ascending: false)
          .limit(1)
          .maybeSingle();

      debugPrint('ACCIDENT DATA: $data');

      if (data != null) {
        setState(() {
          accident = data;
        });

        final String? videoUrl = data['video_url'];

        if (videoUrl != null && videoUrl.isNotEmpty) {
          _videoController?.dispose();
          _videoController = VideoPlayerController.networkUrl(
            Uri.parse(videoUrl),
          );

          await _videoController!.initialize();
          _videoController!.setLooping(true);
          _videoController!.play();

          setState(() {});
        }
      }
    } catch (e) {
      debugPrint('Accident fetch error: $e');
    }
  }

  @override
  void dispose() {
    positionSubscription?.cancel();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, ${widget.ambulance['name']}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: accident == null
            ? const Center(
                child: Text(
                  'No accident reported yet',
                  style: TextStyle(fontSize: 16),
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🚨 Accident Detected',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      '📍 Latitude: ${accident!['latitude']}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    Text(
                      '📍 Longitude: ${accident!['longitude']}',
                      style: const TextStyle(fontSize: 16),
                    ),

                    const SizedBox(height: 16),

                    // 🗺️ FREE MAP BUTTON
                    ElevatedButton.icon(
                      icon: const Icon(Icons.map),
                      label: const Text('Open Navigation Map'),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FreeMapScreen(
                              accidentLat: accident!['latitude'],
                              accidentLng: accident!['longitude'],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      '🎥 Accident Video',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    if (_videoController != null &&
                        _videoController!.value.isInitialized)
                      AspectRatio(
                        aspectRatio:
                            _videoController!.value.aspectRatio,
                        child: VideoPlayer(_videoController!),
                      )
                    else
                      const Text(
                        'No video available',
                        style: TextStyle(fontSize: 14),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
