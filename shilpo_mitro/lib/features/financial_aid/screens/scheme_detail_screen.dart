import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';

class SchemeDetailScreen extends StatelessWidget {
  const SchemeDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creamWhite,
      appBar: AppBar(
        title: const Text('Scheme Details', style: TextStyle(color: Colors.white)),
        backgroundColor: forestGreen,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PM Vishwakarma Yojana', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: charcoal)),
            const SizedBox(height: 10),
            const Text('A central sector scheme to support traditional artisans and craftspeople.', style: TextStyle(fontSize: 16, color: warmBrown)),
            const SizedBox(height: 20),
            const Text('Benefits:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: charcoal)),
            const ListTile(
              leading: Icon(Icons.check_circle, color: forestGreen),
              title: Text('Collateral-free enterprise development loans up to ₹3 lakh'),
            ),
            const ListTile(
              leading: Icon(Icons.check_circle, color: forestGreen),
              title: Text('Concessional interest rate of 5%'),
            ),
            const SizedBox(height: 20),
            const Text('Eligibility:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: charcoal)),
            const ListTile(
              leading: Icon(Icons.check_box, color: saffronGold),
              title: Text('Must be an artisan working with hands and tools'),
            ),
            const ListTile(
              leading: Icon(Icons.check_box_outline_blank, color: Colors.grey),
              title: Text('Minimum age of 18 years'),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: forestGreen,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Apply Now', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
