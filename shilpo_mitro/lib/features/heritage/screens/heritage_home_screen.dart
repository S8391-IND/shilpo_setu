import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/widgets/voice_assistant_companion.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class HeritageHomeScreen extends ConsumerStatefulWidget {
  const HeritageHomeScreen({super.key});

  @override
  ConsumerState<HeritageHomeScreen> createState() => _HeritageHomeScreenState();
}

class _HeritageHomeScreenState extends ConsumerState<HeritageHomeScreen> {
  String _selectedCategory = 'All';

  final List<Map<String, dynamic>> _heritageStories = [
    {
      'id': 'baluchari',
      'title': 'বালুচরী সিল্ক ও কাঁথানক্সা',
      'titleEn': 'Baluchari Silk & Kantha Heritage',
      'state': 'West Bengal',
      'stateBn': 'পশ্চিমবঙ্গ',
      'origin': 'Bishnupur, Bankura',
      'era': '৩০০ বছরের ঐতিহ্য',
      'eraEn': '300+ Years Tradition',
      'image': 'https://images.unsplash.com/photo-1617627143750-d86bc21e42bb?auto=format&fit=crop&w=800&q=80',
      'category': 'Textiles',
      'giTag': true,
      'summary': 'মহাভারত ও রামায়ণের পৌরাণিক কাহিনী ফুটে ওঠে খাঁটি রেশম সুতোয় বোনা বালুচরীর আঁচলে।',
      'summaryEn': 'Mythological scenes from the Ramayana & Mahabharata woven into pure mulberry silk.',
    },
    {
      'id': 'dokra',
      'title': 'ঢোকরা প্রাচীন ধাতব ভাস্কর্য',
      'titleEn': 'Dokra Lost-Wax Metalcraft',
      'state': 'West Bengal & Odisha',
      'stateBn': 'পশ্চিমবঙ্গ ও ওড়িশা',
      'origin': 'Bikna, Bankura',
      'era': '৪,০০০ বছরের হরপ্পা সভ্যতার শিল্প',
      'eraEn': '4,000+ Years Harappan Legacy',
      'image': 'https://images.unsplash.com/photo-1582560475093-ba66accbc424?auto=format&fit=crop&w=800&q=80',
      'category': 'Metalwork',
      'giTag': true,
      'summary': 'মোম ঢালাই পদ্ধতিতে পিতল ও ব্রোঞ্জ দিয়ে নির্মিত এক অনন্য প্রাচীন আদিবাসী শিল্প।',
      'summaryEn': 'Non-ferrous metal casting using the ancient lost-wax technique dating back to Mohenjo-Daro.',
    },
    {
      'id': 'terracotta',
      'title': 'বিষ্ণুপুরের পোড়ামাটির টেরাকোটা',
      'titleEn': 'Bishnupur Terracotta Art',
      'state': 'West Bengal',
      'stateBn': 'পশ্চিমবঙ্গ',
      'origin': 'Bishnupur',
      'era': 'মল্ল রাজাদের আমল (১৬শ শতক)',
      'eraEn': 'Malla Kingdom (16th Century)',
      'image': 'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80',
      'category': 'Pottery',
      'giTag': true,
      'summary': 'লাল মাটির তৈরি মন্দির গাত্রের টেরাকোটা ফলক ও বিখ্যাত পোড়ামাটির ঘোড়া।',
      'summaryEn': 'Famous red clay temple plaques and Bankura terracotta horses recognized worldwide.',
    },
    {
      'id': 'madhubani',
      'title': 'মধুবনী মিথিলা চিত্রকলা',
      'titleEn': 'Madhubani Mithila Painting',
      'state': 'Bihar',
      'stateBn': 'বিহার',
      'origin': 'Mithila Region',
      'era': '২৫০০ বছরের প্রাচীন শিল্প',
      'eraEn': '2,500+ Years Ancient Art',
      'image': 'https://images.unsplash.com/photo-1579783902614-a3fb3927b675?auto=format&fit=crop&w=800&q=80',
      'category': 'Painting',
      'giTag': true,
      'summary': 'প্রাকৃতিক ভেষজ রং ও কঞ্চির তুলি দিয়ে আঁকা রাম-সীতার বিবাহের পৌরাণিক দেওয়াল চিত্র।',
      'summaryEn': 'Traditional folk painting done with fingers, twigs, and natural mineral dyes.',
    },
    {
      'id': 'jamdani',
      'title': 'শান্তিপুরী ও ফুলিয়া ঢাকাই জামদানি',
      'titleEn': 'Shantipur & Jamdani Handloom',
      'state': 'West Bengal',
      'stateBn': 'পশ্চিমবঙ্গ',
      'origin': 'Shantipur, Nadia',
      'era': 'মুঘল আমলের সূক্ষ্ম বয়নকলা',
      'eraEn': 'Mughal Era Weaving Heritage',
      'image': 'https://images.unsplash.com/photo-1606744837616-56c9a5c6a6eb?auto=format&fit=crop&w=800&q=80',
      'category': 'Textiles',
      'giTag': true,
      'summary': 'হাতে চালিত তাঁতে সূক্ষ্ম সুতো দিয়ে বোনা অপূর্ব জামদানি নকশা যা বাংলার গর্ব।',
      'summaryEn': 'Exquisite geometric and floral handloom motifs woven directly on wooden pit looms.',
    },
    {
      'id': 'woodcraft',
      'title': 'নটরাজ ও কাষ্ঠখোদাই শিল্প',
      'titleEn': 'Sacred Woodcraft Carving',
      'state': 'Karnataka & Bengal',
      'stateBn': 'কর্ণাটক ও বাংলা',
      'origin': 'Nadia & Mysuru',
      'era': 'শতবর্ষের দারুশিল্প',
      'eraEn': 'Century Old Woodcraft',
      'image': 'https://images.unsplash.com/photo-1544816155-12df9643f363?auto=format&fit=crop&w=800&q=80',
      'category': 'Woodwork',
      'giTag': false,
      'summary': 'খাঁটি চন্দন ও সেগুন কাঠের ওপর হাতুড়ি-বাটালি দিয়ে নিখুঁত দেবদেবীর প্রতিমা ও ভাস্কর্য।',
      'summaryEn': 'Hand-carved solid teak and sandalwood deities crafted by master hereditary sculptors.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    final filteredStories = _selectedCategory == 'All'
        ? _heritageStories
        : _heritageStories.where((s) => s['category'] == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          loc.o_indiaCraftHeritageTitle,
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 20),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Voice Assistant Guidance
            VoiceAssistantCompanion(
              customMessage: loc.o_indiaCraftHeritageTitle,
              autoPlay: false,
            ),

            // Hero Heritage Card
            Container(
              width: double.infinity,
              height: 190,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: const DecorationImage(
                  image: NetworkImage('https://images.unsplash.com/photo-1617627143750-d86bc21e42bb?auto=format&fit=crop&w=1000&q=80'),
                  fit: BoxFit.cover,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.85),
                    ],
                  ),
                ),
                padding: const EdgeInsets.all(18),
                alignment: Alignment.bottomLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEA580C),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        loc.o_featuredHeritageTitle,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      loc.o_baluchariJamdaniHeroTitle,
                      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      loc.o_baluchariJamdaniHeroSub,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Category Filter Pills
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: ['All', 'Textiles', 'Pottery', 'Metalwork', 'Painting', 'Woodwork'].map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        cat == 'All'
                            ? (loc.o_allCraftsCategory)
                            : (cat == 'Textiles'
                                ? (loc.o_textilesCategory)
                                : (cat == 'Pottery'
                                    ? (loc.o_potteryCategory)
                                    : (cat == 'Metalwork'
                                        ? (loc.o_metalworkCategory)
                                        : (cat == 'Painting'
                                            ? (loc.o_paintingCategory)
                                            : (loc.o_woodworkCategory))))),
                        style: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF334155),
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: const Color(0xFFEA580C),
                      backgroundColor: Colors.white,
                      side: BorderSide(color: isSelected ? const Color(0xFFEA580C) : const Color(0xFFE2E8F0)),
                      onSelected: (_) => setState(() => _selectedCategory = cat),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),

            // Heritage Cards Grid
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredStories.length,
              itemBuilder: (context, index) {
                final story = filteredStories[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x06000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      )
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Card Image with GI Tag
                      Stack(
                        children: [
                          Container(
                            height: 150,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: NetworkImage(story['image']),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          if (story['giTag'] == true)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF059669),
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.verified, color: Colors.white, size: 13),
                                    SizedBox(width: 4),
                                    Text(
                                      'GI TAG CERTIFIED',
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 10),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          Positioned(
                            bottom: 10,
                            left: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                loc.isEnglish ? (story['eraEn'] ?? story['era']) : story['era'],
                                style: const TextStyle(color: Color(0xFFFFD54F), fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Details
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    loc.isEnglish ? (story['titleEn'] ?? story['title']) : story['title'],
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.location_on_rounded, color: Color(0xFF2563EB), size: 12),
                                      const SizedBox(width: 3),
                                      Text(
                                        loc.isBengali ? (story['stateBn'] ?? story['state']) : story['state'],
                                        style: const TextStyle(color: Color(0xFF2563EB), fontSize: 11, fontWeight: FontWeight.w700),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              loc.isEnglish ? (story['summaryEn'] ?? story['summary']) : story['summary'],
                              style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.4),
                            ),
                            const SizedBox(height: 12),
                            const Divider(color: Color(0xFFF1F5F9), height: 1),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'উৎস: ${story['origin']}',
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                                ),
                                InkWell(
                                  onTap: () {
                                    context.push('/heritage/craft/${story['id']}');
                                  },
                                  child: Row(
                                    children: [
                                      Text(
                                        loc.o_readHistoryBtn,
                                        style: const TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.w700, fontSize: 13),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.arrow_forward_rounded, color: Color(0xFFEA580C), size: 14),
                                    ],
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
              },
            ),
          ],
        ),
      ),
    );
  }
}
