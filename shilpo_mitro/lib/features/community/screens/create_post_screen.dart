import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';
import '../providers/community_provider.dart';

class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _contentController = TextEditingController();
  String _postType = 'bulk_order';
  bool _isVoiceRecording = false;

  final Map<String, String> _typeTags = {
    'bulk_order': '🏭 বৃহৎ অর্ডার সহযোগী প্রয়োজন',
    'raw_materials': '📦 কাঁচামাল যৌথ ক্রয়',
    'success': '🌟 দলগত উৎপাদনের সাফল্য',
    'scheme': '📢 সরকারি প্রকল্প ও ঋণ',
    'tips': '💡 হস্তশিল্প কৌশল ও পরামর্শ',
  };

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          loc.isBengali ? 'নতুন কমিউনিটি পোস্ট' : 'Create Community Post',
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w700,
            fontSize: 16.5,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEA580C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onPressed: () {
                final content = _contentController.text.trim();
                if (content.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(loc.isBengali ? 'পোস্টের বিবরণ লিখুন' : 'Please enter post content'),
                    ),
                  );
                  return;
                }

                ref.read(communityPostsProvider.notifier).addPost(
                      authorName: 'রামেশ্বরী দেবী',
                      authorBadge: 'মাস্টার কারিগর (শান্তিপুর)',
                      tag: _typeTags[_postType] ?? '💡 পরামর্শ',
                      tagType: _postType,
                      content: content,
                    );

                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(loc.isBengali ? '🎉 পোস্ট প্রকাশিত হয়েছে!' : 'Post published!'),
                    backgroundColor: const Color(0xFF059669),
                  ),
                );
              },
              child: Text(
                loc.isBengali ? 'পোস্ট করুন' : 'Post',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Header
            Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: Color(0xFFFFF7ED),
                  child: Text(
                    'রা',
                    style: TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'রামেশ্বরী দেবী',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'মাস্টার তাঁতি 🏅 (শান্তিপুর)',
                        style: TextStyle(color: Color(0xFFD97706), fontSize: 10.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Tag Selector
            Text(
              loc.isBengali ? 'পোস্টের ধরন / উদ্দেশ্য নির্বাচন করুন' : 'Post Category',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _typeTags.entries.map((e) {
                final isSelected = _postType == e.key;
                return ChoiceChip(
                  label: Text(
                    e.value,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                      color: isSelected ? const Color(0xFFEA580C) : const Color(0xFF475569),
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: const Color(0xFFFFF7ED),
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: isSelected ? const Color(0xFFEA580C) : const Color(0xFFE2E8F0),
                  ),
                  onSelected: (val) {
                    if (val) setState(() => _postType = e.key);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Content Input
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _contentController,
                    maxLines: 8,
                    decoration: InputDecoration(
                      hintText: loc.isBengali
                          ? 'আপনার ভাবনা, বড় অর্ডারের কারিগর প্রয়োজন, কাঁচামালের সাশ্রয় বা কোনো প্রশ্ন লিখুন...'
                          : 'Share your thoughts, call for collaborators, or ask the artisan community...',
                      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.add_photo_alternate_rounded, color: Color(0xFF2563EB), size: 22),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(loc.isBengali ? 'ছবি যুক্ত হয়েছে' : 'Image attached'),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: Icon(
                            _isVoiceRecording ? Icons.stop_circle_rounded : Icons.mic_rounded,
                            color: _isVoiceRecording ? const Color(0xFFDC2626) : const Color(0xFFEA580C),
                            size: 22,
                          ),
                          onPressed: () {
                            setState(() => _isVoiceRecording = !_isVoiceRecording);
                            if (_isVoiceRecording) {
                              _contentController.text = loc.isBengali
                                  ? 'আসন্ন উৎসবের জন্য ৫০০টি তাঁতের শাড়ির অর্ডারে ২ জন দক্ষ কারিগর দরকার।'
                                  : 'Need 2 master weavers for 500 handloom sarees festival order.';
                            }
                          },
                        ),
                        if (_isVoiceRecording)
                          Text(
                            loc.isBengali ? '🎙️ ভয়েস রেকর্ড হচ্ছে...' : '🎙️ Recording voice...',
                            style: const TextStyle(
                              color: Color(0xFFDC2626),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${_contentController.text.length} / 500',
                            style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
