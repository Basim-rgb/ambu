import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';

Future<void> registerAmbulance(String name, String email, String password, String phone) async {
  final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);

  final response = await Supabase.instance.client
      .from('ambulances')
      .insert({
        'name': name,
        'email': email,
        'password': password, // ideally hash this
        'phone': phone,
        'location_lat': position.latitude,
        'location_lng': position.longitude,
      }).execute();

  if (response.error != null) {
    print('Error: ${response.error!.message}');
  } else {
    print('Ambulance registered successfully!');
  }
}
