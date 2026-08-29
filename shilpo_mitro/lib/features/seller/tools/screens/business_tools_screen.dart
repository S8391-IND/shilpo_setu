import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/widgets/voice_assistant_companion.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class BusinessToolsScreen extends ConsumerWidget {
  const BusinessToolsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    final guidance = loc.isBengali
        ? 'এটি আপনার ভার্চুয়াল ব্যবসা মিত্র। এখানে আপনি কথা বলে দৈনিক খরচের হিসাব রাখতে পারবেন, পাইকারি কোটেশন বানাতে পারবেন এবং উৎসবের আগাম চাহিদা জানতে পারবেন।'
        : 'Welcome to your Business Hub. Use voice accounting, create wholesale quotes, and forecast festive market demand.';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          loc.businessToolsTitle,
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 17),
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
            // Voice Assistant Spoken Companion
            VoiceAssistantCompanion(
              customMessage: guidance,
              autoPlay: false,
            ),

            // Top Hero Banner: Digital Virtual Business Manager
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Color(0x1A000000), blurRadius: 10, offset: Offset(0, 4)),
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
                            color: saffronGold.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            loc.isBengali ? 'এআই ভার্চুয়াল বিজনেস ম্যানেজার 🤖' : 'AI Business Copilot 🤖',
                            style: const TextStyle(color: goldenYellow, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          loc.isBengali ? 'হাতের কাজে ডিজিটাল শক্তি' : 'Empowering Traditional Artisans',
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          loc.isBengali ? 'সরকারি স্কিম, পাইকারি ক্রেতা ও দৈনিক হিসাব এক জায়গায়' : 'Govt schemes, B2B wholesale buyers & voice ledger in one place',
                          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: saffronGold.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: goldenYellow.withValues(alpha: 0.5)),
                    ),
                    child: const Icon(Icons.storefront_rounded, color: goldenYellow, size: 28),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Tool Cards Grid
            _buildToolCard(
              context: context,
              icon: Icons.mic_external_on_rounded,
              iconColor: const Color(0xFF059669),
              iconBg: const Color(0xFFECFDF5),
              title: loc.voiceKhataTitle,
              subtitle: loc.voiceKhataSub,
              badge: loc.isBengali ? 'ভয়েস চালিত' : 'Voice Enabled',
              badgeColor: const Color(0xFF059669),
              onTap: () => context.push('/seller/tools/khata'),
            ),
            const SizedBox(height: 12),

            _buildToolCard(
              context: context,
              icon: Icons.request_quote_rounded,
              iconColor: const Color(0xFF2563EB),
              iconBg: const Color(0xFFEFF6FF),
              title: loc.b2bQuotationTitle,
              subtitle: loc.b2bQuotationSub,
              badge: 'B2B Wholesale',
              badgeColor: const Color(0xFF2563EB),
              onTap: () => context.push('/seller/tools/quotation'),
            ),
            const SizedBox(height: 12),

            _buildToolCard(
              context: context,
              icon: Icons.trending_up_rounded,
              iconColor: const Color(0xFFEA580C),
              iconBg: const Color(0xFFFFF7ED),
              title: loc.demandForecasterTitle,
              subtitle: loc.demandForecasterSub,
              badge: loc.isBengali ? '+৩০০% উৎসব চাহিদা' : '+300% Festive Surge',
              badgeColor: const Color(0xFFEA580C),
              onTap: () => context.push('/seller/tools/demand'),
            ),
            const SizedBox(height: 12),

            _buildToolCard(
              context: context,
              icon: Icons.qr_code_scanner_rounded,
              iconColor: const Color(0xFF7C3AED),
              iconBg: const Color(0xFFF5F3FF),
              title: loc.authenticityQrTitle,
              subtitle: loc.authenticityQrSub,
              badge: loc.isBengali ? 'জিআই সার্টিফায়েড' : 'GI Certified',
              badgeColor: const Color(0xFF7C3AED),
              onTap: () => context.push('/seller/tools/authenticity'),
            ),
            const SizedBox(height: 12),

            // PM Vishwakarma & Financial Aid Direct Card
            _buildToolCard(
              context: context,
              icon: Icons.account_balance_rounded,
              iconColor: const Color(0xFF0891B2),
              iconBg: const Color(0xFFECFEFF),
              title: loc.pmVishwakarmaCardTitle,
              subtitle: loc.pmVishwakarmaBenefit,
              badge: loc.isBengali ? 'সরকারি অনুদান' : 'Govt Subsidy',
              badgeColor: const Color(0xFF0891B2),
              onTap: () => context.push('/seller/financial-aid'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildToolCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required String badge,
    required Color badgeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
          boxShadow: const [
            BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: Color(0xFF0F172A)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(color: badgeColor, fontSize: 10, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, height: 1.3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF94A3B8)),
          ],
        ),
      ),
    );
  }
}
