import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_queue, size: 100, color: Colors.blue),
            const Text('Weather App', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () async {
                // Prisijungiame anonimiškai (kad veiktų Firebase)
                await FirebaseAuth.instance.signInAnonymously();
              },
              child: const Text('Войти анонимно'),
            ),
          ],
        ),
      ),
    );
  }
}
