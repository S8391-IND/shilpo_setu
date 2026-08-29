import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/services/voice_assistant_service.dart';
import 'package:shilpo_mitro/core/widgets/voice_assistant_companion.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class PriceSuggestionScreen extends ConsumerStatefulWidget {
  const PriceSuggestionScreen({super.key});

  @override
  ConsumerState<PriceSuggestionScreen> createState() => _PriceSuggestionScreenState();
}

class _PriceSuggestionScreenState extends ConsumerState<PriceSuggestionScreen> {
  double _finalPrice = 5200;

  // Multi-Channel Syndication Active Toggles
  bool _syncGem = true;
  bool _syncOndc = true;
  bool _syncAmazonKarigar = true;
  bool _syncFlipkartSamarth = true;
  bool _syncTrifed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final selectedLanguage = ref.read(selectedLanguageProvider);
      final loc = AppLoc(selectedLanguage);
      final msg = ref.read(voiceAssistantProvider.notifier).getPriceGuidance(loc);
      ref.read(voiceAssistantProvider.notifier).speak(message: msg);
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);
    final priceGuidance = ref.read(voiceAssistantProvider.notifier).getPriceGuidance(loc);

    final wholesaleTier = (_finalPrice * 0.85).toInt();
    final institutionalTier = (_finalPrice * 0.75).toInt();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          loc.studioStep3,
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 17),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            // Voice Assistant Spoken Companion
            VoiceAssistantCompanion(
              customMessage: priceGuidance,
              autoPlay: false,
            ),

            // Gauge & Fair Price Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x06000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      loc.fairPriceHeading,
                      style: const TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '₹${_finalPrice.toInt()}',
                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Color(0xFF059669)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    loc.fairPriceSub,
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 1-Click Multi-Channel B2B & Govt Marketplace Syndication Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEA580C).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.hub_rounded, color: Color(0xFFF97316), size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.multiChannelSyndicationTitle,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              loc.multiChannelSyndicationSub,
                              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFF334155), height: 20),

                  // Syndication Channels
                  _buildSyndicationRow(loc.channelGem, _syncGem, (val) => setState(() => _syncGem = val)),
                  _buildSyndicationRow(loc.channelOndc, _syncOndc, (val) => setState(() => _syncOndc = val)),
                  _buildSyndicationRow(loc.channelAmazonKarigar, _syncAmazonKarigar, (val) => setState(() => _syncAmazonKarigar = val)),
                  _buildSyndicationRow(loc.channelFlipkartSamarth, _syncFlipkartSamarth, (val) => setState(() => _syncFlipkartSamarth = val)),
                  _buildSyndicationRow(loc.channelTrifed, _syncTrifed, (val) => setState(() => _syncTrifed = val)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Wholesale Tiered Pricing Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.wholesalePricingTierTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 10),
                  _buildTierRow(loc.retailTierLabel, '₹${_finalPrice.toInt()} / pc', const Color(0xFF059669)),
                  _buildTierRow(loc.wholesaleTierLabel, '₹$wholesaleTier / pc', const Color(0xFF2563EB)),
                  _buildTierRow(loc.institutionalTierLabel, '₹$institutionalTier / pc', const Color(0xFF7C3AED)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Cost Breakdown Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.costBreakdownTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: Color(0xFF0F172A)),
                  ),
                  const Divider(color: Color(0xFFF1F5F9), height: 18),
                  _buildRow(loc.materialCostLabel, loc.materialVal),
                  _buildRow(loc.laborCostLabel, loc.laborVal),
                  _buildRow(loc.packagingCostLabel, loc.packagingVal),
                  _buildRow(loc.platformFeeLabel, loc.platformVal, isZero: true),
                  const Divider(color: Color(0xFFF1F5F9), height: 18),
                  _buildRow(loc.netProfitLabel, loc.profitVal, isHighlight: true),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Price Customizer Slider Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.s_setFinalPrice,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF0F172A)),
                      ),
                      Text(
                        '₹${_finalPrice.toInt()}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Color(0xFFEA580C)),
                      ),
                    ],
                  ),
                  Slider(
                    value: _finalPrice,
                    min: 1000,
                    max: 10000,
                    divisions: 90,
                    activeColor: const Color(0xFFEA580C),
                    inactiveColor: const Color(0xFFFED7AA),
                    onChanged: (val) {
                      setState(() {
                        _finalPrice = val;
                      });
                    },
                  ),
                  Text(
                    loc.sliderHelperText,
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Publish Button (Multi-Channel 1-Click)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 3,
                ),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      title: Row(
                        children: [
                          const Text('🎉 ', style: TextStyle(fontSize: 22)),
                          Text(loc.congratsDialogTitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc.congratsDialogBody(_finalPrice.toInt()),
                            style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFA7F3D0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.check_circle_rounded, color: Color(0xFF059669), size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      loc.isBengali ? 'বিটুবি ও সরকারি মার্কেটপ্লেসে লাইভ:' : 'Live on B2B & Govt Channels:',
                                      style: const TextStyle(color: Color(0xFF065F46), fontSize: 12, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  loc.isBengali
                                      ? '• সরকারি GeM পোর্টাল (বাল্ক টেন্ডার প্রস্তুত)\n• ONDC জাতীয় বিটুবি নেটওয়ার্ক\n• Amazon Karigar & Flipkart Samarth\n• জিআই অথেনটিসিটি কিউআর প্রস্তুত ✓'
                                      : '• Govt GeM Portal (Bulk Ready)\n• National ONDC B2B Network\n• Amazon Karigar & Flipkart Samarth\n• GI Authenticity QR Tag Generated ✓',
                                  style: const TextStyle(color: Color(0xFF047857), fontSize: 11.5, height: 1.4),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      actions: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            context.go('/seller/products');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEA580C),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Text(loc.viewProductsBtn, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      loc.publishLiveBtn,
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSyndicationRow(String name, bool isActive, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: isActive,
              activeThumbColor: const Color(0xFF059669),
              activeTrackColor: const Color(0xFF10B981).withValues(alpha: 0.3),
              inactiveThumbColor: const Color(0xFF94A3B8),
              inactiveTrackColor: const Color(0xFF334155),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTierRow(String label, String price, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12.5, color: Color(0xFF475569), fontWeight: FontWeight.w500)),
          Text(price, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isHighlight = false, bool isZero = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w500,
                fontSize: 12.5,
                color: const Color(0xFF475569),
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w600,
              fontSize: 13,
              color: isHighlight
                  ? const Color(0xFF059669)
                  : (isZero ? const Color(0xFF2563EB) : const Color(0xFF0F172A)),
            ),
          ),
        ],
      ),
    );
  }
}
