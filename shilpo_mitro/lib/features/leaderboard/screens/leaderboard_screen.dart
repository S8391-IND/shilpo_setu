import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creamWhite,
      appBar: AppBar(
        title: const Text('🏆 কারিগর সম্মাননা ও লিডারবোর্ড', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: indigoDeep,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('এই মাসের সেরা তিন কারিগর', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: charcoal)),
            const SizedBox(height: 8),
            const Text('অর্ডার সংখ্যা, ক্রেতার রেটিং ও গুণমানের ভিত্তিতে নির্বাচিত', style: TextStyle(fontSize: 12, color: warmBrown)),
            const SizedBox(height: 32),
            // Podium
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildPodium('২য়', 'রুপো 🥈', '₹৩,০০০', 110, Colors.grey.shade400),
                _buildPodium('১ম', 'সোনা 🥇', '₹৫,০০০', 140, goldenYellow),
                _buildPodium('৩য়', 'ব্রোঞ্জ 🥉', '₹১,৫০০', 90, const Color(0xFFCD7F32)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPodium(String rank, String title, String prize, double height, Color color) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: saffronGold,
          child: Text(rank, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        const SizedBox(height: 8),
        Container(
          width: 95,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              Text(prize, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: forestGreen)),
            ],
          ),
        ),
      ],
    );
  }
}
