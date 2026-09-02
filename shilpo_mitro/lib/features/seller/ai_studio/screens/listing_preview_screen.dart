import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/services/voice_assistant_service.dart';
import 'package:shilpo_mitro/core/widgets/voice_assistant_companion.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';
import '../providers/image_processing_provider.dart';

class ListingPreviewScreen extends ConsumerStatefulWidget {
  const ListingPreviewScreen({super.key});

  @override
  ConsumerState<ListingPreviewScreen> createState() => _ListingPreviewScreenState();
}

class _ListingPreviewScreenState extends ConsumerState<ListingPreviewScreen> {
  bool _sendToGem = true;
  bool _sendToOndc = true;
  bool _sendToHotels = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final selectedLanguage = ref.read(selectedLanguageProvider);
      final loc = AppLoc(selectedLanguage);
      final msg = ref.read(voiceAssistantProvider.notifier).getListingPreviewGuidance(loc);
      ref.read(voiceAssistantProvider.notifier).speak(message: msg);
    });
  }

  void _readFullListingAloud(AppLoc loc) {
    final textToSpeak = loc.s_readFullListingText;
    ref.read(voiceAssistantProvider.notifier).speak(message: textToSpeak, durationSeconds: 8);
  }

  void _showB2bPitchDialog(BuildContext context, AppLoc loc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.send_rounded, color: Color(0xFF2563EB), size: 22),
            const SizedBox(width: 8),
            Text(
              loc.isBengali ? 'বিটুবি ক্যাটালগ পাঠানো হচ্ছে' : 'Dispatching B2B Pitch',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.isBengali
                  ? 'আপনার পণ্যের ছবি, জিআই সার্টিফিকেট ও পাইকারি দর তালিকা নিম্নলিখিত বিটুবি ক্রেতাদের পাঠানো হচ্ছে:'
                  : 'Your product photos, GI certification and wholesale rate card are being pitched to:',
              style: const TextStyle(fontSize: 12.5, color: Color(0xFF475569), height: 1.4),
            ),
            const SizedBox(height: 12),
            _buildPitchPartner('🏛️ সরকারি GeM পোর্টাল (Govt Procurement)', true),
            _buildPitchPartner('🌐 ওএনডিসি বিটুবি নেটওয়ার্ক (ONDC B2B)', true),
            _buildPitchPartner('🏨 তাজ ও আইটিসি হেরিটেজ হোটেলস (Taj & ITC)', true),
            _buildPitchPartner('🌿 ট্রাইফেড / ট্রাইবস ইন্ডিয়া (TRIFED)', true),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(loc.b2bPitchSuccessMsg),
                  backgroundColor: const Color(0xFF059669),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              loc.isBengali ? 'নিশ্চিত করুন' : 'Confirm Dispatch',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPitchPartner(String name, bool active) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: Color(0xFF059669), size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);
    final previewGuidance = ref.read(voiceAssistantProvider.notifier).getListingPreviewGuidance(loc);
    final craftTitle = ref.watch(selectedCraftTitleProvider);
    final craftCategory = ref.watch(selectedCraftCategoryProvider);
    final enhancedUrl = ref.watch(enhancedImageUrlProvider);
    final customBytes = ref.watch(customImageBytesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          loc.listingPreviewTitle,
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
              customMessage: previewGuidance,
              autoPlay: false,
            ),

            // Product Listing Preview Card
            Container(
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
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 210,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      image: customBytes != null
                          ? DecorationImage(
                              image: MemoryImage(customBytes),
                              fit: BoxFit.cover,
                            )
                          : DecorationImage(
                              image: NetworkImage(enhancedUrl),
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title Header
                        Text(
                          loc.listingTitleLabel,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFEA580C)),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          craftTitle.isNotEmpty ? craftTitle : loc.sampleProductTitle,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 12),

                        // Tags
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _buildChip(craftCategory, const Color(0xFFEA580C), const Color(0xFFFFF7ED)),
                            _buildChip('জিআই সার্টিফাইড', const Color(0xFF2563EB), const Color(0xFFEFF6FF)),
                            _buildChip('১০০% খাঁটি হস্তশিল্প', const Color(0xFF059669), const Color(0xFFECFDF5)),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Description
                        Text(
                          loc.listingDescLabel,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          loc.sampleProductDesc,
                          style: const TextStyle(color: Color(0xFF334155), fontSize: 13.5, height: 1.45),
                        ),
                        const SizedBox(height: 16),

                        // Heritage Context
                        ExpansionTile(
                          title: Text(
                            loc.heritageContextLabel,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF0F172A)),
                          ),
                          initiallyExpanded: true,
                          tilePadding: EdgeInsets.zero,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              child: Text(
                                loc.sampleHeritageHistory,
                                style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // B2B Market Export & Syndication Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3)),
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
                          color: const Color(0xFF2563EB).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.send_and_archive_rounded, color: Color(0xFF60A5FA), size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.sendToB2bMarketplacesTitle,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              loc.sendToB2bMarketplacesSub,
                              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFF334155), height: 18),

                  _buildB2bToggle('🏛️ সরকারি GeM (Govt Bulk Tenders)', _sendToGem, (v) => setState(() => _sendToGem = v)),
                  _buildB2bToggle('🌐 জাতীয় ONDC বিটুবি নেটওয়ার্ক', _sendToOndc, (v) => setState(() => _sendToOndc = v)),
                  _buildB2bToggle('🏨 লাক্সারি হোটেল ও কর্পোরেট গিফটিং', _sendToHotels, (v) => setState(() => _sendToHotels = v)),
                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _showB2bPitchDialog(context, loc),
                      icon: const Icon(Icons.share_rounded, size: 16, color: Color(0xFF60A5FA)),
                      label: Text(
                        loc.directB2bPitchBtn,
                        style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF3B82F6)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // TTS Read Aloud Button
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.record_voice_over_rounded, color: Colors.white, size: 20),
                    label: Text(
                      loc.s_readFullDescriptionBtn,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    onPressed: () => _readFullListingAloud(loc),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Next to Pricing & Final Broadcast
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEA580C),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 3,
                ),
                onPressed: () {
                  context.push('/seller/dashboard/studio/pricing');
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      loc.approveToPricingBtn,
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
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

  Widget _buildB2bToggle(String title, bool val, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          Transform.scale(
            scale: 0.75,
            child: Switch(
              value: val,
              activeThumbColor: const Color(0xFF3B82F6),
              activeTrackColor: const Color(0xFF2563EB).withValues(alpha: 0.3),
              inactiveThumbColor: const Color(0xFF94A3B8),
              inactiveTrackColor: const Color(0xFF334155),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String text, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
