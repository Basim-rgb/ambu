Future<bool> loginAmbulance(String email, String password) async {
  final response = await Supabase.instance.client
      .from('ambulances')
      .select()
      .eq('email', email)
      .eq('password', password)  // ideally hashed check
      .single()
      .execute();

  if (response.error != null) {
    print('Login failed: ${response.error!.message}');
    return false;
  }
  return response.data != null;
}
