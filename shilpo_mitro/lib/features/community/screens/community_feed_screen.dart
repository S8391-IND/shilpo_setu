import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class CommunityFeedScreen extends ConsumerWidget {
  const CommunityFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          title: Text(
            loc.communityCircleTitle,
            style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 18),
          ),
          bottom: TabBar(
            indicatorColor: const Color(0xFFEA580C),
            indicatorWeight: 3,
            labelColor: const Color(0xFFEA580C),
            unselectedLabelColor: const Color(0xFF64748B),
            labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            tabs: [
              Tab(text: loc.tabFeed),
              Tab(text: loc.tabMyGroups),
              Tab(text: loc.tabMentorship),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildFeedTab(loc),
            _buildGroupsTab(loc),
            _buildMentorshipTab(loc),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {},
          backgroundColor: const Color(0xFFEA580C),
          elevation: 4,
          icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 20),
          label: Text(
            loc.createPostBtn,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildFeedTab(AppLoc loc) {
    final posts = [
      {
        'author': 'রামেশ্বরী দেবী',
        'badge': 'মাস্টার তাঁতি (শান্তিপুর)',
        'time': '২ ঘণ্টা আগে',
        'tag': '🌟 সাফল্যের গল্প',
        'tagColor': const Color(0xFFD97706),
        'tagBg': const Color(0xFFFEF3C7),
        'content': loc.isBengali
            ? 'শিল্প মিত্র এআই স্টুডিও ব্যবহার করে আজ জামদানি শাড়ির নতুন ডিজাইন তালিকাভুক্ত করলাম। ৩টি নতুন অর্ডার পেয়েছি!'
            : 'Listed new Jamdani saree design using AI Studio today. Received 3 new buyer orders!',
        'likes': 34,
        'comments': 8,
      },
      {
        'author': 'অনিল কর্মকার',
        'badge': 'টেরাকোটা শিল্পী (বাঁকুড়া)',
        'time': '৫ ঘণ্টা আগে',
        'tag': '📢 সরকারি প্রকল্প',
        'tagColor': const Color(0xFF059669),
        'tagBg': const Color(0xFFECFDF5),
        'content': loc.isBengali
            ? 'পিএম বিশ্বকর্মা যোজনার নতুন টুলকিট ভাতা ও কম সুদের ঋণের জন্য আবেদন শুরু হয়েছে। সব কারিগর ভাইয়েরা আবেদন করুন।'
            : 'PM Vishwakarma Scheme new toolkit grant and low-interest loans application is now live.',
        'likes': 56,
        'comments': 14,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final p = posts[index];
        final tagColor = p['tagColor'] as Color;
        final tagBg = p['tagBg'] as Color;

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            boxShadow: const [
              BoxShadow(
                color: Color(0x06000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFFFFF7ED),
                    child: Text(
                      (p['author'] as String).substring(0, 1),
                      style: const TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p['author'] as String,
                          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        Text(
                          p['badge'] as String,
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: tagBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      p['tag'] as String,
                      style: TextStyle(color: tagColor, fontSize: 10.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                p['content'] as String,
                style: const TextStyle(color: Color(0xFF334155), fontSize: 13.5, height: 1.45),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(Icons.favorite_border_rounded, size: 18, color: Color(0xFF64748B)),
                  const SizedBox(width: 4),
                  Text('${p['likes']}', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 18),
                  const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: Color(0xFF64748B)),
                  const SizedBox(width: 4),
                  Text('${p['comments']}', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text(
                    p['time'] as String,
                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGroupsTab(AppLoc loc) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.groups_outlined, size: 54, color: Color(0xFFCBD5E1)),
          const SizedBox(height: 12),
          Text(
            loc.o_guildsCollectives,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildMentorshipTab(AppLoc loc) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.school_outlined, size: 54, color: Color(0xFFCBD5E1)),
          const SizedBox(height: 12),
          Text(
            loc.o_directMentorship,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
