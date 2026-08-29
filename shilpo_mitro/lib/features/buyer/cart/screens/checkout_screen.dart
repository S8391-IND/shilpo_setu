import 'package:flutter/material.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout', style: TextStyle(color: charcoal)), backgroundColor: creamWhite, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Delivery Address', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                title: const Text('Soumya Ranjan'),
                subtitle: const Text('123 Heritage Lane, Craft City, India 123456\n+91 9876543210'),
                trailing: TextButton(onPressed: () {}, child: const Text('Change')),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Payment Method', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  RadioListTile(value: 1, groupValue: 1, onChanged: (val) {}, title: const Text('UPI')),
                  RadioListTile(value: 2, groupValue: 1, onChanged: (val) {}, title: const Text('Credit/Debit Card')),
                  RadioListTile(value: 3, groupValue: 1, onChanged: (val) {}, title: const Text('Cash on Delivery')),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(backgroundColor: indigoDeep, padding: const EdgeInsets.all(16)),
          child: const Text('Place Order - ₹9,000', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
