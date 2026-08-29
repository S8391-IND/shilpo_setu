import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';

enum InteractivityType {
  goldenSparks,      // Step 1: Floating embers & touch gravity
  concentricRipples, // Step 2: Concentric radar security ripples
  soundWaves,        // Step 3: Harmonic sound frequency waves
  craftTileShimmer,  // Step 4: Glittering geometric craft sparkles
  heritageGrid,      // Step 5: Cartographic compass & heritage grid
  bokehAperture,     // Step 6: Soft lens bokeh discs & focus
  sovereignSeal,     // Step 7: Golden guilloche security rays
}

class InteractiveCraftBackground extends StatefulWidget {
  final Widget child;
  final String imageUrl;
  final List<Color> overlayGradients;
  final Color sparkColor;
  final Color accentColor;
  final InteractivityType interactivityType;

  const InteractiveCraftBackground({
    super.key,
    required this.child,
    required this.imageUrl,
    this.overlayGradients = const [
      Color(0xDD2A0800),
      Color(0xBB732600),
      Color(0xF2140400),
    ],
    this.sparkColor = saffronGold,
    this.accentColor = saffronGold,
    this.interactivityType = InteractivityType.goldenSparks,
  });

  @override
  State<InteractiveCraftBackground> createState() => _InteractiveCraftBackgroundState();
}

class _InteractiveCraftBackgroundState extends State<InteractiveCraftBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  final List<FloatingSpark> _sparks = [];
  Offset _touchPosition = const Offset(200, 300);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    final random = math.Random(123);
    for (int i = 0; i < 35; i++) {
      _sparks.add(
        FloatingSpark(
          x: random.nextDouble(),
          y: random.nextDouble(),
          radius: 1.0 + random.nextDouble() * 2.5,
          speed: 0.1 + random.nextDouble() * 0.3,
          seed: random.nextDouble() * math.pi * 2,
        ),
      );
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onPointerMove(PointerEvent event) {
    setState(() {
      _touchPosition = event.localPosition;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _onPointerMove,
      onPointerMove: _onPointerMove,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. High-Resolution Aesthetic Craft Photo
          Image.network(
            widget.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: widget.overlayGradients.first,
            ),
          ),

          // 2. Rich Atmospheric Gradient Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: widget.overlayGradients,
              ),
            ),
          ),

          // 3. Dynamic Interactive Canvas Based on InteractivityType
          AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              return CustomPaint(
                painter: _buildInteractivePainter(),
              );
            },
          ),

          // 4. Foreground Page Content
          widget.child,
        ],
      ),
    );
  }

  CustomPainter _buildInteractivePainter() {
    switch (widget.interactivityType) {
      case InteractivityType.goldenSparks:
        return InteractiveSparksPainter(
          progress: _animController.value,
          sparks: _sparks,
          touchPosition: _touchPosition,
          sparkColor: widget.accentColor,
        );
      case InteractivityType.concentricRipples:
        return InteractiveRipplesPainter(
          progress: _animController.value,
          touchPosition: _touchPosition,
          color: widget.accentColor,
        );
      case InteractivityType.soundWaves:
        return InteractiveSoundWavesPainter(
          progress: _animController.value,
          touchPosition: _touchPosition,
          color: widget.accentColor,
        );
      case InteractivityType.craftTileShimmer:
        return InteractiveShimmerTilesPainter(
          progress: _animController.value,
          touchPosition: _touchPosition,
          color: widget.accentColor,
        );
      case InteractivityType.heritageGrid:
        return InteractiveHeritageGridPainter(
          progress: _animController.value,
          touchPosition: _touchPosition,
          color: widget.accentColor,
        );
      case InteractivityType.bokehAperture:
        return InteractiveBokehPainter(
          progress: _animController.value,
          touchPosition: _touchPosition,
          color: widget.accentColor,
        );
      case InteractivityType.sovereignSeal:
        return InteractiveGuillochePainter(
          progress: _animController.value,
          touchPosition: _touchPosition,
          color: widget.accentColor,
        );
    }
  }
}

class FloatingSpark {
  double x;
  double y;
  final double radius;
  final double speed;
  final double seed;

  FloatingSpark({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.seed,
  });
}

// --- 1. GOLDEN SPARKS PAINTER (STEP 1: PHONE NUMBER) ---
class InteractiveSparksPainter extends CustomPainter {
  final double progress;
  final List<FloatingSpark> sparks;
  final Offset touchPosition;
  final Color sparkColor;

  InteractiveSparksPainter({
    required this.progress,
    required this.sparks,
    required this.touchPosition,
    required this.sparkColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final touchGlow = Paint()
      ..color = sparkColor.withValues(alpha: 0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 45)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(touchPosition, 90, touchGlow);

    final sparkPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < sparks.length; i++) {
      final spark = sparks[i];
      final currentY = (spark.y - (progress * spark.speed)) % 1.0;
      final waveOffset = math.sin((progress * math.pi * 2) + spark.seed) * 12.0;

      final sparkPos = Offset(
        (spark.x * size.width) + waveOffset,
        currentY * size.height,
      );

      final dist = (sparkPos - touchPosition).distance;
      final touchInfluence = (1.0 - (dist / 140.0)).clamp(0.0, 1.0);

      final dynamicRadius = spark.radius + (touchInfluence * 2.5);
      final alpha = (0.35 + (math.sin(progress * math.pi * 2 + i) * 0.3) + (touchInfluence * 0.35)).clamp(0.0, 0.95);

      sparkPaint.color = (touchInfluence > 0.3 ? goldenYellow : sparkColor).withValues(alpha: alpha);
      canvas.drawCircle(sparkPos, dynamicRadius, sparkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant InteractiveSparksPainter oldDelegate) => true;
}

// --- 2. CONCENTRIC RIPPLES PAINTER (STEP 2: OTP VERIFICATION) ---
class InteractiveRipplesPainter extends CustomPainter {
  final double progress;
  final Offset touchPosition;
  final Color color;

  InteractiveRipplesPainter({
    required this.progress,
    required this.touchPosition,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (int i = 0; i < 4; i++) {
      final ringProgress = (progress + (i * 0.25)) % 1.0;
      final radius = 30.0 + (ringProgress * 180.0);
      final alpha = (1.0 - ringProgress) * 0.45;

      ringPaint.color = color.withValues(alpha: alpha);
      canvas.drawCircle(touchPosition, radius, ringPaint);
    }

    // Glowing core
    canvas.drawCircle(
      touchPosition,
      12,
      Paint()..color = color.withValues(alpha: 0.35)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15),
    );
  }

  @override
  bool shouldRepaint(covariant InteractiveRipplesPainter oldDelegate) => true;
}

// --- 3. SOUND WAVES PAINTER (STEP 3: VOICE PROFILE) ---
class InteractiveSoundWavesPainter extends CustomPainter {
  final double progress;
  final Offset touchPosition;
  final Color color;

  InteractiveSoundWavesPainter({
    required this.progress,
    required this.touchPosition,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final wavePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    for (int w = 0; w < 3; w++) {
      final path = Path();
      final freq = 0.015 + (w * 0.008);
      final phase = (progress * math.pi * 2) + (w * 1.5);
      final baseY = size.height * (0.35 + (w * 0.15));

      path.moveTo(0, baseY);
      for (double x = 0; x <= size.width; x += 6) {
        final distToTouch = (Offset(x, baseY) - touchPosition).distance;
        final touchFactor = (1.0 - (distToTouch / 160)).clamp(0.0, 1.0);
        final amplitude = 18.0 + (touchFactor * 40.0);
        final y = baseY + math.sin((x * freq) + phase) * amplitude;
        path.lineTo(x, y);
      }

      wavePaint.color = color.withValues(alpha: 0.35 - (w * 0.08));
      canvas.drawPath(path, wavePaint);
    }
  }

  @override
  bool shouldRepaint(covariant InteractiveSoundWavesPainter oldDelegate) => true;
}

// --- 4. SHIMMER TILES PAINTER (STEP 4: CRAFT SELECTION) ---
class InteractiveShimmerTilesPainter extends CustomPainter {
  final double progress;
  final Offset touchPosition;
  final Color color;

  InteractiveShimmerTilesPainter({
    required this.progress,
    required this.touchPosition,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final starPaint = Paint()..style = PaintingStyle.fill;
    final random = math.Random(77);

    for (int i = 0; i < 28; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final dist = (Offset(x, y) - touchPosition).distance;
      final touchInfluence = (1.0 - (dist / 120)).clamp(0.0, 1.0);

      final pulse = (math.sin(progress * math.pi * 2 + i) * 0.5 + 0.5) + (touchInfluence * 0.5);
      starPaint.color = (touchInfluence > 0.3 ? Colors.white : color).withValues(alpha: pulse.clamp(0.1, 0.9));

      // Draw diamond craft shimmer
      final diamond = Path()
        ..moveTo(x, y - (4 + touchInfluence * 6))
        ..lineTo(x + (4 + touchInfluence * 6), y)
        ..lineTo(x, y + (4 + touchInfluence * 6))
        ..lineTo(x - (4 + touchInfluence * 6), y)
        ..close();

      canvas.drawPath(diamond, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant InteractiveShimmerTilesPainter oldDelegate) => true;
}

// --- 5. HERITAGE GRID PAINTER (STEP 5: REGION) ---
class InteractiveHeritageGridPainter extends CustomPainter {
  final double progress;
  final Offset touchPosition;
  final Color color;

  InteractiveHeritageGridPainter({
    required this.progress,
    required this.touchPosition,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Longitudinal and latitudinal grid lines
    const step = 50.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // Compass star following touch
    final compassPaint = Paint()
      ..color = goldenYellow.withValues(alpha: 0.65)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final angle = progress * math.pi * 2;
    for (int i = 0; i < 4; i++) {
      final a = angle + (i * math.pi / 2);
      final endX = touchPosition.dx + math.cos(a) * 35;
      final endY = touchPosition.dy + math.sin(a) * 35;
      canvas.drawLine(touchPosition, Offset(endX, endY), compassPaint);
    }
  }

  @override
  bool shouldRepaint(covariant InteractiveHeritageGridPainter oldDelegate) => true;
}

// --- 6. BOKEH APERTURE PAINTER (STEP 6: PHOTO) ---
class InteractiveBokehPainter extends CustomPainter {
  final double progress;
  final Offset touchPosition;
  final Color color;

  InteractiveBokehPainter({
    required this.progress,
    required this.touchPosition,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bokehPaint = Paint()..style = PaintingStyle.fill;
    final random = math.Random(99);

    for (int i = 0; i < 18; i++) {
      final x = random.nextDouble() * size.width;
      final currentY = ((random.nextDouble() * size.height) - (progress * 40)) % size.height;
      final radius = 12.0 + (random.nextDouble() * 25.0);

      final dist = (Offset(x, currentY) - touchPosition).distance;
      final touchZoom = (1.0 - (dist / 140)).clamp(0.0, 1.0);

      bokehPaint.color = (i % 2 == 0 ? color : Colors.white).withValues(
        alpha: (0.12 + (touchZoom * 0.25)).clamp(0.05, 0.45),
      );
      canvas.drawCircle(Offset(x, currentY), radius + (touchZoom * 10), bokehPaint);
    }
  }

  @override
  bool shouldRepaint(covariant InteractiveBokehPainter oldDelegate) => true;
}

// --- 7. GUILLOCHE SEAL PAINTER (STEP 7: GOVT ID) ---
class InteractiveGuillochePainter extends CustomPainter {
  final double progress;
  final Offset touchPosition;
  final Color color;

  InteractiveGuillochePainter({
    required this.progress,
    required this.touchPosition,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rayPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const numRays = 16;
    final baseAngle = progress * math.pi;

    for (int i = 0; i < numRays; i++) {
      final a = baseAngle + (i * math.pi * 2 / numRays);
      final rayLength = 70.0 + (math.sin(progress * math.pi * 4 + i) * 15.0);
      final end = Offset(
        touchPosition.dx + math.cos(a) * rayLength,
        touchPosition.dy + math.sin(a) * rayLength,
      );

      rayPaint.color = color.withValues(alpha: 0.25 + (math.sin(i.toDouble()) * 0.15));
      canvas.drawLine(touchPosition, end, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant InteractiveGuillochePainter oldDelegate) => true;
}
