import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import '../widgets/image_carousel.dart';
import '../widgets/review_section.dart';

class ProductDetailBuyer extends StatelessWidget {
  const ProductDetailBuyer({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: charcoal,
        actions: [
          IconButton(icon: const Icon(Icons.favorite_border), onPressed: () {}),
          IconButton(icon: const Icon(Icons.share), onPressed: () {}),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ImageCarousel(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Handwoven Silk Saree', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('₹4,500', style: TextStyle(fontSize: 22, color: terracotta, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(backgroundColor: indigoDeep, child: Icon(Icons.person, color: Colors.white)),
                    title: const Text('Ravi Kumar', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Master Weaver'),
                    trailing: const Text('View Profile →', style: TextStyle(color: indigoDeep)),
                    onTap: () {},
                  ),
                  const Divider(),
                  const Text('The Story Behind This Craft', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('This beautiful silk saree takes over 15 days to weave...'),
                  const SizedBox(height: 24),
                  const ReviewSection(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), side: const BorderSide(color: indigoDeep)),
                  child: const Text('Chat', style: TextStyle(color: indigoDeep)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(backgroundColor: saffronGold, padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: const Text('Add to Cart', style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
