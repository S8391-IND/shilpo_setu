import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class ProcessingAnimation extends ConsumerStatefulWidget {
  final String? rawImagePath;
  const ProcessingAnimation({super.key, this.rawImagePath});

  @override
  ConsumerState<ProcessingAnimation> createState() => _ProcessingAnimationState();
}

class _ProcessingAnimationState extends ConsumerState<ProcessingAnimation>
    with TickerProviderStateMixin {
  late AnimationController _scanController;
  late AnimationController _pulseController;
  late AnimationController _particleController;

  int _stepIndex = 0;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    _cycleSteps();
  }

  void _cycleSteps() async {
    for (int i = 1; i < 4; i++) {
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) {
        setState(() {
          _stepIndex = i;
        });
      }
    }
  }

  @override
  void dispose() {
    _scanController.dispose();
    _pulseController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color(0xFF090D16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Craft Particles
          AnimatedBuilder(
            animation: _particleController,
            builder: (context, child) {
              return CustomPaint(
                painter: _SparkleParticlePainter(_particleController.value),
                size: Size.infinite,
              );
            },
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Title Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: saffronGold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: saffronGold.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_awesome, color: goldenYellow, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          loc.s_studioEngine,
                          style: const TextStyle(
                            color: goldenYellow,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Image Container with Laser Scanning Beam
                  Container(
                    width: 270,
                    height: 270,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: saffronGold.withValues(alpha: 0.6), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: saffronGold.withValues(alpha: 0.25),
                          blurRadius: 25,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Raw artisan photo
                        Image.network(
                          'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=600&q=80',
                          fit: BoxFit.cover,
                        ),

                        // Dim overlay
                        Container(
                          color: Colors.black.withValues(alpha: 0.35),
                        ),

                        // Corner Reticle Guides
                        const _CornerReticles(),

                        // Laser Scanner Animation
                        AnimatedBuilder(
                          animation: _scanController,
                          builder: (context, child) {
                            return Positioned(
                              top: _scanController.value * 250,
                              left: 0,
                              right: 0,
                              child: Column(
                                children: [
                                  Container(
                                    height: 3,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Colors.transparent,
                                          saffronGold,
                                          Colors.white,
                                          saffronGold,
                                          Colors.transparent,
                                        ],
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: saffronGold.withValues(alpha: 0.8),
                                          blurRadius: 10,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    height: 35,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          saffronGold.withValues(alpha: 0.3),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        // Center Pulsing Lock Icon
                        Center(
                          child: AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: 1.0 + (_pulseController.value * 0.15),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.6),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: goldenYellow, width: 1.5),
                                  ),
                                  child: const Icon(
                                    Icons.filter_hdr_outlined,
                                    color: goldenYellow,
                                    size: 28,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Dynamic Step Text
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: Text(
                      [loc.s_step1, loc.s_step2, loc.s_step3, loc.s_step4][_stepIndex],
                      key: ValueKey<int>(_stepIndex),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Progress Bar
                  Container(
                    width: 240,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 600),
                      width: 240 * ((_stepIndex + 1) / 4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [saffronGold, goldenYellow],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: goldenYellow.withValues(alpha: 0.6),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    loc.s_generatingPhoto,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CornerReticles extends StatelessWidget {
  const _CornerReticles();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 10,
          left: 10,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: goldenYellow, width: 3),
                left: BorderSide(color: goldenYellow, width: 3),
              ),
            ),
          ),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: goldenYellow, width: 3),
                right: BorderSide(color: goldenYellow, width: 3),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 10,
          left: 10,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: goldenYellow, width: 3),
                left: BorderSide(color: goldenYellow, width: 3),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 10,
          right: 10,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: goldenYellow, width: 3),
                right: BorderSide(color: goldenYellow, width: 3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SparkleParticlePainter extends CustomPainter {
  final double progress;
  _SparkleParticlePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = saffronGold.withValues(alpha: 0.35);
    final random = math.Random(42);

    for (int i = 0; i < 30; i++) {
      final x = (random.nextDouble() * size.width);
      final initialY = random.nextDouble() * size.height;
      final y = (initialY - (progress * size.height)) % size.height;
      final radius = 1.0 + (random.nextDouble() * 2.5);

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparkleParticlePainter oldDelegate) => true;
}
