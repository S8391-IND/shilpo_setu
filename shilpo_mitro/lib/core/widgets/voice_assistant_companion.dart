import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/voice_assistant_service.dart';
import '../localization/app_localizations.dart';
import '../../features/onboarding/providers/onboarding_provider.dart';

class VoiceAssistantCompanion extends ConsumerStatefulWidget {
  final String? customMessage;
  final bool autoPlay;

  const VoiceAssistantCompanion({
    super.key,
    this.customMessage,
    this.autoPlay = false,
  });

  @override
  ConsumerState<VoiceAssistantCompanion> createState() => _VoiceAssistantCompanionState();
}

class _VoiceAssistantCompanionState extends ConsumerState<VoiceAssistantCompanion>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    if (widget.autoPlay && widget.customMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(voiceAssistantProvider.notifier).speak(message: widget.customMessage!);
      });
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);
    final voiceState = ref.watch(voiceAssistantProvider);
    final isSpeaking = voiceState.isSpeaking;
    final message = widget.customMessage ?? voiceState.currentMessage;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isSpeaking ? const Color(0xFFFFF7ED) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSpeaking ? const Color(0xFFEA580C) : const Color(0xFFE2E8F0),
          width: isSpeaking ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: isSpeaking ? const Color(0x20EA580C) : const Color(0x06000000),
            blurRadius: isSpeaking ? 12 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Animated Voice Assistant Avatar
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isSpeaking ? const Color(0xFFEA580C) : const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isSpeaking
                  ? AnimatedBuilder(
                      animation: _waveController,
                      builder: (context, child) {
                        return Icon(
                          Icons.volume_up_rounded,
                          color: Colors.white,
                          size: 20 + 3 * _waveController.value,
                        );
                      },
                    )
                  : const Icon(
                      Icons.record_voice_over_rounded,
                      color: Color(0xFF64748B),
                      size: 20,
                    ),
            ),
          ),
          const SizedBox(width: 12),

          // Voice Guidance Text / Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      loc.voiceGuideAssistantTitle,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isSpeaking ? const Color(0xFFEA580C) : const Color(0xFF64748B),
                      ),
                    ),
                    if (isSpeaking) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDC2626),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          loc.speakingIndicator,
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  message.isNotEmpty ? message : loc.tapSpeakerHint,
                  maxLines: isSpeaking ? 3 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isSpeaking ? const Color(0xFF0F172A) : const Color(0xFF475569),
                    fontWeight: isSpeaking ? FontWeight.w600 : FontWeight.normal,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Play / Pause Speech Action Button
          InkWell(
            onTap: () {
              if (isSpeaking) {
                ref.read(voiceAssistantProvider.notifier).stop();
              } else if (message.isNotEmpty) {
                ref.read(voiceAssistantProvider.notifier).speak(message: message);
              }
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isSpeaking ? const Color(0xFFFEF2F2) : const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSpeaking ? const Color(0xFFFCA5A5) : const Color(0xFFFDBA74),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSpeaking ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
                    color: isSpeaking ? const Color(0xFFDC2626) : const Color(0xFFEA580C),
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isSpeaking ? loc.stopAudioBtn : loc.listenAudioBtn,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: isSpeaking ? const Color(0xFFDC2626) : const Color(0xFFEA580C),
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
