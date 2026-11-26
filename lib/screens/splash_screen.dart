import 'package:flutter/material.dart';
import 'package:ujian_uts_azis/screens/services/auth_service.dart';

import '../routes/app_routing.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    await Future.delayed(const Duration(seconds: 2));
    final token = await AuthService.getToken();
    if (!mounted) return;
    // ada token -> MainPage, tidak ada -> LoginPage
    Navigator.pushReplacementNamed(
      context,
      token != null ? AppRouting.main : AppRouting.login,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0C10),
      body: Stack(
        children: [
          // Ambient glow atas-tengah seperti referensi
          Positioned(
            top: -110,
            left: -50,
            right: -50,
            child: Container(
              height: 360,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.35),
                  radius: 0.95,
                  colors: [
                    const Color(0xFFD5A3B5).withOpacity(0.55),
                    const Color(0xFF6A4557).withOpacity(0.22),
                    const Color(0xFF0E0C10).withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Emblem 4 bintang dengan frame gelap ber-border tipis
                    Container(
                      width: 116,
                      height: 116,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF1A1620),
                        border: Border.all(
                          color: const Color(0xFFE5B8C8).withOpacity(0.45),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFC996A8).withOpacity(0.28),
                            blurRadius: 32,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Container(
                          width: 86,
                          height: 86,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                const Color(0xFFE5B8C8).withOpacity(0.22),
                                const Color(0xFF28202D),
                              ],
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            '★★\n★★',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFF5A623),
                              fontSize: 22,
                              height: 1.15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.12),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bolt_rounded,
                            size: 15,
                            color: Color(0xFFE5B8C8),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'CARD COLLECTION',
                            style: TextStyle(
                              color: Color(0xFFE5B8C8),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    const Text(
                      'DRAGON BALL DECK',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      'Kumpulkan kartu Z Fighter-mu!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.66),
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 36),

                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.3,
                        color: Color(0xFFE2B4C4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}