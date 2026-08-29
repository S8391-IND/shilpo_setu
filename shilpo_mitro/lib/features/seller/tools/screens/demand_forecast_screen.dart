import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/core/widgets/voice_assistant_companion.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class DemandForecastScreen extends ConsumerWidget {
  const DemandForecastScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    final guidance = loc.isBengali
        ? 'আসন্ন উৎসবের পূর্বাভাস: দীপাবলি ও দুর্গাপূজায় মাটির প্রদীপ ও হাতে বোনা শাড়ির চাহিদা ৩০০% বৃদ্ধি পাবে। এখনই কাঁচামাল সংগ্রহ করে স্টক তৈরি করলে ৩৫% বাড়তি লাভ পাবেন।'
        : 'Festive forecast radar: Terracotta Diyas and Handwoven Sarees demand is surging by 300%. Prepare stock early to capture peak seasonal profits.';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          loc.demandForecasterTitle,
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 16),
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
            VoiceAssistantCompanion(
              customMessage: guidance,
              autoPlay: false,
            ),

            // Top Radar Alert Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEA580C), Color(0xFFC2410C)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: const Color(0xFFEA580C).withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            loc.isBengali ? 'উচ্চ চাহিদা রাডার 📡' : 'High Demand Radar 📡',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          loc.diwaliSurgeTitle,
                          style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          loc.diwaliSurgeAdvice,
                          style: const TextStyle(color: Color(0xFFFFEDD5), fontSize: 12, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Durga Puja Card
            _buildFestivalCard(
              title: loc.durgaPujaSurgeTitle,
              advice: loc.durgaPujaSurgeAdvice,
              color: const Color(0xFF7C3AED),
              bgColor: const Color(0xFFF5F3FF),
              icon: Icons.local_florist_rounded,
              tag: loc.isBengali ? '+২৫০% তাঁতবস্ত্র চাহিদা' : '+250% Handloom Surge',
            ),
            const SizedBox(height: 14),

            // Corporate Gifting Season Card
            _buildFestivalCard(
              title: loc.isBengali ? 'কর্পোরেট গিফটিং সিজন (নভেম্বর - জানুয়ারি)' : 'Corporate Gifting Season (Nov - Jan)',
              advice: loc.isBengali
                  ? 'আইটি ও বহুজাতিক কোম্পানিগুলো ডোকরা মেটালওয়ার্ক ও কাঠের খোদাই সামগ্রী বাল্কে উপহার হিসেবে বুকিং করছে।'
                  : 'IT and MNC firms are placing bulk orders for Dhokra brass crafts and handcrafted woodwork gift sets.',
              color: const Color(0xFF0891B2),
              bgColor: const Color(0xFFECFEFF),
              icon: Icons.card_giftcard_rounded,
              tag: loc.isBengali ? '+১৮০% পাইকারি বুকিং' : '+180% Bulk Gifting',
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildFestivalCard({
    required String title,
    required String advice,
    required Color color,
    required Color bgColor,
    required IconData icon,
    required String tag,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF0F172A))),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                      child: Text(tag, style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            advice,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, height: 1.35),
          ),
        ],
      ),
    );
  }
}
