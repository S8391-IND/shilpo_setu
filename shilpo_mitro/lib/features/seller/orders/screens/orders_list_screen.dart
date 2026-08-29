import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class OrdersListScreen extends ConsumerWidget {
  const OrdersListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return DefaultTabController(
      length: 6,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(
            loc.ordersScreenTitle,
            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0F172A), fontSize: 17),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          actions: [
            IconButton(
              icon: const Icon(Icons.receipt_long_rounded, color: Color(0xFF2563EB)),
              tooltip: loc.b2bQuotationTitle,
              onPressed: () => context.push('/seller/tools/quotation'),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: const Color(0xFFEA580C),
            indicatorWeight: 3,
            labelColor: const Color(0xFFEA580C),
            unselectedLabelColor: const Color(0xFF64748B),
            labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            tabs: [
              Tab(text: loc.isBengali ? 'বিটুবি বাল্ক (B2B)' : 'B2B Wholesale'),
              Tab(text: loc.tabNew),
              Tab(text: loc.tabProcessing),
              Tab(text: loc.tabShipped),
              Tab(text: loc.tabDelivered),
              Tab(text: loc.tabAll),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildB2bBulkList(context, loc),
            _buildOrderList(loc, 'New'),
            _buildOrderList(loc, 'Processing'),
            _buildOrderList(loc, 'Shipped'),
            _buildOrderList(loc, 'Delivered'),
            _buildOrderList(loc, null),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color(0xFF2563EB),
          icon: const Icon(Icons.post_add_rounded, color: Colors.white),
          label: Text(
            loc.isBengali ? 'নতুন বিটুবি কোটেশন' : 'New B2B Quote',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          onPressed: () => context.push('/seller/tools/quotation'),
        ),
      ),
    );
  }

  Widget _buildB2bBulkList(BuildContext context, AppLoc loc) {
    final bulkInquiries = [
      {
        'buyer': 'Taj Heritage Hotel, Kolkata',
        'product': 'টেরাকোটা ফুলদানি ও ল্যাম্পশেড (Terracotta Sets)',
        'quantity': '১৫০ পিস (150 pcs)',
        'value': '₹১,১২,৫০০',
        'status': loc.isBengali ? 'কোটেশন গৃহীত ✓' : 'Quote Accepted ✓',
        'badgeColor': const Color(0xFF059669),
        'badgeBg': const Color(0xFFECFDF5),
        'date': 'ডেলিভারি: আগামী ৩০ সেপ্টেম্বর',
        'icon': '🏛️',
      },
      {
        'buyer': 'Dilli Haat Crafts Pavilion',
        'product': 'বালুচরি রেশম উত্তরীয় ও শাল (Baluchari Scarves)',
        'quantity': '৮০ পিস (80 pcs)',
        'value': '₹১,৯২,০০০',
        'status': loc.isBengali ? 'দরদাম চলছে 💬' : 'In Negotiation 💬',
        'badgeColor': const Color(0xFF2563EB),
        'badgeBg': const Color(0xFFEFF6FF),
        'date': 'ডেলিভারি: ১৫ অক্টোবর',
        'icon': '🧶',
      },
      {
        'buyer': 'State Tourism Emporium, Mumbai',
        'product': 'ডোকরা পিতলের গণেশ মূর্তি (Dhokra Brass)',
        'quantity': '২০০ পিস (200 pcs)',
        'value': '₹১,৭০,০০০',
        'status': loc.isBengali ? 'সরকারি অনুমোদন অপেক্ষমাণ ⏳' : 'Awaiting Govt PO ⏳',
        'badgeColor': const Color(0xFFD97706),
        'badgeBg': const Color(0xFFFEF3C7),
        'date': 'ডেলিভারি: দিওয়ালি উৎসব',
        'icon': '⚒️',
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 80),
      itemCount: bulkInquiries.length,
      itemBuilder: (context, index) {
        final item = bulkInquiries[index];
        final badgeColor = item['badgeColor'] as Color;
        final badgeBg = item['badgeBg'] as Color;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: const [
              BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(item['icon'] as String, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Text(
                        item['buyer'] as String,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: Color(0xFF0F172A)),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(6)),
                    child: Text(
                      item['status'] as String,
                      style: TextStyle(color: badgeColor, fontWeight: FontWeight.w700, fontSize: 11),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item['product'] as String,
                style: const TextStyle(color: Color(0xFF334155), fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${item["quantity"]} • ${item["date"]}',
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 11.5),
                  ),
                  Text(
                    item['value'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF2563EB)),
                  ),
                ],
              ),
              const Divider(color: Color(0xFFF1F5F9), height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => context.push('/seller/tools/quotation'),
                    icon: const Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF2563EB)),
                    label: Text(
                      loc.isBengali ? 'কোটেশন দেখুন' : 'View Quote',
                      style: const TextStyle(color: Color(0xFF2563EB), fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      side: const BorderSide(color: Color(0xFF2563EB)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => context.push('/chat'),
                    icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16, color: Colors.white),
                    label: Text(
                      loc.isBengali ? 'ক্রেতার সাথে চ্যাট' : 'Chat with Buyer',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF059669),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrderList(AppLoc loc, String? status) {
    final orders = [
      {
        'id': '#ORD001',
        'buyer': 'অনন্যা শর্মা',
        'product': loc.productTerracottaVase,
        'price': '₹৪৫০',
        'date': loc.s_dateToday,
        'status': 'New',
        'statusLabel': loc.tabNew,
        'badgeColor': const Color(0xFFDC2626),
        'badgeBg': const Color(0xFFFEF2F2),
        'icon': '🏺',
      },
      {
        'id': '#ORD002',
        'buyer': 'বিক্রম সিং',
        'product': loc.productWoodenElephant,
        'price': '₹৮৫০',
        'date': loc.s_dateYesterday,
        'status': 'Shipped',
        'statusLabel': loc.tabShipped,
        'badgeColor': const Color(0xFF2563EB),
        'badgeBg': const Color(0xFFEFF6FF),
        'icon': '🪵',
      },
      {
        'id': '#ORD003',
        'buyer': 'প্রিয়া সেন',
        'product': loc.productHandwovenSaree,
        'price': '₹২,৫০০',
        'date': loc.s_dateAug12,
        'status': 'Delivered',
        'statusLabel': loc.tabDelivered,
        'badgeColor': const Color(0xFF059669),
        'badgeBg': const Color(0xFFECFDF5),
        'icon': '🧶',
      },
    ].where((o) => status == null || o['status'] == status).toList();

    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.receipt_long_outlined, size: 64, color: Color(0xFFCBD5E1)),
            const SizedBox(height: 14),
            Text(
              loc.noOrdersFound,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 80),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        final badgeColor = order['badgeColor'] as Color;
        final badgeBg = order['badgeBg'] as Color;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            boxShadow: const [
              BoxShadow(
                color: Color(0x06000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              alignment: Alignment.center,
              child: Text(order['icon'] as String, style: const TextStyle(fontSize: 22)),
            ),
            title: Text(
              order['product'] as String,
              style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0F172A), fontSize: 14),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 3),
                Text(
                  loc.buyerLabel(order['buyer'] as String),
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                ),
                const SizedBox(height: 3),
                Text(
                  '${order['id']} • ${order['date']}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  order['price'] as String,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    order['statusLabel'] as String,
                    style: TextStyle(
                      color: badgeColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ],
            ),
            onTap: () {
              final cleanId = (order['id'] as String).replaceAll('#', '');
              context.push('/seller/orders/detail/$cleanId');
            },
          ),
        );
      },
    );
  }
}
