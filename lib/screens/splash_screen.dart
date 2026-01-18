import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkUserLogin();
  }

  // 🔹 Cek apakah user masih login
  Future<void> _checkUserLogin() async {
    await Future.delayed(const Duration(seconds: 2)); // biar sempat lihat logo
    final user = FirebaseAuth.instance.currentUser;

    if (!mounted) return;

    if (user != null) {
      // ✅ User masih login → langsung ke Home
      Navigator.pushReplacementNamed(context, '/main');
    } else {
      // ❌ Belum login → ke halaman SignIn
      Navigator.pushReplacementNamed(context, '/signin');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(                // ⬅️ (1) Supaya font HP user tidak merusak UI
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F4FC), // 💜 Lilac background
        body: SafeArea(             // ⬅️ (2) Aman dari notch dan gesture bar
          child: Center(
            child: LayoutBuilder(  // ⬅️ (3) Membuat UI menyesuaikan ukuran layar
              builder: (context, constraints) {
                final maxWidth = constraints.maxWidth;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      width: maxWidth * 0.55, // ⬅️ (4) Responsive image
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.error_outline,
                        size: 100,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 25),
                    const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 3,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
