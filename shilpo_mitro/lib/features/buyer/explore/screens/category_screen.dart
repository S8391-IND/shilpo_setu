import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import '../../home/widgets/product_grid.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pottery & Ceramics'),
        backgroundColor: creamWhite,
        foregroundColor: charcoal,
        elevation: 0,
      ),
      backgroundColor: creamWhite,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: indigoDeep.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: indigoDeep),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Learn about the rich heritage of Indian Pottery.',
                      style: TextStyle(color: indigoDeep),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const ProductGrid(),
          ],
        ),
      ),
    );
  }
}
