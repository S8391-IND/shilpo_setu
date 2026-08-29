import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/theme/app_colors.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class OrderTrackingScreen extends ConsumerWidget {
  final String? orderId;
  const OrderTrackingScreen({super.key, this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);
    final displayId = orderId ?? 'SHILPO-984210';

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
          loc.liveOrderTrackingTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 17),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFFEA580C)),
            tooltip: 'কারিগরের সাথে চ্যাট',
            onPressed: () => context.push('/chat/conv_saree_101'),
          ),
          const SizedBox(width: 4),
        ],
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
            // Order Summary Header Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ট্র্যাকিং নম্বর: $displayId',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'BlueDart Express',
                          style: TextStyle(color: Color(0xFF2563EB), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    loc.estDeliveryTracking,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF059669)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'ডেলিভারি ঠিকানা: ফ্ল্যাট ৪বি, লেক গার্ডেন্স, কলকাতা - ৭০০০৪৫',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 12.5),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Vertical Stepper Timeline
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.shipmentTimeline,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 16),
                  _buildTrackingStep(
                    title: 'অর্ডার নিশ্চিত ও কারিগরি শুরু',
                    subtitle: '২৪ আগস্ট, সকাল ১০:০০ AM · বিষ্ণুপুর স্টুডিও',
                    isCompleted: true,
                  ),
                  _buildTrackingStep(
                    title: 'গুণমান পরীক্ষা ও বিশেষ প্যাকেজিং সম্পন্ন',
                    subtitle: '২৫ আগস্ট, দুপুর ২:১৫ PM · ৫ স্তর সুরক্ষিত বাবল বক্স',
                    isCompleted: true,
                  ),
                  _buildTrackingStep(
                    title: 'কুরিয়ারে হস্তান্তর (In Transit)',
                    subtitle: '২৬ আগস্ট, সকাল ১১:৩০ AM · কলকাতা সেন্ট্রাল হাব',
                    isCompleted: true,
                  ),
                  _buildTrackingStep(
                    title: 'ডেলিভারির জন্য বের হয়েছে (Out for Delivery)',
                    subtitle: 'প্রত্যাশিত: আজ বিকাল ৪:০০ PM এর মধ্যে',
                    isCompleted: false,
                    isCurrent: true,
                  ),
                  _buildTrackingStep(
                    title: 'সফল ডেলিভারি (Delivered)',
                    subtitle: 'ওটিপি ভেরিফিকেশন সহ গ্রাহকের কাছে হস্তান্তর',
                    isCompleted: false,
                    isLast: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Action Buttons (Chat with Artisan + Support)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Color(0xFFEA580C)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFFEA580C)),
                    label: Text(
                      loc.chatWithArtisanTracking,
                      style: const TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.bold),
                    ),
                    onPressed: () => context.push('/chat/conv_saree_101'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color(0xFF2563EB),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.receipt_long_rounded, color: Colors.white),
                    label: Text(
                      loc.downloadInvoice,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('📄 ইনভয়েস সফলভাবে ডাউনলোড করা হয়েছে!'),
                          backgroundColor: Color(0xFF059669),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingStep({
    required String title,
    required String subtitle,
    required bool isCompleted,
    bool isCurrent = false,
    bool isLast = false,
  }) {
    final color = isCompleted ? forestGreen : (isCurrent ? const Color(0xFF2563EB) : const Color(0xFFCBD5E1));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isCompleted ? forestGreen : (isCurrent ? const Color(0xFF2563EB) : Colors.white),
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, size: 13, color: Colors.white)
                  : (isCurrent
                      ? const Center(child: Text('📍', style: TextStyle(fontSize: 10)))
                      : null),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 42,
                color: isCompleted ? forestGreen : const Color(0xFFE2E8F0),
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: isCompleted || isCurrent ? FontWeight.bold : FontWeight.w500,
                    color: isCompleted || isCurrent ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isCompleted ? forestGreen : const Color(0xFF64748B),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
