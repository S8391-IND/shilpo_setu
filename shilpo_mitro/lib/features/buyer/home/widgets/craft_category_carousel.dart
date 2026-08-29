import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';

class CraftCategoryCarousel extends StatelessWidget {
  const CraftCategoryCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      {'name': 'বস্ত্র ও সিল্ক', 'icon': Icons.strikethrough_s},
      {'name': 'পোড়ামাটি', 'icon': Icons.local_drink},
      {'name': 'গহনা', 'icon': Icons.diamond},
      {'name': 'কাঠের কাজ', 'icon': Icons.nature},
      {'name': 'পটচিত্র', 'icon': Icons.brush},
      {'name': 'কাঁসা-পিতল', 'icon': Icons.hardware},
    ];

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          return Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: indigoDeep.withValues(alpha: 0.1),
                  child: Icon(cat['icon'] as IconData, color: indigoDeep),
                ),
                const SizedBox(height: 8),
                Text(
                  cat['name'] as String,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: charcoal),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
