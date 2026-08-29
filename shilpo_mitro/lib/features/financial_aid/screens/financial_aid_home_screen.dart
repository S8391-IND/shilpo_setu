import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';

class FinancialAidHomeScreen extends StatelessWidget {
  const FinancialAidHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creamWhite,
      appBar: AppBar(
        title: const Text('🏦 সরকারি আর্থিক ও ঋণ সহায়তা', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: forestGreen,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text('সরকারি কল্যাণমূলক প্রকল্প ও ঋণ', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: charcoal)),
          const SizedBox(height: 10),
          _buildSchemeCard('পিএম বিশ্বকর্মা যোজনা (PM Vishwakarma)', '₹৩ লাখ পর্যন্ত সহজ ঋণ, মাত্র ৫% সুদে', Icons.account_balance),
          _buildSchemeCard('মুদ্রা ঋণ - শিশু যোজনা (MUDRA Loan)', '₹৫০,০০০ পর্যন্ত ঋণ, কোনো জামানত ছাড়াই', Icons.money),
          _buildSchemeCard('কার্ডহোল্ডার কারিগর অনুদান', 'সরঞ্জাম ও তাঁত কেনার জন্য ₹১৫,০০০ অনুদান', Icons.card_giftcard),
          const SizedBox(height: 20),
          const Text('জরুরি সহায়তা ও হেল্পলাইন', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: charcoal)),
          const SizedBox(height: 10),
          ListTile(
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            leading: const Icon(Icons.phone_in_talk, color: Colors.red, size: 30),
            title: const Text('জাতীয় হস্তশিল্প ও এমএসএমই হেল্পলাইন', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            subtitle: const Text('১৮০০-১১-১৯১৯ (টোল ফ্রি)'),
            trailing: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(backgroundColor: forestGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              child: const Text('কল করুন', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSchemeCard(String title, String subtitle, IconData icon) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: forestGreen, size: 36),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: warmBrown)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: forestGreen),
        onTap: () {},
      ),
    );
  }
}
