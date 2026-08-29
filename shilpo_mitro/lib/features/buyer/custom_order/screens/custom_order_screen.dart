import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class CustomOrderScreen extends ConsumerStatefulWidget {
  const CustomOrderScreen({super.key});

  @override
  ConsumerState<CustomOrderScreen> createState() => _CustomOrderScreenState();
}

class _CustomOrderScreenState extends ConsumerState<CustomOrderScreen> {
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _minPriceController = TextEditingController(text: '2000');
  final TextEditingController _maxPriceController = TextEditingController(text: '5000');

  String _selectedCraft = 'weaving';
  bool _isListening = false;

  @override
  void dispose() {
    _descController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  void _handleVoicePrompt() {
    setState(() => _isListening = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎙️ ভয়েস শুনছি... আপনার কাস্টম ডিজাইনের প্রয়োজনীয়তা বলুন'),
        backgroundColor: Color(0xFFEA580C),
        duration: Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isListening = false;
          _descController.text = 'আমি রাজকীয় গাঢ় নীল রঙের বালুচরি সিল্ক শাড়ি চাই, যার আঁচলে সোনালী ময়ূরের নকশা এবং সাথে ম্যাচিং ব্লাউজ পিস থাকবে।';
        });
      }
    });
  }

  void _handleSubmit(AppLoc loc) {
    if (_descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.provideCraftReq),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(loc.customReqSuccess),
        backgroundColor: const Color(0xFF059669),
      ),
    );

    context.push('/buyer/custom-order/bids');
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          loc.requestCustomCraftTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 17),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Select Craft Type
            Text(
              loc.step1ChooseCraft,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildCraftChip('weaving', '🧶 বালুচরি ও টেক্সটাইল'),
                  const SizedBox(width: 8),
                  _buildCraftChip('pottery', '🏺 টেরাকোটা ও মৃৎশিল্প'),
                  const SizedBox(width: 8),
                  _buildCraftChip('metal', '⚒ ডোকরা ও ধাতব শিল্প'),
                  const SizedBox(width: 8),
                  _buildCraftChip('wood', '🪵 কাঠের খোদাই ও পুতুল'),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 2. Describe Requirements
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  loc.step2DescribeReq,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF0F172A)),
                ),
                TextButton.icon(
                  onPressed: _handleVoicePrompt,
                  icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: const Color(0xFFEA580C), size: 18),
                  label: Text(
                    loc.voiceInputLabel,
                    style: const TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: TextField(
                controller: _descController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: loc.customOrderHint,
                  hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 3. Reference Image Upload
            Text(
              loc.step3RefImage,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('📸 রেফারেন্স ছবি আপলোড সফল!')),
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFCBD5E1), style: BorderStyle.solid),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate_outlined, color: Color(0xFF64748B), size: 28),
                        SizedBox(height: 4),
                        Text('ছবি যোগ করুন', style: TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=200&q=80',
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 4. Budget Range
            Text(
              loc.step4Budget,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minPriceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixText: '₹ ',
                      labelText: loc.minBudget,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Text('থেকে', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _maxPriceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixText: '₹ ',
                      labelText: loc.maxBudget,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Submit Button
            ElevatedButton(
              onPressed: () => _handleSubmit(loc),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 3,
              ),
              child: Text(
                loc.postCustomReqBtn,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                loc.matchingArtisansHint,
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCraftChip(String key, String label) {
    final isSelected = _selectedCraft == key;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500)),
      selected: isSelected,
      selectedColor: const Color(0xFF2563EB),
      labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF334155)),
      backgroundColor: Colors.white,
      side: BorderSide(color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: (selected) {
        if (selected) setState(() => _selectedCraft = key);
      },
    );
  }
}
