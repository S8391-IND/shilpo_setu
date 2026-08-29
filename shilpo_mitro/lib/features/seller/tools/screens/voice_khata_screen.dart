import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/core/widgets/voice_assistant_companion.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class VoiceKhataScreen extends ConsumerStatefulWidget {
  const VoiceKhataScreen({super.key});

  @override
  ConsumerState<VoiceKhataScreen> createState() => _VoiceKhataScreenState();
}

class _VoiceKhataScreenState extends ConsumerState<VoiceKhataScreen> {
  bool _isListening = false;
  String _lastRecordedText = '';

  final List<Map<String, dynamic>> _entries = [
    {
      'title': 'পোড়ামাটির ফুলদানি বিক্রি (৩টি)',
      'titleEn': 'Sold 3 Terracotta Vases',
      'amount': '+₹1,800',
      'type': 'income',
      'time': 'আজ, সকাল ১১:৩০',
      'timeEn': 'Today, 11:30 AM',
      'category': 'ক্যাশ বিক্রি',
      'categoryEn': 'Cash Sale',
    },
    {
      'title': 'নদীর পলিমাটি ও খড় ক্রয়',
      'titleEn': 'River Clay & Straw Purchase',
      'amount': '-₹450',
      'type': 'expense',
      'time': 'আজ, সকাল ৯:১৫',
      'timeEn': 'Today, 9:15 AM',
      'category': 'কাঁচামাল',
      'categoryEn': 'Raw Material',
    },
    {
      'title': 'কাঠকয়লা ও প্রাকৃতিক লাল রং',
      'titleEn': 'Charcoal & Natural Dyes',
      'amount': '-₹320',
      'type': 'expense',
      'time': 'গতকাল',
      'timeEn': 'Yesterday',
      'category': 'জ্বালানি',
      'categoryEn': 'Fuel',
    },
    {
      'title': 'বিষ্ণুপুরী সিল্ক উত্তরীয় বিক্রি (১টি)',
      'titleEn': 'Sold 1 Bishnupuri Silk Scarf',
      'amount': '+₹2,400',
      'type': 'income',
      'time': '১২ আগস্ট',
      'timeEn': '12 Aug',
      'category': 'ইউপিআই পেমেন্ট',
      'categoryEn': 'UPI Payment',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    final guidance = loc.isBengali
        ? 'এটি আপনার ডিজিটাল ভয়েস খাতা। নিচে মাইক বোতাম টিপে বলুন আজ কত টাকা বিক্রি করলেন বা কাঁচামালে কত খরচ হলো। এআই স্বয়ংক্রিয়ভাবে হিসাব সংরক্ষণ করবে।'
        : 'This is your Digital Voice Khata. Tap the mic button to speak your daily sales or material expenses. AI will automatically log and balance your ledger.';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          loc.voiceKhataTitle,
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 17),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 20),
          onPressed: () => context.pop(),
        ),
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
            // Voice Companion
            VoiceAssistantCompanion(
              customMessage: guidance,
              autoPlay: false,
            ),

            // Financial Summary Cards
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.arrow_downward_rounded, color: Color(0xFF059669), size: 16),
                            const SizedBox(width: 4),
                            Text(
                              loc.todayIncome,
                              style: const TextStyle(color: Color(0xFF059669), fontSize: 11.5, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          loc.isBengali ? '₹১,৮০০' : '₹1,800',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF065F46)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.arrow_upward_rounded, color: Color(0xFFDC2626), size: 16),
                            const SizedBox(width: 4),
                            Text(
                              loc.todayExpense,
                              style: const TextStyle(color: Color(0xFFDC2626), fontSize: 11.5, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          loc.isBengali ? '₹৭৭০' : '₹770',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF991B1B)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Weekly Net Profit Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF059669), Color(0xFF047857)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF059669).withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 3)),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.netBalance,
                        style: const TextStyle(color: Color(0xFFD1FAE5), fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        loc.isBengali ? '₹৩,৪৩০ লাভ (+১৮%)' : '₹3,430 Profit (+18%)',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_graph_rounded, color: Colors.white, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          loc.isBengali ? 'সুস্থ ক্যাশফ্লো' : 'Healthy Flow',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Voice Recording Action Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _isListening ? const Color(0xFFEA580C) : const Color(0xFFE2E8F0), width: _isListening ? 2 : 1),
                boxShadow: const [
                  BoxShadow(color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    loc.tapToRecordEntry,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    loc.sampleKhataVoiceHint,
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 11.5, height: 1.3),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // Mic Button with Pulse Effect
                  GestureDetector(
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      setState(() {
                        _isListening = !_isListening;
                      });

                      if (_isListening) {
                        await Future.delayed(const Duration(milliseconds: 2500));
                        if (!mounted) return;
                        setState(() {
                          _isListening = false;
                          _lastRecordedText = loc.isBengali
                              ? 'হিসাব যুক্ত হয়েছে: "পোড়ামাটির ফুলদানি বিক্রি +₹৬০০"'
                              : 'Recorded: "Sold Terracotta Vase +₹600"';
                          _entries.insert(0, {
                            'title': 'পোড়ামাটির ফুলদানি বিক্রি (১টি)',
                            'titleEn': 'Sold 1 Terracotta Vase',
                            'amount': '+₹600',
                            'type': 'income',
                            'time': 'এইমাত্র',
                            'timeEn': 'Just now',
                            'category': 'ক্যাশ বিক্রি',
                            'categoryEn': 'Cash Sale',
                          });
                        });

                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(loc.khataVoiceEntryRecorded),
                            backgroundColor: const Color(0xFF059669),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _isListening
                              ? [const Color(0xFFDC2626), const Color(0xFFEF4444)]
                              : [const Color(0xFFEA580C), const Color(0xFFF97316)],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (_isListening ? const Color(0xFFDC2626) : const Color(0xFFEA580C)).withValues(alpha: 0.4),
                            blurRadius: 16,
                            spreadRadius: _isListening ? 6 : 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        _isListening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),

                  if (_isListening) ...[
                    const SizedBox(height: 12),
                    Text(
                      loc.speakingIndicator,
                      style: const TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ],

                  if (_lastRecordedText.isNotEmpty && !_isListening) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _lastRecordedText,
                        style: const TextStyle(color: Color(0xFF334155), fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Recent Transactions List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  loc.recentKhataEntries,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF0F172A)),
                ),
                Text(
                  loc.isBengali ? '৪টি এন্ট্রি' : '4 entries',
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _entries.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = _entries[index];
                final isIncome = item['type'] == 'income';

                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: isIncome ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                          color: isIncome ? const Color(0xFF059669) : const Color(0xFFDC2626),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.isBengali ? item['title'] : item['titleEn'],
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: Color(0xFF0F172A)),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${loc.isBengali ? item['time'] : item['timeEn']} • ${loc.isBengali ? item['category'] : item['categoryEn']}',
                              style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        item['amount'],
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: isIncome ? const Color(0xFF059669) : const Color(0xFFDC2626),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
