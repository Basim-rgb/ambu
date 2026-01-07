import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'register_page.dart';
import 'ambulance_home.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    final response = await Supabase.instance.client
        .from('ambulances')
        .select()
        .eq('email', email)
        .eq('password', password)
        .maybeSingle()
        .execute();

    if (response.error != null || response.data == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login failed! Check credentials')));
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => AmbulanceHome(ambulance: response.data)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ambulance Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: login, child: const Text('Login')),
            TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RegisterPage()),
                  );
                },
                child: const Text('Register')),
          ],
        ),
      ),
    );
  }
}
