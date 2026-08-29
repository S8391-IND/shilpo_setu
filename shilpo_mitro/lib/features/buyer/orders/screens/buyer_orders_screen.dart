import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class BuyerOrdersScreen extends ConsumerWidget {
  const BuyerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 20),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/buyer/home');
              }
            },
          ),
          title: Text(
            loc.myOrdersTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 17),
          ),
          bottom: TabBar(
            indicatorColor: const Color(0xFF2563EB),
            indicatorWeight: 3,
            labelColor: const Color(0xFF2563EB),
            unselectedLabelColor: const Color(0xFF64748B),
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: [
              Tab(text: loc.activeTab),
              Tab(text: loc.deliveredTab),
              Tab(text: loc.cancelledTab),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildActiveOrders(context, loc),
            _buildDeliveredOrders(context, loc),
            _buildCancelledOrders(loc),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveOrders(BuildContext context, AppLoc loc) {
    final activeOrders = [
      {
        'id': 'SHILPO-984210',
        'title': loc.activeOrderItem1,
        'artisan': 'রামেশ্বর কারিগর (বিষ্ণুপুর)',
        'price': '₹৪,৫০০',
        'status': loc.activeOrderStatus1,
        'statusColor': const Color(0xFF2563EB),
        'statusBg': const Color(0xFFEFF6FF),
        'date': '২৫ আগস্ট ২০২৩',
        'expected': loc.activeOrderExpected1,
        'image': 'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=400&q=80',
      },
      {
        'id': 'SHILPO-984211',
        'title': loc.activeOrderItem2,
        'artisan': 'শ্যামল পাল (বাঁকুড়া)',
        'price': '₹১,৮৫০',
        'status': loc.activeOrderStatus2,
        'statusColor': const Color(0xFFEA580C),
        'statusBg': const Color(0xFFFFF7ED),
        'date': '২৭ আগস্ট ২০২৩',
        'expected': loc.activeOrderExpected2,
        'image': 'https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?auto=format&fit=crop&w=400&q=80',
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: activeOrders.length,
      itemBuilder: (context, index) {
        final order = activeOrders[index];
        return _buildOrderCard(context, order, loc, isActive: true);
      },
    );
  }

  Widget _buildDeliveredOrders(BuildContext context, AppLoc loc) {
    final deliveredOrders = [
      {
        'id': 'SHILPO-872109',
        'title': loc.deliveredOrderItem1,
        'artisan': 'প্রভাত কর্মকার (বিকাশ মেটাল আর্ট)',
        'price': '₹৩,২০০',
        'status': loc.deliveredOrderStatus1,
        'statusColor': const Color(0xFF059669),
        'statusBg': const Color(0xFFECFDF5),
        'date': '১৫ আগস্ট ২০২৩',
        'expected': 'ডেলিভার্ড: ২০ আগস্ট',
        'image': 'https://images.unsplash.com/photo-1590736969955-71cc94801759?auto=format&fit=crop&w=400&q=80',
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: deliveredOrders.length,
      itemBuilder: (context, index) {
        final order = deliveredOrders[index];
        return _buildOrderCard(context, order, loc, isActive: false);
      },
    );
  }

  Widget _buildCancelledOrders(AppLoc loc) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.remove_shopping_cart_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            loc.noCancelledOrders,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Map<String, dynamic> order, AppLoc loc, {required bool isActive}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    order['image'] as String,
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order['title'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF0F172A)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'কারিগরি: ${order['artisan']}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order['price'] as String,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF0F172A)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: order['statusBg'] as Color,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              order['status'] as String,
                              style: TextStyle(
                                color: order['statusColor'] as Color,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: Color(0xFFF1F5F9), height: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'আইডি: ${order['id']}',
                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5),
                ),
                Row(
                  children: [
                    // Chat with Artisan
                    IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFFFF7ED),
                        padding: const EdgeInsets.all(8),
                      ),
                      icon: const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFFEA580C), size: 16),
                      tooltip: 'কারিগরের সাথে চ্যাট',
                      onPressed: () => context.push('/chat/conv_saree_101'),
                    ),
                    const SizedBox(width: 8),

                    // Track Order / Details Button
                    ElevatedButton(
                      onPressed: () => context.push('/buyer/orders/tracking/${order['id']}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        isActive ? loc.trackOrderBtn : loc.viewDetailsBtn,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
