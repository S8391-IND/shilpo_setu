import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/services/voice_assistant_service.dart';
import 'package:shilpo_mitro/core/widgets/voice_assistant_companion.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';
import '../providers/image_processing_provider.dart';
import '../services/ai_background_remover_service.dart';
import '../widgets/processing_animation.dart';
import '../widgets/before_after_slider.dart';
import '../widgets/background_picker.dart';

class ImageEnhanceScreen extends ConsumerStatefulWidget {
  const ImageEnhanceScreen({super.key});

  @override
  ConsumerState<ImageEnhanceScreen> createState() => _ImageEnhanceScreenState();
}

class _ImageEnhanceScreenState extends ConsumerState<ImageEnhanceScreen> {
  bool isProcessing = true;
  String _selectedBackdrop = 'white';

  @override
  void initState() {
    super.initState();
    _startEnhancePipeline();
  }

  Future<void> _startEnhancePipeline() async {
    final customBytes = ref.read(customImageBytesProvider);

    if (customBytes != null) {
      // Run on-device salient background removal and alpha masking
      final isolatedBytes = await AiBackgroundRemoverService.isolateSubject(customBytes);
      if (mounted) {
        ref.read(isolatedTransparentBytesProvider.notifier).state = isolatedBytes;
      }
    } else {
      ref.read(isolatedTransparentBytesProvider.notifier).state = null;
    }

    // Minimum delay for high-tech processing animation UX
    await Future.delayed(const Duration(milliseconds: 1600));

    if (mounted) {
      setState(() {
        isProcessing = false;
      });

      // Speak guidance when enhancement is ready
      final selectedLanguage = ref.read(selectedLanguageProvider);
      final loc = AppLoc(selectedLanguage);
      final msg = ref.read(voiceAssistantProvider.notifier).getImageEnhanceGuidance(loc);
      ref.read(voiceAssistantProvider.notifier).speak(message: msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);
    final enhanceGuidance = ref.read(voiceAssistantProvider.notifier).getImageEnhanceGuidance(loc);
    final rawUrl = ref.watch(rawImageUrlProvider);
    final enhancedUrl = ref.watch(enhancedImageUrlProvider);
    final customBytes = ref.watch(customImageBytesProvider);
    final isolatedBytes = ref.watch(isolatedTransparentBytesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          loc.studioStep1,
          style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0F172A), fontSize: 17),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 20),
          onPressed: () => context.pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: isProcessing
          ? const ProcessingAnimation()
          : Column(
              children: [
                // Spoken Voice Assistant Companion
                VoiceAssistantCompanion(
                  customMessage: enhanceGuidance,
                  autoPlay: false,
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x08000000),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          )
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: BeforeAfterSlider(
                          rawImageUrl: rawUrl,
                          enhancedImageUrl: enhancedUrl,
                          customBytes: customBytes,
                          isolatedTransparentBytes: isolatedBytes,
                          backdropType: _selectedBackdrop,
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x0A000000),
                        blurRadius: 10,
                        offset: Offset(0, -3),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.s_selectStudioBg,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 12),
                      BackgroundPicker(
                        selectedType: _selectedBackdrop,
                        onSelected: (type) {
                          setState(() {
                            _selectedBackdrop = type;
                          });
                          ref.read(selectedBackgroundProvider.notifier).state = type;
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => context.pop(),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                side: const BorderSide(color: Color(0xFFCBD5E1)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                loc.s_retakeBtn,
                                style: const TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: () {
                                context.push('/seller/dashboard/studio/voice');
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                backgroundColor: const Color(0xFFEA580C),
                                elevation: 3,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    loc.s_nextVoiceDetailsBtn,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
