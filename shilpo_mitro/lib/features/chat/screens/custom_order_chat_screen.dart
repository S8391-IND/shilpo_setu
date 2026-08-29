import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';

class CustomOrderChatScreen extends StatefulWidget {
  const CustomOrderChatScreen({super.key});

  @override
  State<CustomOrderChatScreen> createState() => _CustomOrderChatScreenState();
}

class _CustomOrderChatScreenState extends State<CustomOrderChatScreen> {
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController(text: '3500');
  String _selectedCraft = 'সিল্ক ও তাঁত বস্ত্র (Textiles)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('কাস্টম অর্ডার অনুরোধ (Custom Order)', style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🎨 আপনার কাঙ্ক্ষিত হস্তশিল্পের বিবরণ দিন:',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'যেমন: গাঢ় নীল রঙের বালুচরি শাড়ি, সোনালী জরির আঁচল এবং ব্লাউজ পিস...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'হস্তশিল্পের ধরন (Craft Category):',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedCraft,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                filled: true,
                fillColor: Colors.white,
              ),
              items: const [
                DropdownMenuItem(value: 'সিল্ক ও তাঁত বস্ত্র (Textiles)', child: Text('🧶 সিল্ক ও তাঁত বস্ত্র (Textiles)')),
                DropdownMenuItem(value: 'টেরাকোটা ও মৃৎশিল্প (Pottery)', child: Text('🏺 টেরাকোটা ও মৃৎশিল্প (Pottery)')),
                DropdownMenuItem(value: 'হাতে গড়া গহনা (Jewelry)', child: Text('💍 হাতে গড়া গহনা (Jewelry)')),
                DropdownMenuItem(value: 'কাঠ ও খোদাই শিল্প (Woodwork)', child: Text('🪵 কাঠ ও খোদাই শিল্প (Woodwork)')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedCraft = val);
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'আনুমানিক বাজেট (Approx Budget):',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _budgetController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                prefixText: '₹ ',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('🎉 কাস্টম অর্ডার সফলভাবে কারিগরের কাছে পাঠানো হয়েছে!'),
                    backgroundColor: forestGreen,
                  ),
                );
                context.pop();
              },
              icon: const Icon(Icons.send_rounded, color: Colors.white),
              label: const Text('অনুরোধ পাঠান (Send Request)', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEA580C),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
