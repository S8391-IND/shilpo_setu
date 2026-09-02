import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class BeforeAfterSlider extends ConsumerStatefulWidget {
  final String? rawImageUrl;
  final String? enhancedImageUrl;
  final Uint8List? customBytes;
  final Uint8List? isolatedTransparentBytes;
  final String backdropType;

  const BeforeAfterSlider({
    super.key,
    this.rawImageUrl,
    this.enhancedImageUrl,
    this.customBytes,
    this.isolatedTransparentBytes,
    this.backdropType = 'white',
  });

  @override
  ConsumerState<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends ConsumerState<BeforeAfterSlider> {
  double _dividerPosition = 0.5;

  final String _defaultRaw =
      'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80';
  final String _defaultEnhanced =
      'https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?auto=format&fit=crop&w=800&q=80';

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    final rawSrc = widget.rawImageUrl ?? _defaultRaw;
    final enhancedSrc = widget.enhancedImageUrl ?? _defaultEnhanced;

    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              onHorizontalDragUpdate: (details) {
                setState(() {
                  _dividerPosition += details.delta.dx / constraints.maxWidth;
                  _dividerPosition = _dividerPosition.clamp(0.05, 0.95);
                });
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // 1. Enhanced Studio Image (Right / Base Layer)
                  _buildBackdropLayer(
                    widget.backdropType,
                    enhancedSrc,
                    widget.customBytes,
                    widget.isolatedTransparentBytes,
                  ),

                  // 2. Raw Normal Photo (Left / Clipped Layer)
                  ClipRect(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: _dividerPosition,
                      child: Container(
                        width: constraints.maxWidth,
                        height: constraints.maxHeight,
                        decoration: BoxDecoration(
                          image: widget.customBytes != null
                              ? DecorationImage(
                                  image: MemoryImage(widget.customBytes!),
                                  fit: BoxFit.cover,
                                )
                              : DecorationImage(
                                  image: NetworkImage(rawSrc),
                                  fit: BoxFit.cover,
                                ),
                        ),
                        child: Container(
                          // Subtle warm grain overlay showing raw workshop light
                          color: Colors.brown.withValues(alpha: 0.18),
                        ),
                      ),
                    ),
                  ),

                  // 3. Divider Line
                  Positioned(
                    left: constraints.maxWidth * _dividerPosition - 2,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 4,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 4. Dragger Handle Button
                  Positioned(
                    left: constraints.maxWidth * _dividerPosition - 20,
                    top: constraints.maxHeight / 2 - 20,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [saffronGold, goldenYellow],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.swap_horiz_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),

        // Floating Badges
        Positioned(
          top: 14,
          left: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 13),
                const SizedBox(width: 5),
                Text(
                  loc.s_originalPic,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),

        Positioned(
          top: 14,
          right: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEA580C), Color(0xFFD97706)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(color: Colors.black38, blurRadius: 4),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome, color: Colors.white, size: 13),
                const SizedBox(width: 5),
                Text(
                  loc.s_studioHd,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bottom Instruction Pill
        Positioned(
          bottom: 12,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                loc.s_sliderInstruction,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackdropLayer(
    String type,
    String imageSrc,
    Uint8List? customBytes,
    Uint8List? isolatedBytes,
  ) {
    Color bgFill;
    Color rimColor;
    List<double> colorMatrix;

    switch (type) {
      case 'kraft':
        bgFill = const Color(0xFFEADBCE);
        rimColor = const Color(0xFFD97706);
        colorMatrix = const [
          1.18, 0.02, 0.00, 0.0, 15,
          0.02, 1.14, 0.00, 0.0, 10,
          0.00, 0.02, 1.05, 0.0, 5,
          0.00, 0.00, 0.00, 1.0, 0,
        ];
        break;
      case 'silk':
        bgFill = const Color(0xFFF3E8FF);
        rimColor = const Color(0xFF9333EA);
        colorMatrix = const [
          1.12, 0.00, 0.04, 0.0, 12,
          0.00, 1.10, 0.02, 0.0, 8,
          0.02, 0.00, 1.20, 0.0, 15,
          0.00, 0.00, 0.00, 1.0, 0,
        ];
        break;
      case 'dark':
        bgFill = const Color(0xFF0F172A);
        rimColor = const Color(0xFFF59E0B);
        colorMatrix = const [
          1.25, 0.00, 0.00, 0.0, 18,
          0.00, 1.22, 0.00, 0.0, 14,
          0.00, 0.00, 1.15, 0.0, 8,
          0.00, 0.00, 0.00, 1.0, 0,
        ];
        break;
      case 'white':
      default:
        bgFill = const Color(0xFFFAFAFA);
        rimColor = const Color(0xFF3B82F6);
        colorMatrix = const [
          1.15, 0.00, 0.00, 0.0, 20,
          0.00, 1.15, 0.00, 0.0, 20,
          0.00, 0.00, 1.15, 0.0, 20,
          0.00, 0.00, 0.00, 1.0, 0,
        ];
    }

    return Container(
      color: bgFill,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Studio Lighting Radial Gradient (Softbox illumination)
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.85,
                colors: [
                  type == 'dark'
                      ? const Color(0xFF1E293B)
                      : Colors.white.withValues(alpha: 0.95),
                  bgFill,
                ],
                stops: const [0.3, 1.0],
              ),
            ),
          ),

          // 2. Raytraced Soft Studio Drop Shadow under Subject
          Positioned(
            bottom: 25,
            left: 40,
            right: 40,
            height: 35,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: type == 'dark' ? 0.6 : 0.28),
                    blurRadius: 28,
                    spreadRadius: 6,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
            ),
          ),

          // 3. Studio AI Enhanced Craft with Background Removal
          if (isolatedBytes != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Center(
                child: Image.memory(
                  isolatedBytes,
                  fit: BoxFit.contain,
                ),
              ),
            )
          else if (customBytes != null)
            ColorFiltered(
              colorFilter: ColorFilter.matrix(colorMatrix),
              child: Image.memory(
                customBytes,
                fit: BoxFit.cover,
              ),
            )
          else
            Image.network(
              imageSrc,
              fit: BoxFit.cover,
            ),

          // 4. Subtle Studio Soft Vignette / Rim Glow
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.0, -0.2),
                radius: 0.9,
                colors: [
                  Colors.transparent,
                  rimColor.withValues(alpha: 0.08),
                  type == 'dark' ? Colors.black.withValues(alpha: 0.35) : Colors.white.withValues(alpha: 0.2),
                ],
                stops: const [0.65, 0.85, 1.0],
              ),
            ),
          ),

          // 5. Studio Raytracing Badge Indicator
          Positioned(
            bottom: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white24, width: 0.8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.light_mode_rounded, color: rimColor, size: 11),
                  const SizedBox(width: 4),
                  Text(
                    'AI Studio Lighting Active (${type.toUpperCase()})',
                    style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold),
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
