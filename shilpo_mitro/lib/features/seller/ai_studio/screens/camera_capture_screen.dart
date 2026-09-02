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

class CameraCaptureScreen extends ConsumerStatefulWidget {
  const CameraCaptureScreen({super.key});

  @override
  ConsumerState<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends ConsumerState<CameraCaptureScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  final ImagePicker _picker = ImagePicker();

  bool _isFlashOn = false;
  bool _isFlashing = false;
  int _selectedCraftIndex = 0;

  final List<Map<String, String>> _sampleCrafts = [
    {
      'title': 'মাটির ফুলদানি / Terracotta Vase',
      'titleClean': 'বিষ্ণুপুরি টেরাকোটা ফুলদানি',
      'category': 'পোড়ামাটি ও মৃৎশিল্প',
      'image': 'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80',
      'enhanced': 'https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?auto=format&fit=crop&w=800&q=80',
      'icon': '🏺',
    },
    {
      'title': 'জামদানি শাড়ি / Handloom Saree',
      'titleClean': 'শান্তিপুরী হাতে বোনা জামদানি শাড়ি',
      'category': 'তাঁত ও টেক্সটাইল',
      'image': 'https://images.unsplash.com/photo-1606744837616-56c9a5c6a6eb?auto=format&fit=crop&w=800&q=80',
      'enhanced': 'https://images.unsplash.com/photo-1617627143750-d86bc21e42bb?auto=format&fit=crop&w=800&q=80',
      'icon': '🧶',
    },
    {
      'title': 'কাঠের হাতি / Wooden Elephant',
      'titleClean': 'নতুনগ্রাম হস্তনির্মিত পেঁচা ও হাতি ভাস্কর্য',
      'category': 'কাঠের ভাস্কর্য',
      'image': 'https://images.unsplash.com/photo-1544816155-12df9643f363?auto=format&fit=crop&w=800&q=80',
      'enhanced': 'https://images.unsplash.com/photo-1579783902614-a3fb3927b675?auto=format&fit=crop&w=800&q=80',
      'icon': '🪵',
    },
    {
      'title': 'ডোকরা ভাস্কর্য / Dokra Metal Art',
      'titleClean': 'বিকনা ডোকরা প্রাচীন পিতল নৃত্যশিল্পী',
      'category': 'ধাতব ঢালাই ও ডোকরা',
      'image': 'https://images.unsplash.com/photo-1582560475093-ba66accbc424?auto=format&fit=crop&w=800&q=80',
      'enhanced': 'https://images.unsplash.com/photo-1534447677768-be436bb09401?auto=format&fit=crop&w=800&q=80',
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

    // Speak camera instructions
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final selectedLanguage = ref.read(selectedLanguageProvider);
      final loc = AppLoc(selectedLanguage);
      final msg = ref.read(voiceAssistantProvider.notifier).getCameraGuidance(loc);
      ref.read(voiceAssistantProvider.notifier).speak(message: msg);
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 88,
        maxWidth: 1600,
        maxHeight: 1600,
      );

      if (photo != null && mounted) {
        setState(() {
          _isFlashing = true;
        });

        final bytes = await photo.readAsBytes();
        
        await Future.delayed(const Duration(milliseconds: 140));
        if (!mounted) return;

        setState(() {
          _isFlashing = false;
        });

        final craft = _sampleCrafts[_selectedCraftIndex];
        ref.read(customImageBytesProvider.notifier).state = bytes;
        ref.read(isolatedTransparentBytesProvider.notifier).state = null;
        ref.read(selectedCraftTitleProvider.notifier).state = craft['titleClean']!;
        ref.read(selectedCraftCategoryProvider.notifier).state = craft['category']!;
        ref.read(rawImageUrlProvider.notifier).state = photo.path;
        ref.read(enhancedImageUrlProvider.notifier).state = photo.path;

        if (mounted) {
          context.push('/seller/dashboard/studio/enhance');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Camera capture error: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ক্যামেরা চালু করতে সমস্যা হয়েছে: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _useSamplePreset() {
    setState(() {
      _isFlashing = true;
    });

    Future.delayed(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      setState(() {
        _isFlashing = false;
      });

      final craft = _sampleCrafts[_selectedCraftIndex];
      ref.read(selectedCraftTitleProvider.notifier).state = craft['titleClean']!;
      ref.read(selectedCraftCategoryProvider.notifier).state = craft['category']!;
      ref.read(rawImageUrlProvider.notifier).state = craft['image']!;
      ref.read(enhancedImageUrlProvider.notifier).state = craft['enhanced']!;
      ref.read(customImageBytesProvider.notifier).state = null;
      ref.read(isolatedTransparentBytesProvider.notifier).state = null;

      if (mounted) {
        context.push('/seller/dashboard/studio/enhance');
      }
    });
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (image != null && mounted) {
        final bytes = await image.readAsBytes();
        final craft = _sampleCrafts[_selectedCraftIndex];
        ref.read(customImageBytesProvider.notifier).state = bytes;
        ref.read(isolatedTransparentBytesProvider.notifier).state = null;
        ref.read(selectedCraftTitleProvider.notifier).state = craft['titleClean']!;
        ref.read(selectedCraftCategoryProvider.notifier).state = craft['category']!;
        ref.read(rawImageUrlProvider.notifier).state = image.path;
        ref.read(enhancedImageUrlProvider.notifier).state = image.path;
        context.push('/seller/dashboard/studio/enhance');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Gallery picker error: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('গ্যালারি খুলতে সমস্যা হয়েছে: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);
    final currentCraft = _sampleCrafts[_selectedCraftIndex];
    final cameraGuidance = ref.read(voiceAssistantProvider.notifier).getCameraGuidance(loc);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Live Viewfinder Background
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

          // Camera Dark Gradient Overlays
          Positioned.fill(
            child: Container(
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

          // Viewfinder Framing Box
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
                        border: Border.all(color: saffronGold.withValues(alpha: 0.8), width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Top Controls + Voice Guidance Banner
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
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          _isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                          color: _isFlashOn ? goldenYellow : Colors.white,
                          size: 26,
                        ),
                        onPressed: () {
                          setState(() {
                            _isFlashOn = !_isFlashOn;
                          });
                        },
                      ),
                    ],
                  ),
                ),

                // Spoken Voice Assistant Banner
                VoiceAssistantCompanion(
                  customMessage: cameraGuidance,
                  autoPlay: false,
                ),

                // Craft Quick Switcher Chips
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
                            '${_sampleCrafts[index]['icon']} ${_sampleCrafts[index]['title']!.split('/')[0].trim()}',
                            style: TextStyle(
                              color: isSelected ? Colors.black : Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 11.5,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: goldenYellow,
                          backgroundColor: Colors.black.withValues(alpha: 0.5),
                          side: BorderSide(color: isSelected ? goldenYellow : Colors.white24),
                          onSelected: (_) {
                            setState(() {
                              _selectedCraftIndex = index;
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                // Demo Preset Quick Process Pill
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
                          'বা এই নমুনা ক্রাফট দিয়ে টেস্ট করুন / Test with Demo Craft',
                          style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Capture Controls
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
                    // Gallery Picker
                    InkWell(
                      onTap: _pickFromGallery,
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white38),
                        ),
                        child: const Icon(Icons.photo_library_rounded, color: Colors.white, size: 26),
                      ),
                    ),

                    // Shutter Button with Pulse
                    GestureDetector(
                      onTap: _capturePhoto,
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
                                  color: saffronGold.withValues(alpha: 0.4 + _pulseController.value * 0.4),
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
                                child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 30),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Switch Mode / Cycle craft
                    InkWell(
                      onTap: () {
                        setState(() {
                          _selectedCraftIndex = (_selectedCraftIndex + 1) % _sampleCrafts.length;
                        });
                      },
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white38),
                        ),
                        child: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white, size: 26),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Shutter Flash Effect
          if (_isFlashing)
            Positioned.fill(
              child: Container(
                color: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCorner(Alignment alignment) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          border: Border(
            top: alignment == Alignment.topLeft || alignment == Alignment.topRight
                ? const BorderSide(color: saffronGold, width: 4)
                : BorderSide.none,
            bottom: alignment == Alignment.bottomLeft || alignment == Alignment.bottomRight
                ? const BorderSide(color: saffronGold, width: 4)
                : BorderSide.none,
            left: alignment == Alignment.topLeft || alignment == Alignment.bottomLeft
                ? const BorderSide(color: saffronGold, width: 4)
                : BorderSide.none,
            right: alignment == Alignment.topRight || alignment == Alignment.bottomRight
                ? const BorderSide(color: saffronGold, width: 4)
                : BorderSide.none,
          ),
        ),
      ),
    );
  }
}
