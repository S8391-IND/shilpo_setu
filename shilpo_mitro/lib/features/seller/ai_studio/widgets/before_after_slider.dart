import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class BeforeAfterSlider extends ConsumerStatefulWidget {
  final String? rawImageUrl;
  final String? enhancedImageUrl;
  final String backdropType;

  const BeforeAfterSlider({
    super.key,
    this.rawImageUrl,
    this.enhancedImageUrl,
    this.backdropType = 'white',
  });

  @override
  ConsumerState<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends ConsumerState<BeforeAfterSlider> {
  double _dividerPosition = 0.5;

  final String _defaultRaw =
      'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80'; // Raw terracotta craft in workshop
  final String _defaultEnhanced =
      'https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?auto=format&fit=crop&w=800&q=80'; // Studio terracotta craft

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
                  _buildBackdropLayer(widget.backdropType, enhancedSrc),

                  // 2. Raw Normal Photo (Left / Clipped Layer)
                  ClipRect(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: _dividerPosition,
                      child: Container(
                        width: constraints.maxWidth,
                        height: constraints.maxHeight,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: NetworkImage(rawSrc),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Container(
                          // subtle grain/warmth overlay showing raw workshop light
                          color: Colors.brown.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                  ),

                  // 3. Golden Divider Line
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

        // Floating Badges: "📸 মূল কারিগরি ছবি (Normal Pic)" vs "✨ এআই স্টুডিও ছবি (Enhanced)"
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

  Widget _buildBackdropLayer(String type, String imageSrc) {
    Color bgFill;
    switch (type) {
      case 'kraft':
        bgFill = const Color(0xFFEADBCE);
        break;
      case 'silk':
        bgFill = const Color(0xFFF3E8FF);
        break;
      case 'dark':
        bgFill = const Color(0xFF1E293B);
        break;
      case 'white':
      default:
        bgFill = const Color(0xFFFAFAFA);
    }

    return Container(
      color: bgFill,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Studio Lighting Radial Highlight
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.7,
                colors: [
                  Colors.white.withValues(alpha: 0.9),
                  bgFill,
                ],
              ),
            ),
          ),

          // Enhanced image with clean alpha shadow
          Image.network(
            imageSrc,
            fit: BoxFit.cover,
          ),
        ],
      ),
    );
  }
}
