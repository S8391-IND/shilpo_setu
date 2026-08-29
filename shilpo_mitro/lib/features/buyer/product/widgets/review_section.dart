import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';

class ReviewSection extends StatelessWidget {
  const ReviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Reviews', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton(onPressed: () {}, child: const Text('See All', style: TextStyle(color: indigoDeep))),
          ],
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 2,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(radius: 16, backgroundColor: Colors.grey),
                      const SizedBox(width: 8),
                      const Text('Amit P.', style: TextStyle(fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Row(children: List.generate(5, (i) => Icon(Icons.star, size: 14, color: i < 4 ? saffronGold : Colors.grey))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('Absolutely beautiful craftsmanship. Highly recommended!'),
                ],
              ),
            );
          },
        )
      ],
    );
  }
}
