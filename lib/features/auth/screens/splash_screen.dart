import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.4, curve: Curves.easeOut)),
    );

    _scaleAnimation = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic)),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.2, 1.0, curve: Curves.easeInOut)),
    );

    _controller.forward();
    _startInitialization();
  }

  void _startInitialization() async {
    // A browser refresh shouldn't wait for the intro animation.
    await Future.delayed(kIsWeb ? Duration.zero : const Duration(milliseconds: 2400));
    if (mounted) {
      Get.find<AuthController>().checkSession();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _getLocalizedStatus(double progress) {
    final isAr = Get.locale?.languageCode == 'ar';
    if (kIsWeb) return isAr ? 'جاري الاتصال بالخدمات...' : 'CONNECTING TO SERVICES...';
    if (progress < 0.4) {
      return isAr ? 'جاري تهيئة النظام...' : 'INITIALIZING SYSTEM...';
    } else if (progress < 0.8) {
      return isAr ? 'جاري الاتصال بالخدمات...' : 'CONNECTING TO SERVICES...';
    } else {
      return isAr ? 'جاهز' : 'READY';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = _progressAnimation.value;
          final percentage = (progress * 100).toInt();

          return Stack(
            children: [
              // Center Logo
              Center(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Image.asset(
                      'lib/assets/spurgoLogo.png',
                      width: 180,
                      height: 180,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),

              // Bottom Progress & Status Section
              Positioned(
                bottom: 54,
                left: 48,
                right: 48,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: kIsWeb ? null : progress,
                          minHeight: 3.5,
                          backgroundColor: const Color(0xFFF1F5F9),
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF7A00)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Status & Percentage Row (Centered & RTL Safe)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _getLocalizedStatus(progress),
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (!kIsWeb) Text(
                            '($percentage%)',
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFFF7A00),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

