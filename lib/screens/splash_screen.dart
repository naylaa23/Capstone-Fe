import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../widgets/qalamku_logo.dart';
import 'welcome_screen.dart';

/// Layar pembuka sesuai desain: latar putih, logo Qalamku di tengah.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AudioPlayer _suara = AudioPlayer();
  bool _berhasilBunyi = false;

  @override
  void initState() {
    super.initState();
    _putarOpening();
    Future.delayed(const Duration(milliseconds: 6000), _next);
  }

  Future<void> _putarOpening() async {
    if (_berhasilBunyi) return;
    try {
      await _suara.setVolume(0.6);
      await _suara.play(AssetSource('audio/ui/opening.mp3'));
      _berhasilBunyi = true;
      debugPrint('OPENING DIPUTAR');
    } catch (e) {
      debugPrint('OPENING GAGAL: $e');
    }
  }

  void _next() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const WelcomeScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _suara.dispose(); // suara opening berhenti saat splash ditutup
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ketukan pertama mencoba memutar lagi (untuk browser yang memblokir autoplay)
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _putarOpening(),
      child: const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: QalamkuLogo(width: 260)),
      ),
    );
  }
}