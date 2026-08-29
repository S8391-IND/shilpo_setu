import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/services/voice_assistant_service.dart';
import 'package:shilpo_mitro/models/chat_message_model.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';
import '../widgets/chat_bubble.dart';

const Color _forestGreen = Color(0xFF2E7D32);

class ChatScreen extends ConsumerStatefulWidget {
  final String conversationId;
  const ChatScreen({super.key, required this.conversationId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isRecording = false;

  late String _recipientName;
  late String _recipientStatus;
  late List<ChatMessageModel> _messages;

  @override
  void initState() {
    super.initState();
    _loadConversationData();
  }

  void _loadConversationData() {
    final convId = widget.conversationId;

    if (convId.contains('terracotta')) {
      _recipientName = 'রাজেশ মেহতা (Rajesh Mehta - Mumbai)';
      _recipientStatus = 'হস্তশিল্প সংগ্রাহক · বাঁকুড়া পোড়ামাটির ঘোড়া';
      _messages = [
        ChatMessageModel(
          id: 'msg_t1',
          senderId: 'buyer_102',
          receiverId: 'artisan_1',
          conversationId: convId,
          messageType: 'text',
          content: 'Hello! Can you pack the Bankura Terracotta Horse securely in double bubble wrap for Mumbai transit?',
          translatedContent: 'নমস্কার! মুম্বাই পাঠানোর জন্য বাঁকুড়া পোড়ামাটির ঘোড়াটি কি ডাবল বাবল র‍্যাপে নিরাপদ প্যাকিং করতে পারবেন?',
          originalLanguage: 'en',
          targetLanguage: 'bn',
          timestamp: 'গতকাল ৪:১৫ PM',
          isRead: true,
        ),
        ChatMessageModel(
          id: 'msg_t2',
          senderId: 'artisan_1',
          receiverId: 'buyer_102',
          conversationId: convId,
          messageType: 'text',
          content: 'হ্যাঁ নিশ্চয়ই! ৩ স্তর বাবল র‍্যাপ ও কাঠের ফ্রেমে সুরক্ষিত করে পাঠাব, যাতে কোনো ক্ষতি না হয়।',
          translatedContent: 'Yes absolutely! I will pack it with 3 layers of bubble wrap in a wooden frame so that it remains 100% safe.',
          originalLanguage: 'bn',
          targetLanguage: 'en',
          timestamp: 'গতকাল ৪:২০ PM',
          isRead: true,
        ),
        ChatMessageModel(
          id: 'msg_t3',
          senderId: 'buyer_102',
          receiverId: 'artisan_1',
          conversationId: convId,
          messageType: 'priceOffer',
          content: 'পোড়ামাটির ঘোড়া ও কাঠের ট্রানজিট বক্সের প্যাকেজ মূল্য: ₹১,৮৫০',
          translatedContent: 'Terracotta Horse + Wooden Transit Box Package Price: ₹1,850',
          originalLanguage: 'bn',
          targetLanguage: 'en',
          timestamp: 'গতকাল ৪:২৫ PM',
          isRead: true,
        ),
      ];
    } else if (convId.contains('dokra')) {
      _recipientName = 'প্রিয়া গুপ্তা (Priya Gupta - Delhi)';
      _recipientStatus = 'ডিজাইনার · ডোকরা পেঁচা ও অলংকার';
      _messages = [
        ChatMessageModel(
          id: 'msg_d1',
          senderId: 'buyer_103',
          receiverId: 'artisan_1',
          conversationId: convId,
          messageType: 'text',
          content: 'I love the traditional lost-wax Dokra Owl craft. Price offer of ₹3,200 is confirmed.',
          translatedContent: 'ঐতিহ্যবাহী মোম-ঢালাই ডোকরা পেঁচার কাজটি দারুণ। ৩,২০০ টাকার অফার নিশ্চিত করা হয়েছে।',
          originalLanguage: 'en',
          targetLanguage: 'bn',
          timestamp: '২৮ আগস্ট',
          isRead: true,
        ),
      ];
    } else {
      // Default Baluchari Silk Saree conversation
      _recipientName = 'অনন্যা শর্মা (Ananya Sharma - Kolkata)';
      _recipientStatus = 'ভেরিফায়েড ক্রেতা · বালুচরি সিল্ক শাড়ি';
      _messages = [
        ChatMessageModel(
          id: 'msg_1',
          senderId: 'buyer_101',
          receiverId: 'artisan_1',
          conversationId: convId,
          messageType: 'text',
          content: 'Namaste! Can you make this Baluchari Silk Saree in deep royal blue with gold peacock motifs?',
          translatedContent: 'নমস্কার! আপনি কি এই বালুচরি সিল্কের শাড়িটি গাঢ় রাজকীয় নীল রঙের এবং সোনালী ময়ূর নকশা দিয়ে তৈরি করতে পারবেন?',
          originalLanguage: 'en',
          targetLanguage: 'bn',
          timestamp: '১০:১৫ AM',
          isRead: true,
        ),
        ChatMessageModel(
          id: 'msg_2',
          senderId: 'artisan_1',
          receiverId: 'buyer_101',
          conversationId: convId,
          messageType: 'text',
          content: 'হ্যাঁ নিশ্চয়ই! খাঁটি মালবেরি রেশম দিয়ে ৭ দিনের মধ্যে বুনে দিতে পারব।',
          translatedContent: 'Yes absolutely! I can hand-weave it using pure Mulberry silk within 7 days.',
          originalLanguage: 'bn',
          targetLanguage: 'en',
          timestamp: '১০:১৮ AM',
          isRead: true,
        ),
        ChatMessageModel(
          id: 'msg_3',
          senderId: 'buyer_101',
          receiverId: 'artisan_1',
          conversationId: convId,
          messageType: 'customOrder',
          content: 'I want 1 customized piece with blouse piece included. What is your best price quote?',
          translatedContent: 'আমার ব্লাউজ পিস সহ ১টি কাস্টম শাড়ি লাগবে। আপনার সর্বনিম্ন মূল্য কত হবে?',
          originalLanguage: 'en',
          targetLanguage: 'bn',
          timestamp: '১০:২০ AM',
          isRead: true,
        ),
        ChatMessageModel(
          id: 'msg_4',
          senderId: 'artisan_1',
          receiverId: 'buyer_101',
          conversationId: convId,
          messageType: 'priceOffer',
          content: 'কাস্টম বালুচরি শাড়ি ও ব্লাউজের মূল্য: ₹৪,৫০০ (ডেলিভারি চার্জ ফ্রি)',
          translatedContent: 'Custom Baluchari Saree with Blouse Piece Price: ₹4,500 (Free Delivery)',
          originalLanguage: 'bn',
          targetLanguage: 'en',
          timestamp: '১০:২২ AM',
          isRead: true,
        ),
      ];
    }
  }

  void _speakChatOverview(String lang) {
    final voiceService = ref.read(voiceAssistantProvider.notifier);
    String speech = '';

    if (lang == 'bn') {
      speech = '$_recipientName এর সাথে চ্যাটে আপনাকে স্বাগতম। ক্রেতা পণ্যের অর্ডার ও দরদাম জানতে চেয়েছেন। আপনি নিচে মাইক বাটনে চেপে সরাসরি মুখে কথা বলে উত্তর দিতে পারেন।';
    } else if (lang == 'hi') {
      speech = '$_recipientName के साथ चैट में आपका स्वागत है। आप नीचे माइक दबाकर अपनी भाषा में बात कर सकते हैं।';
    } else {
      speech = 'Chatting with $_recipientName. Tap the mic below to speak in your language with auto-translation.';
    }

    voiceService.speak(message: speech);
  }

  void _sendMessage({String? textOverride, String type = 'text'}) {
    final text = textOverride ?? _textController.text.trim();
    if (text.isEmpty) return;

    final userRole = ref.read(selectedRoleProvider);
    final isSeller = userRole == 'seller';
    final userLanguage = ref.read(selectedLanguageProvider);

    // Multilingual Translation Simulation
    String translated = text;
    String targetLang = 'en';

    if (isSeller) {
      if (text.contains('হ্যাঁ') || text.contains('হবে') || text.contains('তৈরি')) {
        translated = 'Yes, I will prepare this authentic handcrafted piece for you with great care.';
      } else if (text.contains('দাম') || text.contains('টাকা')) {
        translated = 'The final discounted price for this craft is confirmed.';
      } else {
        translated = 'Artisan: $text (translated to English)';
      }
      targetLang = 'en';
    } else {
      if (text.contains('price') || text.contains('cost') || text.contains('discount')) {
        translated = 'ক্রেতা জানতে চেয়েছেন: এর চেয়ে কি কিছুটা কমে রাখা সম্ভব?';
      } else {
        translated = 'ক্রেতার বার্তা: $text (বাংলায় অনূদিত)';
      }
      targetLang = 'bn';
    }

    final newMessage = ChatMessageModel(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderId: isSeller ? 'artisan_1' : 'buyer_101',
      receiverId: isSeller ? 'buyer_101' : 'artisan_1',
      conversationId: widget.conversationId,
      messageType: type,
      content: text,
      translatedContent: translated,
      originalLanguage: isSeller ? userLanguage : 'en',
      targetLanguage: targetLang,
      timestamp: 'এখনই',
      isRead: false,
    );

    setState(() {
      _messages.add(newMessage);
      _textController.clear();
    });

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showPriceOfferDialog() {
    final priceController = TextEditingController(text: '3500');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.sell_rounded, color: Color(0xFFEA580C)),
            SizedBox(width: 8),
            Text('মূল্য প্রস্তাব পাঠান (Send Offer)', style: TextStyle(fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ক্রেতার কাছে আপনার সরাসরি অফার পাঠান:',
              style: TextStyle(fontSize: 13, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                prefixText: '₹ ',
                labelText: 'প্রস্তাবিত মূল্য (Offered Price)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বাতিল'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEA580C),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _sendMessage(
                textOverride: 'বিশেষ মূল্য অফার: ₹${priceController.text}',
                type: 'priceOffer',
              );
            },
            child: const Text('অফার পাঠান'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userRole = ref.watch(selectedRoleProvider);
    final isSeller = userRole == 'seller';
    final userLanguage = ref.watch(selectedLanguageProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () {
            ref.read(voiceAssistantProvider.notifier).stop();
            context.pop();
          },
        ),
        title: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  backgroundColor: isSeller ? const Color(0xFFFFF7ED) : const Color(0xFFEFF6FF),
                  child: Icon(
                    isSeller ? Icons.person_rounded : Icons.handyman_rounded,
                    color: isSeller ? const Color(0xFFEA580C) : const Color(0xFF2563EB),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _forestGreen,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _recipientName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    _recipientStatus,
                    style: const TextStyle(fontSize: 10.5, color: Color(0xFF10B981), fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Voice Assistant Helper
          IconButton(
            icon: const Icon(Icons.volume_up_rounded, color: Color(0xFFEA580C)),
            tooltip: 'চ্যাটের বিবরণ শুনুন',
            onPressed: () => _speakChatOverview(userLanguage),
          ),
          IconButton(
            icon: const Icon(Icons.sell_rounded, color: Color(0xFFEA580C)),
            tooltip: 'মূল্য অফার পাঠান',
            onPressed: _showPriceOfferDialog,
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(32),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            color: const Color(0xFFFEF3C7),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.translate_rounded, color: Color(0xFFB45309), size: 14),
                const SizedBox(width: 6),
                Text(
                  '⚡ রিয়েল-টাইম বহুভাষী অনুবাদ সক্রিয় (Auto-Translating to ${userLanguage.toUpperCase()})',
                  style: const TextStyle(
                    color: Color(0xFF92400E),
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Message List
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isCurrentSender = isSeller ? (msg.senderId == 'artisan_1') : (msg.senderId.contains('buyer'));

                return ChatBubble(
                  message: msg,
                  isSender: isCurrentSender,
                  onAcceptOffer: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('🎉 অফার গ্রহণ করা হয়েছে! অর্ডার কনফার্মেশন পাঠানো হয়েছে।'),
                        backgroundColor: _forestGreen,
                      ),
                    );
                  },
                  onCounterOffer: _showPriceOfferDialog,
                );
              },
            ),
          ),

          // Bottom Multilingual Input Bar with Voice & Quick Custom Order
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Custom Order Attachment
            IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFFEA580C), size: 24),
              tooltip: 'কাস্টম অর্ডার বা অফার',
              onPressed: _showPriceOfferDialog,
            ),

            // Text Input Box
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: TextField(
                  controller: _textController,
                  decoration: const InputDecoration(
                    hintText: 'নিজের ভাষায় লিখুন বা মুখে বলুন...',
                    hintStyle: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 6),

            // Spoken Voice Input Button (Hold/Tap to Speak)
            GestureDetector(
              onTap: () {
                setState(() => _isRecording = !_isRecording);
                if (_isRecording) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('🎙️ ভয়েস শুনছি... আপনার ভাষায় বলুন'),
                      duration: Duration(seconds: 2),
                      backgroundColor: Color(0xFFEA580C),
                    ),
                  );
                  Future.delayed(const Duration(seconds: 3), () {
                    if (mounted && _isRecording) {
                      setState(() => _isRecording = false);
                      _sendMessage(
                        textOverride: 'হ্যাঁ, আমি সোনালী জরির কাজ দিয়ে সুন্দরভাবে বানিয়ে দেব।',
                      );
                    }
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _isRecording ? const Color(0xFFDC2626) : const Color(0xFFFFF7ED),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _isRecording ? Colors.red : const Color(0xFFFDBA74),
                  ),
                ),
                child: Icon(
                  _isRecording ? Icons.mic_rounded : Icons.mic_none_rounded,
                  color: _isRecording ? Colors.white : const Color(0xFFEA580C),
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 6),

            // Send Button
            IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFEA580C),
                padding: const EdgeInsets.all(10),
              ),
              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              onPressed: () => _sendMessage(),
            ),
          ],
        ),
      ),
    );
  }
}
