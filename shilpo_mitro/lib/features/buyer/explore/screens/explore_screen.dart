import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import '../widgets/search_bar_with_voice.dart';
import '../../home/widgets/product_grid.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creamWhite,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SearchBarWithVoice(),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  FilterChip(label: const Text('Price ₹'), onSelected: (_) {}),
                  const SizedBox(width: 8),
                  FilterChip(label: const Text('Craft Type'), onSelected: (_) {}),
                  const SizedBox(width: 8),
                  FilterChip(label: const Text('Region'), onSelected: (_) {}),
                  const SizedBox(width: 8),
                  FilterChip(label: const Text('Rating ⭐'), onSelected: (_) {}),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: ProductGrid(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
