import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class RoleSelectScreen extends ConsumerStatefulWidget {
  const RoleSelectScreen({super.key});

  @override
  ConsumerState<RoleSelectScreen> createState() => _RoleSelectScreenState();
}

class _RoleSelectScreenState extends ConsumerState<RoleSelectScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return Scaffold(
      backgroundColor: const Color(0xFF0C0F17),
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar Title
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
              child: Column(
                children: [
                  Text(
                    loc.o_chooseYourRole,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    loc.o_areYouArtisanOrBuyer,
                    style: TextStyle(
                      color: goldenYellow.withValues(alpha: 0.9),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),

            // Two Full-Height Visual Role Cards
            Expanded(
              child: Row(
                children: [
                  // --- 1. LEFT HALF: I CREATE (SELLER / ARTISAN AT WORK) ---
                  Expanded(
                    child: _buildRoleCard(
                      context: context,
                      title: loc.sellerRoleTitle,
                      subtitle: loc.sellerRoleSub,
                      roleBadge: loc.o_artisanMaker,
                      imageUrl: 'https://images.unsplash.com/photo-1590736969955-71cc94801759?auto=format&fit=crop&w=800&q=80', // Indian pottery & handloom artisan at wheel
                      gradientColors: [
                        const Color(0xFF4A1000).withValues(alpha: 0.85),
                        const Color(0xFFB73A00).withValues(alpha: 0.70),
                        const Color(0xFF1E0700).withValues(alpha: 0.95),
                      ],
                      accentColor: saffronGold,
                      btnText: loc.sellerRoleBtn,
                      heroTag: 'role_seller',
                      icon: Icons.handyman_rounded,
                      onTap: () {
                        ref.read(selectedRoleProvider.notifier).state = 'seller';
                        context.go('/seller/login');
                      },
                    ),
                  ),

                  Container(width: 2, color: Colors.white.withValues(alpha: 0.15)),

                  // --- 2. RIGHT HALF: I BUY (BUYER SHOPPING / ADMIRING CRAFTS) ---
                  Expanded(
                    child: _buildRoleCard(
                      context: context,
                      title: loc.buyerRoleTitle,
                      subtitle: loc.buyerRoleSub,
                      roleBadge: loc.o_buyerCollector,
                      imageUrl: 'https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?auto=format&fit=crop&w=800&q=80', // Buyer shopping handcrafted treasures
                      gradientColors: [
                        const Color(0xFF0D1B48).withValues(alpha: 0.85),
                        const Color(0xFF1A368A).withValues(alpha: 0.70),
                        const Color(0xFF050B1E).withValues(alpha: 0.95),
                      ],
                      accentColor: skyBlue,
                      btnText: loc.buyerRoleBtn,
                      heroTag: 'role_buyer',
                      icon: Icons.shopping_bag_rounded,
                      onTap: () {
                        ref.read(selectedRoleProvider.notifier).state = 'buyer';
                        context.go('/buyer/login');
                      },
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

  Widget _buildRoleCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String roleBadge,
    required String imageUrl,
    required List<Color> gradientColors,
    required Color accentColor,
    required String btnText,
    required String heroTag,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background Atmospheric Image of Artisan / Buyer
          Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(color: gradientColors.last);
            },
          ),

          // Rich Gradient Overlay for readability and ambiance
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: gradientColors,
              ),
            ),
          ),

          // Card Foreground Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top Tag Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: accentColor.withValues(alpha: 0.6)),
                  ),
                  child: Text(
                    roleBadge,
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                // Center Icon + Titles
                Column(
                  children: [
                    Hero(
                      tag: heroTag,
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.35),
                          border: Border.all(color: accentColor, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withValues(alpha: 0.4),
                              blurRadius: 18,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(icon, size: 38, color: accentColor),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 2)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.35,
                        shadows: const [
                          Shadow(color: Colors.black87, blurRadius: 4),
                        ],
                      ),
                    ),
                  ],
                ),

                // Bottom Action Button
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [accentColor, accentColor.withValues(alpha: 0.85)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.45),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    btnText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
