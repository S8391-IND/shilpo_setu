import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/services/auth_service.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _showLanguageBottomSheet(BuildContext context, WidgetRef ref, String currentLang, AppLoc loc) {
    final languages = [
      {'name': 'Bengali', 'native': 'বাংলা', 'emoji': '🌺', 'color': const Color(0xFF800000)},
      {'name': 'Hindi', 'native': 'हिन्दी', 'emoji': '🪔', 'color': const Color(0xFFBF360C)},
      {'name': 'English', 'native': 'English', 'emoji': '🎄', 'color': const Color(0xFF0F381E)},
      {'name': 'Tamil', 'native': 'தமிழ்', 'emoji': '🌾', 'color': const Color(0xFF1A237E)},
      {'name': 'Telugu', 'native': 'తెలుగు', 'emoji': '🌸', 'color': const Color(0xFF4A148C)},
      {'name': 'Marathi', 'native': 'मराठी', 'emoji': '🚩', 'color': const Color(0xFF880E4F)},
      {'name': 'Gujarati', 'native': 'ગુજરાતી', 'emoji': '🪘', 'color': const Color(0xFF004D40)},
      {'name': 'Kannada', 'native': 'ಕನ್ನಡ', 'emoji': '👑', 'color': const Color(0xFF4E342E)},
      {'name': 'Odia', 'native': 'ଓଡ଼ିଆ', 'emoji': '🚩', 'color': const Color(0xFF5D1049)},
      {'name': 'Punjabi', 'native': 'ਪੰਜਾਬੀ', 'emoji': '🥁', 'color': const Color(0xFFE65100)},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.chooseLanguageTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: languages.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    itemBuilder: (context, index) {
                      final item = languages[index];
                      final isSelected = currentLang == item['name'];

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: (item['color'] as Color).withValues(alpha: 0.15),
                          child: Text(item['emoji'] as String, style: const TextStyle(fontSize: 18)),
                        ),
                        title: Text(
                          item['native'] as String,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                            color: isSelected ? const Color(0xFFEA580C) : const Color(0xFF0F172A),
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(
                          item['name'] as String,
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle_rounded, color: Color(0xFFEA580C), size: 22)
                            : null,
                        onTap: () async {
                          final newLang = item['name'] as String;
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setString('language', newLang);
                          ref.read(selectedLanguageProvider.notifier).state = newLang;
                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          loc.profileTitle,
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_2_rounded, color: Color(0xFFEA580C), size: 24),
            tooltip: loc.menuGiCertificatePrint,
            onPressed: () => context.push('/seller/tools/authenticity'),
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Column(
          children: [
            // 1. Master Artisan Info Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                boxShadow: const [
                  BoxShadow(color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 2)),
                ],
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: saffronGold, width: 2.5),
                        ),
                        child: const CircleAvatar(
                          radius: 40,
                          backgroundImage: NetworkImage(
                            'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=300&q=80',
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFF059669),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.verified_rounded, color: Colors.white, size: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    loc.artisanNameSample,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    loc.artisanLocationSample,
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),

                  // GI Tag Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Text(
                      loc.isBengali ? 'জিআই কোড: GI-WB-BANKURA-042' : 'GI Code: GI-WB-BANKURA-042',
                      style: const TextStyle(color: Color(0xFF2563EB), fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Divider(color: Color(0xFFF1F5F9), height: 1),
                  const SizedBox(height: 14),

                  // Stats Row
                  _buildStatsRow(loc),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. Govt Credentials & Registrations Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_user_rounded, color: Color(0xFF059669), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        loc.artisanCredentialsTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: Color(0xFF0F172A)),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFFF1F5F9), height: 18),
                  _buildCredentialRow(loc.pehchanIdCard, 'IND-WB-2024-9982', loc.pehchanVerified),
                  _buildCredentialRow(loc.pmVishwakarmaId, 'PMV-2024-WB-8891', loc.isBengali ? 'সক্রিয় ✓' : 'Active ✓'),
                  _buildCredentialRow(loc.udyamNumber, 'UDYAM-WB-03-009123', loc.isBengali ? 'নিবন্ধিত ✓' : 'Registered ✓'),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 3. Direct B2B Bank Payouts Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.account_balance_rounded, color: Color(0xFF2563EB), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        loc.bankUpiTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: Color(0xFF0F172A)),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFFF1F5F9), height: 18),
                  _buildInfoRow(loc.isBengali ? 'ব্যাংক হিসাব' : 'Bank Account', loc.bankAccountDetail),
                  _buildInfoRow(loc.isBengali ? 'সরাসরি ইউপিআই' : 'Direct UPI', loc.upiIdDetail),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 4. Copilot Navigation & Settings Menu
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                ),
                child: Column(
                  children: [
                    _buildMenuItem(
                      icon: Icons.language_rounded,
                      iconColor: const Color(0xFFEA580C),
                      title: loc.menuChangeLanguage,
                      subtitle: selectedLanguage,
                      onTap: () => _showLanguageBottomSheet(context, ref, selectedLanguage, loc),
                    ),
                    const Divider(color: Color(0xFFF1F5F9), height: 1),
                    _buildMenuItem(
                      icon: Icons.qr_code_2_rounded,
                      iconColor: const Color(0xFF7C3AED),
                      title: loc.menuGiCertificatePrint,
                      onTap: () => context.push('/seller/tools/authenticity'),
                    ),
                    const Divider(color: Color(0xFFF1F5F9), height: 1),
                    _buildMenuItem(
                      icon: Icons.groups_rounded,
                      iconColor: const Color(0xFF059669),
                      title: loc.menuCommunityCircle,
                      onTap: () => context.push('/seller/community'),
                    ),
                    const Divider(color: Color(0xFFF1F5F9), height: 1),
                    _buildMenuItem(
                      icon: Icons.emoji_events_outlined,
                      iconColor: const Color(0xFFD97706),
                      title: loc.menuLeaderboard,
                      onTap: () => context.push('/seller/leaderboard'),
                    ),
                    const Divider(color: Color(0xFFF1F5F9), height: 1),
                    _buildMenuItem(
                      icon: Icons.school_rounded,
                      iconColor: const Color(0xFF312E81),
                      title: loc.crafterAcademyTitle,
                      onTap: () => context.push('/tutorials'),
                    ),
                    const Divider(color: Color(0xFFF1F5F9), height: 1),
                    _buildMenuItem(
                      icon: Icons.logout_rounded,
                      iconColor: const Color(0xFFDC2626),
                      title: loc.menuLogout,
                      isDestructive: true,
                      onTap: () async {
                        final authService = AuthService();
                        await authService.logout();
                        ref.read(authStateProvider.notifier).state = false;
                        if (context.mounted) {
                          context.go('/seller/login');
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(AppLoc loc) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStat(loc.statProductsLabel, loc.isBengali ? '১৫ টি' : '15 items', const Color(0xFFEA580C)),
        Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),
        _buildStat(loc.statOrdersLabel, loc.isBengali ? '৪২ টি' : '42 orders', const Color(0xFF2563EB)),
        Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),
        _buildStat(loc.statRatingLabel, '৪.৮ ⭐', const Color(0xFF059669)),
      ],
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildCredentialRow(String label, String code, String badge) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w500)),
              Text(code, style: const TextStyle(fontSize: 12.5, color: Color(0xFF0F172A), fontWeight: FontWeight.w700)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(badge, style: const TextStyle(color: Color(0xFF059669), fontSize: 10.5, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontSize: 12.5, color: Color(0xFF0F172A), fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDestructive ? const Color(0xFFFEF2F2) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? const Color(0xFFDC2626) : const Color(0xFF0F172A),
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: const TextStyle(color: Color(0xFFEA580C), fontSize: 11.5, fontWeight: FontWeight.w500),
            )
          : null,
      trailing: const Icon(Icons.chevron_right, color: Color(0xFF94A3B8), size: 18),
      onTap: onTap,
    );
  }
}
