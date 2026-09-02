import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';
import '../providers/image_processing_provider.dart';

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

  static const String _defaultRaw =
      '[images.unsplash.com](https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80)';
  static const String _defaultEnhanced =
      '[images.unsplash.com](https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?auto=format&fit=crop&w=800&q=80)';

  void _updateDivider(double dx, double width) {
    setState(() {
      _dividerPosition = (_dividerPosition + dx / width).clamp(0.05, 0.95);
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLoc(ref.watch(selectedLanguageProvider));
    final isProcessing = ref.watch(isCutoutProcessingProvider);

    final rawSrc = widget.rawImageUrl ?? _defaultRaw;
    final enhancedSrc = widget.enhancedImageUrl ?? _defaultEnhanced;

    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (d) => _updateDivider(d.delta.dx, w),
              onTapDown: (d) => setState(() {
                _dividerPosition = (d.localPosition.dx / w).clamp(0.05, 0.95);
              }),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // ---- AFTER: full studio replacement (base layer) ----
                  _buildStudioLayer(
                    widget.backdropType,
                    enhancedSrc,
                    widget.customBytes,
                    widget.isolatedTransparentBytes,
                    isProcessing,
                  ),

                  // ---- BEFORE: raw workshop photo (clipped left) ----
                  ClipRect(
                    clipper: _LeftClipper(_dividerPosition),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        widget.customBytes != null
                            ? Image.memory(widget.customBytes!,
                                fit: BoxFit.cover, gaplessPlayback: true)
                            : Image.network(rawSrc, fit: BoxFit.cover),
                        // Subtle warm cast: raw workshop tungsten light
                        ColoredBox(
                          color: Colors.brown.withValues(alpha: 0.18),
                        ),
                      ],
                    ),
                  ),

                  // ---- Divider line ----
                  Positioned(
                    left: w * _dividerPosition - 2,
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

                  // ---- Drag handle (wide hit target) ----
                  Positioned(
                    left: w * _dividerPosition - 28,
                    top: constraints.maxHeight / 2 - 28,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragUpdate: (d) => _updateDivider(d.delta.dx, w),
                      child: SizedBox(
                        width: 56,
                        height: 56,
                        child: Center(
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
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),

        _badge(
          top: 14,
          left: 14,
          icon: Icons.camera_alt_outlined,
          label: loc.s_originalPic,
          dark: true,
        ),
        _badge(
          top: 14,
          right: 14,
          icon: Icons.auto_awesome,
          label: loc.s_studioHd,
          dark: false,
        ),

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

  // ------------------------------------------------------- studio layer

  Widget _buildStudioLayer(
    String type,
    String imageSrc,
    Uint8List? customBytes,
    Uint8List? isolatedBytes,
    bool isProcessing,
  ) {
    final preset = _BackdropPreset.of(type);

    return Container(
      color: preset.fill,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Softbox radial illumination
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 0.85,
                colors: [
                  type == 'dark'
                      ? const Color(0xFF1E293B)
                      : Colors.white.withValues(alpha: 0.95),
                  preset.fill,
                ],
                stops: const [0.3, 1.0],
              ),
            ),
          ),

          // 2. Grounding contact shadow (under the subject)
          if (isolatedBytes != null)
            Positioned(
              bottom: 22,
              left: 44,
              right: 44,
              height: 30,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: type == 'dark' ? 0.6 : 0.28,
                      ),
                      blurRadius: 28,
                      spreadRadius: 6,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
              ),
            ),

          // 3. Subject: isolated PNG > color-graded original > network demo
          if (isolatedBytes != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 34),
              child: Center(
                child: Image.memory(
                  isolatedBytes,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.high,
                ),
              ),
            )
          else if (customBytes != null)
            ColorFiltered(
              colorFilter: ColorFilter.matrix(preset.colorMatrix),
              child: Image.memory(customBytes,
                  fit: BoxFit.cover, gaplessPlayback: true),
            )
          else
            Image.network(imageSrc, fit: BoxFit.cover),

          // 4. Rim glow / vignette
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.0, -0.2),
                radius: 0.9,
                colors: [
                  Colors.transparent,
                  preset.rim.withValues(alpha: 0.08),
                  type == 'dark'
                      ? Colors.black.withValues(alpha: 0.35)
                      : Colors.white.withValues(alpha: 0.2),
                ],
                stops: const [0.65, 0.85, 1.0],
              ),
            ),
          ),

          // 5. Status badge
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
                  if (isProcessing)
                    const SizedBox(
                      width: 10,
                      height: 10,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        color: Colors.white,
                      ),
                    )
                  else
                    Icon(Icons.light_mode_rounded, color: preset.rim, size: 11),
                  const SizedBox(width: 4),
                  Text(
                    isProcessing
                        ? 'AI Cutout Processing…'
                        : 'AI Studio Lighting Active (${type.toUpperCase()})',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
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

  Widget _badge({
    required double top,
    double? left,
    double? right,
    required IconData icon,
    required String label,
    required bool dark,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: dark ? Colors.black.withValues(alpha: 0.75) : null,
          gradient: dark
              ? null
              : const LinearGradient(
                  colors: [Color(0xFFEA580C), Color(0xFFD97706)],
                ),
          borderRadius: BorderRadius.circular(20),
          border: dark ? Border.all(color: Colors.white24) : null,
          boxShadow:
              dark ? null : const [BoxShadow(color: Colors.black38, blurRadius: 4)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 13),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Clips the "before" layer without distorting it (unlike Align widthFactor,
/// which re-lays-out and can shift BoxFit.cover framing while dragging).
class _LeftClipper extends CustomClipper<Rect> {
  final double fraction;
  _LeftClipper(this.fraction);

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_LeftClipper oldClipper) => oldClipper.fraction != fraction;
}

class _BackdropPreset {
  final Color fill;
  final Color rim;
  final List<double> colorMatrix;
  const _BackdropPreset(this.fill, this.rim, this.colorMatrix);

  static _BackdropPreset of(String type) {
    switch (type) {
      case 'kraft':
        return const _BackdropPreset(Color(0xFFEADBCE), Color(0xFFD97706), [
          1.18, 0.02, 0.00, 0.0, 15,
          0.02, 1.14, 0.00, 0.0, 10,
          0.00, 0.02, 1.05, 0.0, 5,
          0.00, 0.00, 0.00, 1.0, 0,
        ]);
      case 'silk':
        return const _BackdropPreset(Color(0xFFF3E8FF), Color(0xFF9333EA), [
          1.12, 0.00, 0.04, 0.0, 12,
          0.00, 1.10, 0.02, 0.0, 8,
          0.02, 0.00, 1.20, 0.0, 15,
          0.00, 0.00, 0.00, 1.0, 0,
        ]);
      case 'dark':
        return const _BackdropPreset(Color(0xFF0F172A), Color(0xFFF59E0B), [
          1.25, 0.00, 0.00, 0.0, 18,
          0.00, 1.22, 0.00, 0.0, 14,
          0.00, 0.00, 1.15, 0.0, 8,
          0.00, 0.00, 0.00, 1.0, 0,
        ]);
      default: // 'white'
        return const _BackdropPreset(Color(0xFFFAFAFA), Color(0xFF3B82F6), [
          1.15, 0.00, 0.00, 0.0, 20,
          0.00, 1.15, 0.00, 0.0, 20,
          0.00, 0.00, 1.15, 0.0, 20,
          0.00, 0.00, 0.00, 1.0, 0,
        ]);
    }
  }
}
