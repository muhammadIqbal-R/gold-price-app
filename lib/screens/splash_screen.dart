import 'package:flutter/material.dart';
import 'home_screen.dart';

/// Splash Screen dengan animasi fade menggunakan AnimationController
/// StatefulWidget karena membutuhkan state untuk mengontrol animasi
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    
    // Inisialisasi animation controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    
    // Tambahkan curve agar animasi lebih halus
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();

    // Delay 3 detik lalu navigasi ke HomeScreen
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) { // Cek widget masih ada di tree sebelum navigasi
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose(); // Wajib dispose untuk mencegah memory leak
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.account_balance, size: 100, color: Colors.amber[600]),
              const SizedBox(height: 24),
              Text(
                'Aplikasi Harga Emas',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber[600],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Monitor Harga Emas Real-time',
                style: TextStyle(fontSize: 16, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}