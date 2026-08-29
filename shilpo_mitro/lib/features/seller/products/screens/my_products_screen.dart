import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class MyProductsScreen extends ConsumerWidget {
  const MyProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(
            loc.myProductsTitle,
            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0F172A), fontSize: 18),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: const Color(0xFFEA580C),
            indicatorWeight: 3,
            labelColor: const Color(0xFFEA580C),
            unselectedLabelColor: const Color(0xFF64748B),
            labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            tabs: [
              Tab(text: loc.tabAll),
              Tab(text: loc.tabDraft),
              Tab(text: loc.tabPublished),
              Tab(text: loc.tabSold),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildProductList(context, loc),
            _buildProductList(context, loc, status: 'Draft'),
            _buildProductList(context, loc, status: 'Published'),
            _buildProductList(context, loc, status: 'Sold'),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push('/seller/dashboard/studio'),
          backgroundColor: const Color(0xFFEA580C),
          elevation: 4,
          icon: const Icon(Icons.add_a_photo_rounded, color: Colors.white, size: 20),
          label: Text(
            loc.addNewBtn,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildProductList(BuildContext context, AppLoc loc, {String? status}) {
    final products = [
      {
        'title': loc.productTerracottaVase,
        'price': '₹৪৫০',
        'status': 'Published',
        'statusLabel': loc.tabPublished,
        'views': 120,
        'likes': 45,
        'icon': '🏺',
      },
      {
        'title': loc.productWoodenElephant,
        'price': '₹৮৫০',
        'status': 'Draft',
        'statusLabel': loc.tabDraft,
        'views': 0,
        'likes': 0,
        'icon': '🪵',
      },
      {
        'title': loc.productHandwovenSaree,
        'price': '₹২,৫০০',
        'status': 'Sold',
        'statusLabel': loc.tabSold,
        'views': 340,
        'likes': 89,
        'icon': '🧶',
      },
    ].where((p) => status == null || p['status'] == status).toList();

    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inventory_2_outlined, size: 64, color: Color(0xFFCBD5E1)),
            const SizedBox(height: 14),
            Text(
              loc.noProductsFound,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(seconds: 1));
      },
      color: const Color(0xFFEA580C),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          final badgeStyle = _getStatusBadge(product['status'] as String);

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: InkWell(
              onTap: () {
                context.push('/seller/products/detail/${product['title']}');
              },
              borderRadius: BorderRadius.circular(16),
              child: Row(
                children: [
                  Container(
                    width: 90,
                    height: 95,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.horizontal(left: Radius.circular(16)),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      product['icon'] as String,
                      style: const TextStyle(fontSize: 38),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  product['title'] as String,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: Color(0xFF0F172A),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: badgeStyle['bg'] as Color,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  product['statusLabel'] as String,
                                  style: TextStyle(
                                    color: badgeStyle['text'] as Color,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            product['price'] as String,
                            style: const TextStyle(
                              color: Color(0xFF0F172A),
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.visibility_outlined, size: 14, color: Color(0xFF64748B)),
                              const SizedBox(width: 4),
                              Text('${product['views']}', style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
                              const SizedBox(width: 16),
                              const Icon(Icons.favorite_border_rounded, size: 14, color: Color(0xFFDC2626)),
                              const SizedBox(width: 4),
                              Text('${product['likes']}', style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Map<String, Color> _getStatusBadge(String status) {
    switch (status) {
      case 'Published':
        return {'bg': const Color(0xFFECFDF5), 'text': const Color(0xFF059669)};
      case 'Draft':
        return {'bg': const Color(0xFFFFFBEB), 'text': const Color(0xFFD97706)};
      case 'Sold':
        return {'bg': const Color(0xFFEFF6FF), 'text': const Color(0xFF2563EB)};
      default:
        return {'bg': const Color(0xFFF1F5F9), 'text': const Color(0xFF64748B)};
    }
  }
}
