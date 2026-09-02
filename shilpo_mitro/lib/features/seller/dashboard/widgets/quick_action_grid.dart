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
        Expanded(
          child: _buildAction(
            context,
            Icons.inventory_2_outlined,
            loc.quickActionProducts,
            const Color(0xFFEA580C),
            const Color(0xFFFFF7ED),
            () => context.push('/seller/products'),
          ),
        ),
        Expanded(
          child: _buildAction(
            context,
            Icons.groups_rounded,
            loc.isBengali ? 'কারিগর সমাজ' : 'Community',
            const Color(0xFF2563EB),
            const Color(0xFFEFF6FF),
            () => context.push('/community'),
            badgeText: 'HOT',
          ),
        ),
        Expanded(
          child: _buildAction(
            context,
            Icons.account_balance_outlined,
            loc.isBengali ? 'ঐতিহ্য' : 'Heritage',
            const Color(0xFFD97706),
            const Color(0xFFFEF3C7),
            () => context.push('/heritage'),
            badgeText: 'GI',
          ),
        ),
        Expanded(
          child: _buildAction(
            context,
            Icons.calculate_outlined,
            loc.isBengali ? 'ভয়েস খাতা' : 'Voice Khata',
            const Color(0xFF059669),
            const Color(0xFFECFDF5),
            () => context.push('/seller/tools/khata'),
          ),
        ),
        Expanded(
          child: _buildAction(
            context,
            Icons.storefront_outlined,
            loc.isBengali ? 'ব্যবসা হাব' : 'Business Hub',
            const Color(0xFF7C3AED),
            const Color(0xFFF5F3FF),
            () => context.push('/seller/tools'),
          ),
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
    VoidCallback onTap, {
    String? badgeText,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 4.0),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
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
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: bgColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: brandColor, size: 20),
                  ),
                ),
                if (badgeText != null)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
                      decoration: BoxDecoration(
                        color: badgeText == 'GI' ? const Color(0xFF059669) : const Color(0xFFDC2626),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        badgeText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF334155),
                ),
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
