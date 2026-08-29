import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';
import '../widgets/craft_category_carousel.dart';
import '../widgets/featured_artisan_card.dart';
import '../widgets/product_grid.dart';
import '../widgets/heritage_banner.dart';
import '../../explore/widgets/search_bar_with_voice.dart';

class BuyerHomeScreen extends ConsumerWidget {
  const BuyerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            const Icon(Icons.storefront_rounded, color: Color(0xFF1E3A8A), size: 24),
            const SizedBox(width: 8),
            Text(
              loc.shilpoMitroMarketplace,
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border_rounded, color: Color(0xFF334155)),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined, color: Color(0xFF334155)),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SearchBarWithVoice(),
                  const SizedBox(height: 16),
                  const HeritageBanner(),
                  const SizedBox(height: 24),
                  Text(
                    loc.exploreByCategory,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const CraftCategoryCarousel(),
                  const SizedBox(height: 24),
                  Text(
                    loc.featuredMasterArtisans,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 180,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 5,
                      itemBuilder: (context, index) => const FeaturedArtisanCard(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    loc.trendingHandmadeCrafts,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const ProductGrid(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: const Color(0xFF1E3A8A),
        elevation: 4,
        icon: const Icon(Icons.assignment_outlined, color: Colors.white, size: 20),
        label: Text(
          loc.requestCustomCraftAction,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13.5),
        ),
      ),
    );
  }
}
