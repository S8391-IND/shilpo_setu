import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';

class HeritageTimeline extends StatelessWidget {
  const HeritageTimeline({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      scrollDirection: Axis.horizontal,
      children: [
        _buildTimelineItem('3000 BC', 'Indus Valley Origin'),
        _buildTimelineItem('1500 AD', 'Mughal Patronage'),
        _buildTimelineItem('1800 AD', 'British Trade'),
        _buildTimelineItem('2023', 'Global Recognition'),
      ],
    );
  }

  Widget _buildTimelineItem(String year, String event) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(color: saffronGold, shape: BoxShape.circle),
              ),
              Expanded(
                child: Container(height: 2, color: saffronGold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(year, style: const TextStyle(fontWeight: FontWeight.bold, color: indigoDeep)),
          Text(event, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: charcoal)),
        ],
      ),
    );
  }
}
