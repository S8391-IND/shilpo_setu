import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/features/onboarding/widgets/india_paths.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _pulseController;
  late AnimationController _shimmerController;
  late AnimationController _languageTransitionController;

  // Cinematic timeline intervals
  late Animation<double> _mapOutlineAnimation;
  late Animation<double> _craftNodesAnimation;
  late Animation<double> _threadsConnectAnimation;
  late Animation<double> _legacyTextAnimation;
  late Animation<double> _logoRevealAnimation;
  late Animation<double> _taglineAnimation;

  int _currentIndex = 0;
  int _nextIndex = 1;

  // Multilingual Shlokas & Taglines cycling through Indian languages
  final List<Map<String, String>> _multilingualGreetings = const [
    {
      'lang': 'বাংলা',
      'title': 'শিল্প মিত্র',
      'shloka': 'কাশ্মীর থেকে কন্যাকুমারী · শিল্পের অমর ঐতিহ্য',
      'tagline': 'হাতের কাজ, দেশের গর্ব · মাটির টান, কারিগরের প্রাণ',
    },
    {
      'lang': 'हिन्दी',
      'title': 'शिल्प मित्र',
      'shloka': 'कश्मीर से कन्याकुमारी · कला और शिल्प की अमर विरासत',
      'tagline': 'हुनर से पहचान, देश का गौरव · हाथ की कला, भारत की शान',
    },
    {
      'lang': 'தமிழ்',
      'title': 'சில்போ மித்ரோ',
      'shloka': 'கைவினைப் பொக்கிஷம் · பாரம்பரியத்தின் பெருமை',
      'tagline': 'கைவினைஞர்களின் பெருமை · இந்தியாவின் கலை மரபு',
    },
    {
      'lang': 'తెలుగు',
      'title': 'శిల్పో మిత్రో',
      'shloka': 'చేతివృత్తుల కళా వైభవం · దేశ సంపద',
      'tagline': 'చేతి కళలు, దేశ గౌరవం · గ్రామీణ కళాకారుల వేదిక',
    },
    {
      'lang': 'मराठी',
      'title': 'शिल्प मित्र',
      'shloka': 'मातीची माया · हस्तकलेचा अमर वारसा',
      'tagline': 'हाताची कला, देशाचा अभिमान · परंपरेचे जतन',
    },
    {
      'lang': 'ગુજરાતી',
      'title': 'શિલ્પ મિત્ર',
      'shloka': 'કસબ અને કળાનો અમર વારસો',
      'tagline': 'કારીગરોનું ગૌરવ, દેશની શાન · હસ્તકળાનો સંગમ',
    },
    {
      'lang': 'English',
      'title': 'Shilpo Mitro',
      'shloka': 'Kashmir to Kanyakumari · 5,000 Years of Living Craft',
      'tagline': 'Handmade Pride of India · From Village Hands to the World',
    },
  ];

  // Exact geographical centroids mapped to the official India SVG map
  final List<CraftHub> _craftHubs = const [
    CraftHub(name: 'Kashmir', craft: 'Pashmina & Walnut Wood', x: 0.28, y: 0.09, color: Colors.cyanAccent),
    CraftHub(name: 'Punjab / HP', craft: 'Phulkari & Kullu Shawls', x: 0.26, y: 0.20, color: Colors.lightGreenAccent),
    CraftHub(name: 'Rajasthan', craft: 'Bandhani & Blue Pottery', x: 0.19, y: 0.37, color: saffronGold),
    CraftHub(name: 'Gujarat', craft: 'Ajrakh & Patola Silk', x: 0.11, y: 0.51, color: goldenYellow),
    CraftHub(name: 'Varanasi (UP)', craft: 'Banarasi Brocade & Zari', x: 0.47, y: 0.38, color: Colors.amberAccent),
    CraftHub(name: 'Bengal', craft: 'Baluchari, Kantha & Terracotta', x: 0.67, y: 0.44, color: terracotta),
    CraftHub(name: 'Assam & NE', craft: 'Muga Silk & Bamboo Craft', x: 0.87, y: 0.35, color: paleGreen),
    CraftHub(name: 'Odisha', craft: 'Pattachitra & Silver Filigree', x: 0.48, y: 0.56, color: Colors.deepOrangeAccent),
    CraftHub(name: 'Madhya Pradesh', craft: 'Chanderi & Gond Art', x: 0.35, y: 0.46, color: Colors.orangeAccent),
    CraftHub(name: 'Maharashtra', craft: 'Paithani & Warli Art', x: 0.29, y: 0.62, color: Colors.yellow),
    CraftHub(name: 'Telangana / AP', craft: 'Pochampally & Bidriware', x: 0.42, y: 0.67, color: Colors.tealAccent),
    CraftHub(name: 'Karnataka', craft: 'Channapatna & Mysore Silk', x: 0.28, y: 0.74, color: forestGreen),
    CraftHub(name: 'Tamil Nadu', craft: 'Kanjivaram & Tanjore Art', x: 0.34, y: 0.87, color: skyBlue),
    CraftHub(name: 'Kerala', craft: 'Aranmula Mirror & Woodcraft', x: 0.27, y: 0.88, color: Colors.pinkAccent),
  ];

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 7800),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    // Silky Smooth Language Transition Controller
    _languageTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _mapOutlineAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.0, 0.35, curve: Curves.easeInOutCubic),
    );

    _craftNodesAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.20, 0.50, curve: Curves.easeOutBack),
    );

    _threadsConnectAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.35, 0.65, curve: Curves.easeInOut),
    );

    _legacyTextAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.08, 0.40, curve: Curves.easeInOut),
    );

    _logoRevealAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.55, 0.80, curve: Curves.easeOutBack),
    );

    _taglineAnimation = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.70, 1.0, curve: Curves.easeIn),
    );

    _mainController.forward();

    _startSmoothLanguageCycle();

    _mainController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateToNext();
      }
    });
  }

  void _startSmoothLanguageCycle() async {
    while (mounted) {
      // Hold each language display steadily for 1100ms
      await Future.delayed(const Duration(milliseconds: 1100));
      if (!mounted) break;

      _nextIndex = (_currentIndex + 1) % _multilingualGreetings.length;

      // Animate transition smoothly with easeInOutCubic
      await _languageTransitionController.forward();

      if (mounted) {
        setState(() {
          _currentIndex = _nextIndex;
          _languageTransitionController.reset();
        });
      }
    }
  }

  void _navigateToNext() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenIntro', true);
    if (mounted) {
      context.go('/language');
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    _shimmerController.dispose();
    _languageTransitionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final mapWidth = math.min(size.width * 0.90, 420.0);
    final mapHeight = mapWidth * (2843.0 / 2500.0);

    final currentItem = _multilingualGreetings[_currentIndex];
    final nextItem = _multilingualGreetings[_nextIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF090B12),
      body: Stack(
        children: [
          // Background subtle craft aura & starry cosmic night
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _shimmerController,
              builder: (context, child) {
                return CustomPaint(
                  painter: CosmicAuraPainter(_shimmerController.value),
                );
              },
            ),
          ),

          // Top Header: 5000 Years of Living Heritage + Smooth Multilingual Shloka
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 14.0, left: 16.0, right: 16.0),
                child: AnimatedBuilder(
                  animation: _legacyTextAnimation,
                  builder: (context, child) {
                    final val = _legacyTextAnimation.value;
                    return Opacity(
                      opacity: val.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(0, 15 * (1 - val)),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Heritage Badge & Smooth Language Pill
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: saffronGold.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: saffronGold.withValues(alpha: 0.4)),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.auto_awesome, color: goldenYellow, size: 13),
                                      SizedBox(width: 5),
                                      Text(
                                        '5000 YEARS OF LIVING HERITAGE',
                                        style: TextStyle(
                                          color: goldenYellow,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // Silky Smooth Language Badge Transition
                                AnimatedBuilder(
                                  animation: _languageTransitionController,
                                  builder: (context, child) {
                                    final progress = CurvedAnimation(
                                      parent: _languageTransitionController,
                                      curve: Curves.easeInOutCubic,
                                    ).value;

                                    final activeLang = progress < 0.5 ? currentItem['lang']! : nextItem['lang']!;
                                    final badgeOpacity = (progress < 0.5 ? (1.0 - progress * 2) : ((progress - 0.5) * 2)).clamp(0.0, 1.0);
                                    final badgeScale = 0.85 + (badgeOpacity * 0.15);

                                    return Transform.scale(
                                      scale: badgeScale,
                                      child: Opacity(
                                        opacity: badgeOpacity,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [Color(0xFFEA580C), Color(0xFFC2410C)],
                                            ),
                                            borderRadius: BorderRadius.circular(12),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFFEA580C).withValues(alpha: 0.4),
                                                blurRadius: 6,
                                              ),
                                            ],
                                          ),
                                          child: Text(
                                            activeLang,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'India’s Soul · Crafted By Master Hands',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 5),

                            // Silky Dual-Layer Shloka Crossfade
                            SizedBox(
                              height: 24,
                              child: AnimatedBuilder(
                                animation: _languageTransitionController,
                                builder: (context, child) {
                                  final progress = CurvedAnimation(
                                    parent: _languageTransitionController,
                                    curve: Curves.easeInOutCubic,
                                  ).value;

                                  return Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      // Outgoing Shloka (slides up & fades out)
                                      Opacity(
                                        opacity: (1.0 - progress).clamp(0.0, 1.0),
                                        child: Transform.translate(
                                          offset: Offset(0, -12 * progress),
                                          child: Text(
                                            currentItem['shloka']!,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              color: saffronGold,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                              fontStyle: FontStyle.italic,
                                              shadows: [Shadow(color: Colors.black87, blurRadius: 4)],
                                            ),
                                          ),
                                        ),
                                      ),

                                      // Incoming Shloka (rises from bottom & fades in)
                                      Opacity(
                                        opacity: progress.clamp(0.0, 1.0),
                                        child: Transform.translate(
                                          offset: Offset(0, 12 * (1.0 - progress)),
                                          child: Text(
                                            nextItem['shloka']!,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              color: saffronGold,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                              fontStyle: FontStyle.italic,
                                              shadows: [Shadow(color: Colors.black87, blurRadius: 4)],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // Central Official Vector Map of India Animation
          Center(
            child: SizedBox(
              width: mapWidth,
              height: mapHeight,
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _mainController,
                  _pulseController,
                  _shimmerController,
                ]),
                builder: (context, child) {
                  return CustomPaint(
                    painter: OfficialIndiaMapPainter(
                      outlineProgress: _mapOutlineAnimation.value,
                      nodesProgress: _craftNodesAnimation.value,
                      threadsProgress: _threadsConnectAnimation.value,
                      pulseValue: _pulseController.value,
                      shimmerValue: _shimmerController.value,
                      hubs: _craftHubs,
                    ),
                    size: Size(mapWidth, mapHeight),
                  );
                },
              ),
            ),
          ),

          // Bottom Brand Reveal: Seamless Dual Crossfade for Title & Tagline
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24.0, left: 16.0, right: 16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _logoRevealAnimation,
                      builder: (context, child) {
                        final val = _logoRevealAnimation.value;
                        return Transform.scale(
                          scale: val.clamp(0.0, 1.0),
                          child: Opacity(
                            opacity: val.clamp(0.0, 1.0),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const RadialGradient(
                                      colors: [saffronGold, terracotta],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: saffronGold.withValues(alpha: 0.6),
                                        blurRadius: 25,
                                        spreadRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(Icons.front_hand_rounded, color: Colors.white, size: 32),
                                ),
                                const SizedBox(height: 8),

                                // Silky Smooth Multilingual Title Crossfade
                                SizedBox(
                                  height: 32,
                                  child: AnimatedBuilder(
                                    animation: _languageTransitionController,
                                    builder: (context, child) {
                                      final progress = CurvedAnimation(
                                        parent: _languageTransitionController,
                                        curve: Curves.easeInOutCubic,
                                      ).value;

                                      return Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          // Outgoing Title
                                          Opacity(
                                            opacity: (1.0 - progress).clamp(0.0, 1.0),
                                            child: Transform.scale(
                                              scale: 1.0 - (0.08 * progress),
                                              child: Text(
                                                '${currentItem['title']} • Shilpo Mitro',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 1.1,
                                                ),
                                              ),
                                            ),
                                          ),

                                          // Incoming Title
                                          Opacity(
                                            opacity: progress.clamp(0.0, 1.0),
                                            child: Transform.scale(
                                              scale: 0.92 + (0.08 * progress),
                                              child: Text(
                                                '${nextItem['title']} • Shilpo Mitro',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 1.1,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 6),

                    // Silky Smooth Multilingual Tagline Crossfade
                    AnimatedBuilder(
                      animation: _taglineAnimation,
                      builder: (context, child) {
                        final val = _taglineAnimation.value;
                        return Opacity(
                          opacity: val.clamp(0.0, 1.0),
                          child: SizedBox(
                            height: 22,
                            child: AnimatedBuilder(
                              animation: _languageTransitionController,
                              builder: (context, child) {
                                final progress = CurvedAnimation(
                                  parent: _languageTransitionController,
                                  curve: Curves.easeInOutCubic,
                                );

                                return Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Outgoing Tagline
                                    Opacity(
                                      opacity: (1.0 - progress.value).clamp(0.0, 1.0),
                                      child: Transform.translate(
                                        offset: Offset(0, -8 * progress.value),
                                        child: Text(
                                          currentItem['tagline']!,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: goldenYellow.withValues(alpha: 0.95),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Incoming Tagline
                                    Opacity(
                                      opacity: progress.value.clamp(0.0, 1.0),
                                      child: Transform.translate(
                                        offset: Offset(0, 8 * (1.0 - progress.value)),
                                        child: Text(
                                          nextItem['tagline']!,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: goldenYellow.withValues(alpha: 0.95),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Top-right Skip Button
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextButton.icon(
                  onPressed: _navigateToNext,
                  icon: const Icon(Icons.fast_forward_rounded, color: Colors.white60, size: 18),
                  label: const Text(
                    'SKIP',
                    style: TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CraftHub {
  final String name;
  final String craft;
  final double x;
  final double y;
  final Color color;

  const CraftHub({
    required this.name,
    required this.craft,
    required this.x,
    required this.y,
    required this.color,
  });
}

class OfficialIndiaMapPainter extends CustomPainter {
  final double outlineProgress;
  final double nodesProgress;
  final double threadsProgress;
  final double pulseValue;
  final double shimmerValue;
  final List<CraftHub> hubs;

  OfficialIndiaMapPainter({
    required this.outlineProgress,
    required this.nodesProgress,
    required this.threadsProgress,
    required this.pulseValue,
    required this.shimmerValue,
    required this.hubs,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Paints for authentic state geometry
    final fillOpacity = (outlineProgress * 0.22).clamp(0.0, 0.22);
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          saffronGold.withValues(alpha: fillOpacity * 1.1),
          terracotta.withValues(alpha: fillOpacity),
          indigoDeep.withValues(alpha: fillOpacity * 0.8),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = goldenYellow.withValues(alpha: (outlineProgress * 0.75).clamp(0.0, 0.75))
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 2. Draw official state-by-state vector paths of India
    IndiaPaths.drawIndia(canvas, size, fillPaint, strokePaint);

    // 3. Golden Weaving Threads connecting Craft Hubs across India
    if (threadsProgress > 0.0) {
      final threadPaint = Paint()
        ..color = goldenYellow.withValues(alpha: threadsProgress * 0.65)
        ..strokeWidth = 1.3
        ..style = PaintingStyle.stroke;

      for (int i = 0; i < hubs.length; i++) {
        for (int j = i + 1; j < hubs.length; j++) {
          final dist = math.sqrt(math.pow(hubs[i].x - hubs[j].x, 2) + math.pow(hubs[i].y - hubs[j].y, 2));
          if (dist < 0.38) {
            final start = Offset(hubs[i].x * w, hubs[i].y * h);
            final end = Offset(hubs[j].x * w, hubs[j].y * h);
            final midX = (start.dx + end.dx) / 2 + math.sin(shimmerValue * math.pi * 2 + i) * 6;
            final midY = (start.dy + end.dy) / 2 - 10;

            final arcPath = Path()
              ..moveTo(start.dx, start.dy)
              ..quadraticBezierTo(midX, midY, end.dx, end.dy);

            canvas.drawPath(arcPath, threadPaint);
          }
        }
      }
    }

    // 4. Pulsing Regional Craft Nodes on exact State Centroids
    if (nodesProgress > 0.0) {
      for (int i = 0; i < hubs.length; i++) {
        final hub = hubs[i];
        final nodePos = Offset(hub.x * w, hub.y * h);
        final stagger = ((nodesProgress * hubs.length) - i).clamp(0.0, 1.0);

        if (stagger > 0) {
          final pulseRadius = 4.0 + (pulseValue * 4.0);

          // Outer pulsing halo
          final haloPaint = Paint()
            ..color = hub.color.withValues(alpha: (0.4 * (1 - pulseValue)) * stagger)
            ..style = PaintingStyle.fill;
          canvas.drawCircle(nodePos, pulseRadius + 6, haloPaint);

          // Inner solid craft bead
          final nodePaint = Paint()
            ..color = hub.color.withValues(alpha: stagger)
            ..style = PaintingStyle.fill;
          canvas.drawCircle(nodePos, 3.5, nodePaint);

          // Golden center core
          canvas.drawCircle(nodePos, 1.8, Paint()..color = Colors.white);

          // Regional Craft Label Tag on prominent hubs
          if (nodesProgress > 0.7 && (i == 0 || i == 2 || i == 5 || i == 6 || i == 12)) {
            final textPainter = TextPainter(
              text: TextSpan(
                text: hub.craft.split('&').first.trim(),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: (nodesProgress - 0.7) / 0.3 * 0.95),
                  fontSize: 8.5,
                  fontWeight: FontWeight.w600,
                  shadows: const [
                    Shadow(color: Colors.black, blurRadius: 4),
                  ],
                ),
              ),
              textDirection: TextDirection.ltr,
            )..layout();

            final textOffset = Offset(
              nodePos.dx - (textPainter.width / 2),
              nodePos.dy + 8,
            );
            textPainter.paint(canvas, textOffset);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant OfficialIndiaMapPainter oldDelegate) => true;
}

class CosmicAuraPainter extends CustomPainter {
  final double progress;
  CosmicAuraPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final starPaint = Paint()..color = Colors.white;

    for (int i = 0; i < 40; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = 0.5 + random.nextDouble() * 1.5;
      final alpha = (math.sin(progress * math.pi * 2 + i) * 0.5 + 0.5) * 0.6;

      starPaint.color = Colors.white.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), radius, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CosmicAuraPainter oldDelegate) => true;
}
