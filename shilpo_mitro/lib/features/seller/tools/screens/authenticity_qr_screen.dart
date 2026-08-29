import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/widgets/voice_assistant_companion.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class AuthenticityQrScreen extends ConsumerWidget {
  const AuthenticityQrScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    final guidance = loc.isBengali
        ? 'এটি আপনার পণ্যের স্মার্ট কিউআর সার্টিফিকেট। প্রতিটি প্যাকেজিংয়ের সাথে এটি যুক্ত করলে ক্রেতারা আপনার কারিগরি গল্প ও সরকারি জিআই স্বীকৃতি স্ক্যান করে দেখতে পাবেন।'
        : 'This is your Smart Authenticity QR Certificate. Affix it to physical packages to allow buyers to verify master craftsmanship and authentic GI certification.';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          loc.authenticityQrTitle,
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
          children: [
            VoiceAssistantCompanion(
              customMessage: guidance,
              autoPlay: false,
            ),

            // Certificate Visual Box
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: saffronGold, width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0x0E000000), blurRadius: 16, offset: Offset(0, 6)),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.verified_rounded, color: Color(0xFF2563EB), size: 20),
                      const SizedBox(width: 6),
                      Text(
                        loc.isBengali ? 'খাঁটি হস্তশিল্প সনদপত্র' : 'Certificate of Authenticity',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF0F172A), letterSpacing: 0.3),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    loc.isBengali ? 'শিল্প মিত্র ও ভারত সরকার কারিগর পোর্টালে নিবন্ধিত' : 'Registered on Shilpo Mitro & National Artisan Registry',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  ),
                  const Divider(color: Color(0xFFE2E8F0), height: 24),

                  // Simulated QR Code Frame
                  Container(
                    width: 170,
                    height: 170,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF0F172A), width: 2),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(Icons.qr_code_2_rounded, size: 140, color: Color(0xFF0F172A)),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.handyman_rounded, size: 20, color: Color(0xFFEA580C)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    loc.isBengali ? 'রামেশ্বরী দেবী • বিষ্ণুপুর বাঁকুড়া' : 'Rameshwari Devi • Bishnupur Bankura',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    loc.isBengali ? 'জিআই ট্যাগ নম্বর: GI-WB-BANKURA-042' : 'GI Registration: GI-WB-BANKURA-042',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF2563EB), fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    loc.scanPreviewNote,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 11.5, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Print & Download Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(loc.isBengali ? 'প্রিন্ট করার জন্য কিউআর ট্যাগ ডাউনলোড সম্পন্ন!' : 'Printable QR Tag PDF downloaded!'),
                      backgroundColor: const Color(0xFF059669),
                    ),
                  );
                },
                icon: const Icon(Icons.print_rounded, color: Colors.white, size: 20),
                label: Text(loc.generateSmartQrBtn, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEA580C),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
