import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/core/services/voice_assistant_service.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';
import 'package:shilpo_mitro/features/chat/providers/chat_provider.dart';

class ConversationsScreen extends ConsumerStatefulWidget {
  const ConversationsScreen({super.key});

  @override
  ConsumerState<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends ConsumerState<ConversationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all'; // 'all', 'custom', 'unread'
  String? _playingId;

  void _speakSummary(List<Conversation> conversations, String lang) {
    final voiceService = ref.read(voiceAssistantProvider.notifier);
    final count = conversations.length;

    String speech = '';
    if (lang == 'bn') {
      speech = 'আপনার বার্তা বক্সে $count জন ক্রেতার কথোপকথন রয়েছে। অনন্যা শর্মা একটি কাস্টম বালুচরি শাড়ির দাম জানতে চেয়েছেন। বিস্তারিত দেখতে যেকোনো মেসেজে চাপুন।';
    } else if (lang == 'hi') {
      speech = 'आपके इनबॉक्स में $count खरीदारों के संदेश हैं। अनन्या शर्मा ने बालूचरी साड़ी के लिए पूछताछ की है। बात करने के लिए संदेश पर टैप करें।';
    } else {
      speech = 'You have $count buyer conversations. Ananya Sharma inquired about a custom Baluchari Saree. Tap any message to open chat.';
    }

    voiceService.speak(message: speech);
  }

  void _speakSingleMessage(Conversation chat, String lang) {
    final voiceService = ref.read(voiceAssistantProvider.notifier);
    if (_playingId == chat.id) {
      voiceService.stop();
      setState(() => _playingId = null);
    } else {
      setState(() => _playingId = chat.id);
      final textToSpeak = chat.lastMessageTranslated ?? chat.lastMessage;
      voiceService.speak(message: '${chat.senderName} বলেছেন: $textToSpeak');
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);
    final allConversations = ref.watch(conversationsProvider);

    final filteredList = allConversations.where((c) {
      if (_selectedFilter == 'unread') return c.unreadCount > 0;
      if (_selectedFilter == 'custom') return c.senderRole.contains('কাস্টম') || c.senderRole.contains('Custom');
      return true;
    }).toList();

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
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/seller/dashboard');
            }
          },
        ),
        title: Text(
          loc.messagesScreenTitle,
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        actions: [
          // Voice Assistant Helper in Header
          IconButton(
            icon: const Icon(Icons.volume_up_rounded, color: Color(0xFFEA580C)),
            tooltip: loc.listenAudioBtn,
            onPressed: () => _speakSummary(allConversations, selectedLanguage),
          ),
          const SizedBox(width: 6),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: Column(
        children: [
          // 1. Spoken Translation Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: const Color(0xFFFFF7ED),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEA580C),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.g_translate_rounded, color: Colors.white, size: 14),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    loc.liveTranslationBanner,
                    style: const TextStyle(
                      color: Color(0xFF9A3412),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () => _speakSummary(allConversations, selectedLanguage),
                  child: Text(
                    '🔊 ${loc.listenAudioBtn}',
                    style: const TextStyle(
                      color: Color(0xFFEA580C),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Search & Filter Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                // Search Input Box
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      icon: const Icon(Icons.search_rounded, color: Color(0xFF94A3B8)),
                      hintText: loc.searchBuyerOrCraftHint,
                      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Quick Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip(
                        label: loc.allMessagesTab,
                        value: 'all',
                        count: allConversations.length,
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: loc.customOrdersTab,
                        value: 'custom',
                        count: 1,
                      ),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: loc.unreadTab,
                        value: 'unread',
                        count: 2,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // 3. Conversation List
          Expanded(
            child: filteredList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline_rounded, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text(
                          loc.searchNoResults,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    itemCount: filteredList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final chat = filteredList[index];
                      final isPlaying = _playingId == chat.id;

                      return InkWell(
                        // Open Chat on Tap!
                        onTap: () {
                          ref.read(voiceAssistantProvider.notifier).stop();
                          context.push('/chat/${chat.id}');
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: chat.unreadCount > 0 ? const Color(0xFFFDBA74) : const Color(0xFFE2E8F0),
                              width: chat.unreadCount > 0 ? 1.5 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Avatar with Online Status Dot
                              Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 26,
                                    backgroundColor: const Color(0xFFEFF6FF),
                                    child: const Icon(Icons.person_rounded, color: Color(0xFF2563EB), size: 28),
                                  ),
                                  if (chat.isOnline)
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        width: 13,
                                        height: 13,
                                        decoration: BoxDecoration(
                                          color: forestGreen,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: Colors.white, width: 2),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 12),

                              // Message Details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            chat.senderName,
                                            style: TextStyle(
                                              fontWeight: chat.unreadCount > 0 ? FontWeight.bold : FontWeight.w600,
                                              fontSize: 14.5,
                                              color: const Color(0xFF0F172A),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Text(
                                          chat.timestamp,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: chat.unreadCount > 0 ? const Color(0xFFEA580C) : Colors.grey.shade500,
                                            fontWeight: chat.unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),

                                    // Craft Tag & Sender Role Badge
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFF7ED),
                                            borderRadius: BorderRadius.circular(6),
                                            border: Border.all(color: const Color(0xFFFED7AA)),
                                          ),
                                          child: Text(
                                            '🏷️ ${chat.craftTag}',
                                            style: const TextStyle(
                                              color: Color(0xFFC2410C),
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),

                                    // Translated Message Preview
                                    Text(
                                      chat.lastMessageTranslated ?? chat.lastMessage,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: chat.unreadCount > 0 ? const Color(0xFF1E293B) : Colors.grey.shade600,
                                        fontWeight: chat.unreadCount > 0 ? FontWeight.w600 : FontWeight.normal,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Listen Audio Action & Unread Badge Column
                              Column(
                                children: [
                                  // 1-Tap Audio Read-Aloud Button
                                  IconButton(
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(6),
                                    style: IconButton.styleFrom(
                                      backgroundColor: isPlaying ? const Color(0xFFEA580C) : const Color(0xFFFFF7ED),
                                      side: const BorderSide(color: Color(0xFFFDBA74)),
                                    ),
                                    icon: Icon(
                                      isPlaying ? Icons.stop_rounded : Icons.volume_up_rounded,
                                      color: isPlaying ? Colors.white : const Color(0xFFEA580C),
                                      size: 18,
                                    ),
                                    tooltip: 'বার্তাটি শুনুন',
                                    onPressed: () => _speakSingleMessage(chat, selectedLanguage),
                                  ),
                                  const SizedBox(height: 6),

                                  // Unread Count Badge
                                  if (chat.unreadCount > 0)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFEA580C),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        chat.unreadCount.toString(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String value,
    required int count,
  }) {
    final isSelected = _selectedFilter == value;

    return ChoiceChip(
      label: Text('$label ($count)', style: TextStyle(fontSize: 11.5, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500)),
      selected: isSelected,
      selectedColor: const Color(0xFFEA580C),
      labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF334155)),
      backgroundColor: Colors.white,
      side: BorderSide(color: isSelected ? const Color(0xFFEA580C) : const Color(0xFFE2E8F0)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (selected) {
        if (selected) setState(() => _selectedFilter = value);
      },
    );
  }
}
