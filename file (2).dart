import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/core/services/voice_assistant_service.dart';
import 'package:shilpo_mitro/core/widgets/voice_assistant_companion.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';
import '../providers/image_processing_provider.dart';
import '../services/ai_background_remover_service.dart';

class CameraCaptureScreen extends ConsumerStatefulWidget {
  const CameraCaptureScreen({super.key});

  @override
  ConsumerState<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends ConsumerState<CameraCaptureScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  final ImagePicker _picker = ImagePicker();

  bool _isFlashing = false;
  bool _isBusy = false; // guards double-taps while the picker is open
  int _selectedCraftIndex = 0;

  static const List<Map<String, String>> _sampleCrafts = [
    {
      'title': 'মাটির ফুলদানি / Terracotta Vase',
      'titleClean': 'বিষ্ণুপুরি টেরাকোটা ফুলদানি',
      'category': 'পোড়ামাটি ও মৃৎশিল্প',
      'image': '[images.unsplash.com](https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80)',
      'enhanced': '[images.unsplash.com](https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?auto=format&fit=crop&w=800&q=80)',
      'icon': '🏺',
    },
    {
      'title': 'জামদানি শাড়ি / Handloom Saree',
      'titleClean': 'শান্তিপুরী হাতে বোনা জামদানি শাড়ি',
      'category': 'তাঁত ও টেক্সটাইল',
      'image': '[images.unsplash.com](https://images.unsplash.com/photo-1606744837616-56c9a5c6a6eb?auto=format&fit=crop&w=800&q=80)',
      'enhanced': '[images.unsplash.com](https://images.unsplash.com/photo-1617627143750-d86bc21e42bb?auto=format&fit=crop&w=800&q=80)',
      'icon': '🧶',
    },
    {
      'title': 'কাঠের হাতি / Wooden Elephant',
      'titleClean': 'নতুনগ্রাম হস্তনির্মিত পেঁচা ও হাতি ভাস্কর্য',
      'category': 'কাঠের ভাস্কর্য',
      'image': '[images.unsplash.com](https://images.unsplash.com/photo-1544816155-12df9643f363?auto=format&fit=crop&w=800&q=80)',
      'enhanced': '[images.unsplash.com](https://images.unsplash.com/photo-1579783902614-a3fb3927b675?auto=format&fit=crop&w=800&q=80)',
      'icon': '🪵',
    },
    {
      'title': 'ডোকরা ভাস্কর্য / Dokra Metal Art',
      'titleClean': 'বিকনা ডোকরা প্রাচীন পিতল নৃত্যশিল্পী',
      'category': 'ধাতব ঢালাই ও ডোকরা',
      'image': '[images.unsplash.com](https://images.unsplash.com/photo-1582560475093-ba66accbc424?auto=format&fit=crop&w=800&q=80)',
      'enhanced': '[images.unsplash.com](https://images.unsplash.com/photo-1534447677768-be436bb09401?auto=format&fit=crop&w=800&q=80)',
      'icon': '⚒',
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final loc = AppLoc(ref.read(selectedLanguageProvider));
      final msg = ref.read(voiceAssistantProvider.notifier).getCameraGuidance(loc);
      ref.read(voiceAssistantProvider.notifier).speak(message: msg);
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------- pipeline

  /// Shared entry point for camera + gallery. Never falls back to presets:
  /// user cancellation returns silently, real failures show a snackbar.
  Future<void> _acquireImage(ImageSource source) async {
    if (_isBusy) return;
    _isBusy = true;
    try {
      // image_picker drives the Android/iOS permission flow itself —
      // no manual permission gate needed (and none should block here).
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 88,
        maxWidth: 1600,
        maxHeight: 1600,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (file == null) return; // user cancelled — do nothing, no preset

      final Uint8List bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        _showError('ছবিটি পড়া যায়নি, আবার চেষ্টা করুন / Could not read the photo.');
        return;
      }
      if (!mounted) return;

      setState(() => _isFlashing = true);

      final craft = _sampleCrafts[_selectedCraftIndex];
      ref.read(customImageBytesProvider.notifier).state = bytes;
      ref.read(isolatedTransparentBytesProvider.notifier).state = null;
      ref.read(selectedCraftTitleProvider.notifier).state = craft['titleClean']!;
      ref.read(selectedCraftCategoryProvider.notifier).state = craft['category']!;
      ref.read(rawImageUrlProvider.notifier).state = file.path;
      ref.read(enhancedImageUrlProvider.notifier).state = file.path;

      // Fire-and-forget: segmentation runs in a compute() isolate while the
      // user is already looking at the enhance screen.
      _startCutout(bytes);

      await Future.delayed(const Duration(milliseconds: 140));
      if (!mounted) return;
      setState(() => _isFlashing = false);

      context.push('/seller/dashboard/studio/enhance');
    } catch (e) {
      if (kDebugMode) print('Image acquisition error: $e');
      _showError(source == ImageSource.camera
          ? 'ক্যামেরা চালু করতে সমস্যা হয়েছে / Camera unavailable.'
          : 'গ্যালারি খুলতে সমস্যা হয়েছে / Gallery unavailable.');
    } finally {
      _isBusy = false;
      if (mounted && _isFlashing) setState(() => _isFlashing = false);
    }
  }

  void _startCutout(Uint8List bytes) {
    // Capture notifiers BEFORE any await: providers are app-scoped, so these
    // stay valid even if this screen is disposed mid-processing.
    final processing = ref.read(isCutoutProcessingProvider.notifier);
    final isolated = ref.read(isolatedTransparentBytesProvider.notifier);
    final source = ref.read(customImageBytesProvider);

    processing.state = true;
    AiBackgroundRemoverService.isolateSubject(bytes).then((png) {
      // Ignore stale results if the user captured a newer photo meanwhile.
      if (ref.read(customImageBytesProvider) == source || !mounted) {
        isolated.state = png; // null => compositor falls back to ColorFiltered
      }
      processing.state = false;
    });
  }

  void _useSamplePreset() {
    setState(() => _isFlashing = true);
    Future.delayed(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      setState(() => _isFlashing = false);

      final craft = _sampleCrafts[_selectedCraftIndex];
      ref.read(selectedCraftTitleProvider.notifier).state = craft['titleClean']!;
      ref.read(selectedCraftCategoryProvider.notifier).state = craft['category']!;
      ref.read(rawImageUrlProvider.notifier).state = craft['image']!;
      ref.read(enhancedImageUrlProvider.notifier).state = craft['enhanced']!;
      ref.read(customImageBytesProvider.notifier).state = null;
      ref.read(isolatedTransparentBytesProvider.notifier).state = null;

      context.push('/seller/dashboard/studio/enhance');
    });
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  // --------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final loc = AppLoc(ref.watch(selectedLanguageProvider));
    final currentCraft = _sampleCrafts[_selectedCraftIndex];
    final cameraGuidance =
        ref.read(voiceAssistantProvider.notifier).getCameraGuidance(loc);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              currentCraft['image']!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF1E140C),
                child: const Center(
                  child: Icon(Icons.camera_alt_outlined, color: Colors.white24, size: 80),
                ),
              ),
            ),
          ),

          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.75),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.85),
                  ],
                  stops: const [0.0, 0.28, 0.65, 1.0],
                ),
              ),
            ),
          ),

          // Golden Rule-of-Thirds framing grid + viewfinder box
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.82,
              height: MediaQuery.of(context).size.height * 0.44,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 1.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _RuleOfThirdsPainter()),
                  ),
                  _buildCorner(Alignment.topLeft),
                  _buildCorner(Alignment.topRight),
                  _buildCorner(Alignment.bottomLeft),
                  _buildCorner(Alignment.bottomRight),
                  Center(
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: saffronGold.withValues(alpha: 0.8),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Text(
                          loc.s_cameraStudioTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), // balances the close button
                    ],
                  ),
                ),

                VoiceAssistantCompanion(customMessage: cameraGuidance, autoPlay: false),

                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _sampleCrafts.length,
                    itemBuilder: (context, index) {
                      final isSelected = index == _selectedCraftIndex;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(
                            '${_sampleCrafts[index]['icon']} '
                            '${_sampleCrafts[index]['title']!.split('/')[0].trim()}',
                            style: TextStyle(
                              color: isSelected ? Colors.black : Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 11.5,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: goldenYellow,
                          backgroundColor: Colors.black.withValues(alpha: 0.5),
                          side: BorderSide(
                            color: isSelected ? goldenYellow : Colors.white24,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedCraftIndex = index),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),

                // Demo preset is an EXPLICIT user action only.
                GestureDetector(
                  onTap: _useSamplePreset,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: saffronGold.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: saffronGold.withValues(alpha: 0.6)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome, color: goldenYellow, size: 13),
                        SizedBox(width: 5),
                        Text(
                          'বা এই নমুনা ক্রাফট দিয়ে টেস্ট করুন / Test with Demo Craft',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text(
                  loc.s_cameraInstruction,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _roundControl(
                      icon: Icons.photo_library_rounded,
                      onTap: () => _acquireImage(ImageSource.gallery),
                    ),
                    GestureDetector(
                      onTap: () => _acquireImage(ImageSource.camera),
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          return Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                              boxShadow: [
                                BoxShadow(
                                  color: saffronGold.withValues(
                                    alpha: 0.4 + _pulseController.value * 0.4,
                                  ),
                                  blurRadius: 20,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Container(
                                width: 66,
                                height: 66,
                                decoration: const BoxDecoration(
                                  color: saffronGold,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    _roundControl(
                      icon: Icons.flip_camera_ios_rounded,
                      onTap: () => setState(() {
                        _selectedCraftIndex =
                            (_selectedCraftIndex + 1) % _sampleCrafts.length;
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (_isFlashing)
            const Positioned.fill(child: ColoredBox(color: Colors.white)),
        ],
      ),
    );
  }

  Widget _roundControl({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white38),
        ),
        child: Icon(icon, color: Colors.white, size: 26),
      ),
    );
  }

  Widget _buildCorner(Alignment alignment) {
    final isTop = alignment == Alignment.topLeft || alignment == Alignment.topRight;
    final isLeft = alignment == Alignment.topLeft || alignment == Alignment.bottomLeft;
    return Align(
      alignment: alignment,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          border: Border(
            top: isTop ? const BorderSide(color: saffronGold, width: 4) : BorderSide.none,
            bottom: !isTop ? const BorderSide(color: saffronGold, width: 4) : BorderSide.none,
            left: isLeft ? const BorderSide(color: saffronGold, width: 4) : BorderSide.none,
            right: !isLeft ? const BorderSide(color: saffronGold, width: 4) : BorderSide.none,
          ),
        ),
      ),
    );
  }
}

/// Golden rule-of-thirds overlay inside the viewfinder frame.
class _RuleOfThirdsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF59E0B).withValues(alpha: 0.35)
      ..strokeWidth = 0.8;
    for (final f in const [1 / 3, 2 / 3]) {
      canvas.drawLine(Offset(size.width * f, 0), Offset(size.width * f, size.height), paint);
      canvas.drawLine(Offset(0, size.height * f), Offset(size.width, size.height * f), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
