import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class QuickActionGrid extends ConsumerWidget {
  const QuickActionGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildAction(
          context,
          Icons.inventory_2_outlined,
          loc.quickActionProducts,
          const Color(0xFFEA580C),
          const Color(0xFFFFF7ED),
          () => context.push('/seller/products'),
        ),
        _buildAction(
          context,
          Icons.calculate_outlined,
          loc.isBengali ? 'ভয়েস খাতা' : 'Voice Khata',
          const Color(0xFF059669),
          const Color(0xFFECFDF5),
          () => context.push('/seller/tools/khata'),
        ),
        _buildAction(
          context,
          Icons.storefront_outlined,
          loc.isBengali ? 'ব্যবসা মিত্র' : 'Business Hub',
          const Color(0xFF2563EB),
          const Color(0xFFEFF6FF),
          () => context.push('/seller/tools'),
        ),
        _buildAction(
          context,
          Icons.account_balance_outlined,
          loc.quickActionHeritage,
          const Color(0xFF7C3AED),
          const Color(0xFFF5F3FF),
          () => context.push('/heritage'),
        ),
      ],
    );
  }

  Widget _buildAction(
    BuildContext context,
    IconData icon,
    String label,
    Color brandColor,
    Color bgColor,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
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
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: brandColor, size: 22),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
