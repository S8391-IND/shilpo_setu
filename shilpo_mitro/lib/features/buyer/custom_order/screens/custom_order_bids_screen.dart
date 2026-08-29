import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class CustomOrderBidsScreen extends ConsumerWidget {
  const CustomOrderBidsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    final bids = [
      {
        'id': 'bid_1',
        'artisanName': 'রামেশ্বর কারিগর 🏅',
        'badge': 'মাস্টার উইভার (বিষ্ণুপুর)',
        'price': '₹৪,৫০০',
        'timeline': '৭ দিনের মধ্যে তৈরি ও পাঠানো হবে',
        'message': 'নমস্কার! আমি ১০০% খাঁটি তসর রেশম সুতো এবং সোনা-রুপোর জরির ময়ূর পাড় বুনে শাড়িটি প্রস্তুত করব। সাথে ব্লাউজ পিস অন্তর্ভুক্ত থাকবে।',
        'rating': '৪.৯ ★ (১৮৪ রিভিউ)',
        'avatar': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80',
      },
      {
        'id': 'bid_2',
        'artisanName': 'সুমন মালাকার',
        'badge': 'ঐতিহ্যবাহী তাঁতি সমবায়',
        'price': '₹৪,২০০',
        'timeline': '১০ দিনের মধ্যে তৈরি হবে',
        'message': 'আমরা প্রাকৃতিক জৈব নীল রঙে ডাই করে ঐতিহ্যবাহী নকশায় বুনে দেব। ডেলিভারি চার্জ সম্পূর্ণ বিনামূল্যে থাকবে।',
        'rating': '৪.৭ ★ (৯২ রিভিউ)',
        'avatar': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=200&q=80',
      },
    ];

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
          loc.artisanBidsTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 17),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bids.length,
        itemBuilder: (context, index) {
          final bid = bids[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: NetworkImage(bid['avatar'] as String),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bid['artisanName'] as String,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                            ),
                            Text(
                              bid['badge'] as String,
                              style: const TextStyle(color: Color(0xFFEA580C), fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            Text(
                              bid['rating'] as String,
                              style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            bid['price'] as String,
                            style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF2563EB), fontSize: 18),
                          ),
                          const Text('কোটেশন মূল্য', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      bid['message'] as String,
                      style: const TextStyle(color: Color(0xFF334155), fontSize: 13, height: 1.35),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule_rounded, color: Color(0xFF059669), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        bid['timeline'] as String,
                        style: const TextStyle(color: Color(0xFF059669), fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.push('/chat/conv_saree_101'),
                          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16, color: Color(0xFF2563EB)),
                          label: Text(
                            loc.chatNegotiate,
                            style: const TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 12.5),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: const BorderSide(color: Color(0xFF2563EB)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('🎉 কারিগরের অফার গ্রহণ করা হয়েছে! চেকআউট প্রস্তুত।'),
                                backgroundColor: Color(0xFF059669),
                              ),
                            );
                            context.push('/buyer/cart/checkout');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEA580C),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            loc.acceptBidBtn,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
