import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import '../../home/widgets/product_grid.dart';

class ArtisanProfileScreen extends StatelessWidget {
  const ArtisanProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creamWhite,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(color: Colors.grey),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const CircleAvatar(radius: 50, backgroundColor: terracotta),
                  const SizedBox(height: 16),
                  const Text('Ravi Kumar 🏅', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const Text('Master Potter • Jaipur, Rajasthan', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 16),
                  const Text('Creating traditional blue pottery for over 20 years, carrying forward my family legacy.', textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.chat),
                        label: const Text('Message'),
                        style: ElevatedButton.styleFrom(backgroundColor: indigoDeep, foregroundColor: Colors.white),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.favorite_border),
                        label: const Text('Follow'),
                        style: OutlinedButton.styleFrom(foregroundColor: terracotta),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const ProductGrid(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
