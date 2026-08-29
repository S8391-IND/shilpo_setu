import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/services/voice_assistant_service.dart';
import 'package:shilpo_mitro/models/chat_message_model.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class ChatBubble extends ConsumerStatefulWidget {
  final ChatMessageModel message;
  final bool isSender;
  final VoidCallback? onAcceptOffer;
  final VoidCallback? onCounterOffer;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isSender,
    this.onAcceptOffer,
    this.onCounterOffer,
  });

  @override
  ConsumerState<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends ConsumerState<ChatBubble> {
  bool _showOriginal = false;
  bool _isPlayingVoice = false;

  void _speakMessage(String text) {
    final voiceService = ref.read(voiceAssistantProvider.notifier);
    if (_isPlayingVoice) {
      voiceService.stop();
      setState(() => _isPlayingVoice = false);
    } else {
      setState(() => _isPlayingVoice = true);
      voiceService.speak(message: text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSender = widget.isSender;
    final msg = widget.message;
    final userLanguage = ref.watch(selectedLanguageProvider);

    // If there is a translated version available for receiver, prioritize it
    final displayText = (!isSender && msg.translatedContent != null && !_showOriginal)
        ? msg.translatedContent!
        : msg.content;

    return Align(
      alignment: isSender ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          color: isSender ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isSender ? 18 : 4),
            bottomRight: Radius.circular(isSender ? 4 : 18),
          ),
          border: Border.all(
            color: isSender ? Colors.transparent : const Color(0xFFE2E8F0),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Custom Order & Price Offer Special Card Header
            if (msg.messageType == 'customOrder') ...[
              _buildCustomOrderHeader(),
            ] else if (msg.messageType == 'priceOffer') ...[
              _buildPriceOfferHeader(),
            ],

            // 2. Main Message Body
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Translation Source Badge (when auto-translated)
                  if (!isSender && msg.translatedContent != null) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: saffronGold.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: saffronGold.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.g_translate_rounded, color: Color(0xFFC2410C), size: 12),
                              const SizedBox(width: 4),
                              Text(
                                '${msg.originalLanguage.toUpperCase()} ➔ ${userLanguage.toUpperCase()} (অনূদিত)',
                                style: const TextStyle(
                                  color: Color(0xFFC2410C),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],

                  // Message Text
                  Text(
                    displayText,
                    style: TextStyle(
                      color: isSender ? Colors.white : const Color(0xFF1E293B),
                      fontSize: 14.5,
                      height: 1.35,
                    ),
                  ),

                  // Listen in Mother Tongue Audio Button & Original Toggle
                  if (!isSender) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Voice Read-Out Button
                        InkWell(
                          onTap: () => _speakMessage(displayText),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFFDBA74)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _isPlayingVoice ? Icons.stop_rounded : Icons.volume_up_rounded,
                                  color: const Color(0xFFEA580C),
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _isPlayingVoice ? 'থামান' : '🔊 বাংলায় শুনুন',
                                  style: const TextStyle(
                                    color: Color(0xFFEA580C),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Toggle Original Language Text
                        if (msg.translatedContent != null)
                          InkWell(
                            onTap: () => setState(() => _showOriginal = !_showOriginal),
                            child: Text(
                              _showOriginal ? 'বাংলা অনুবাদ দেখুন' : 'মূল ভাষা দেখুন',
                              style: const TextStyle(
                                color: Color(0xFF2563EB),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],

                  // 3. Price Negotiation Action Buttons
                  if (msg.messageType == 'priceOffer' && !isSender) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: forestGreen,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.check_rounded, size: 16),
                            label: const Text('গ্রহণ করুন', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            onPressed: widget.onAcceptOffer,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: indigoDeep,
                              side: const BorderSide(color: indigoDeep),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.edit_note_rounded, size: 16),
                            label: const Text('পাল্টা দর', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            onPressed: widget.onCounterOffer,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Timestamp & Read Receipt
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    msg.timestamp,
                    style: TextStyle(
                      color: isSender ? Colors.white60 : Colors.grey.shade500,
                      fontSize: 10,
                    ),
                  ),
                  if (isSender) ...[
                    const SizedBox(width: 4),
                    Icon(
                      msg.isRead ? Icons.done_all_rounded : Icons.done_rounded,
                      color: msg.isRead ? const Color(0xFF38BDF8) : Colors.white60,
                      size: 13,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomOrderHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFFEFF6FF),
        borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
      ),
      child: const Row(
        children: [
          Icon(Icons.design_services_rounded, color: Color(0xFF2563EB), size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              '🎨 কাস্টম অর্ডার অনুরোধ (Custom Order)',
              style: TextStyle(
                color: Color(0xFF1E3A8A),
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceOfferHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFFECFDF5),
        borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
      ),
      child: const Row(
        children: [
          Icon(Icons.sell_rounded, color: Color(0xFF047857), size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              '💰 নতুন মূল্য প্রস্তাব (Price Offer)',
              style: TextStyle(
                color: Color(0xFF065F46),
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
