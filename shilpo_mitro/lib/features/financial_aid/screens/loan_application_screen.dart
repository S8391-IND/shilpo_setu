import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';

class LoanApplicationScreen extends StatelessWidget {
  const LoanApplicationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creamWhite,
      appBar: AppBar(
        title: const Text('Loan Application Generator', style: TextStyle(color: Colors.white)),
        backgroundColor: forestGreen,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Auto-filled Profile Data', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: charcoal)),
            const SizedBox(height: 10),
            _buildProfileDataRow('Name', 'Ramesh Artisan'),
            _buildProfileDataRow('Craft', 'Pottery'),
            _buildProfileDataRow('Monthly Sales', '₹15,000'),
            const SizedBox(height: 20),
            const Text('Loan Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: charcoal)),
            const SizedBox(height: 10),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Loan Amount Needed (₹)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Purpose of Loan',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: indigoDeep,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Generate Formal Application', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: charcoal)),
        ],
      ),
    );
  }
}
