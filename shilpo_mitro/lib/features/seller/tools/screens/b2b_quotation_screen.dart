import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/core/widgets/voice_assistant_companion.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';

class B2bQuotationScreen extends ConsumerStatefulWidget {
  const B2bQuotationScreen({super.key});

  @override
  ConsumerState<B2bQuotationScreen> createState() => _B2bQuotationScreenState();
}

class _B2bQuotationScreenState extends ConsumerState<B2bQuotationScreen> {
  final TextEditingController _orgController = TextEditingController(text: 'Taj Heritage Hotel, Kolkata');
  int _quantity = 150;
  double _unitPrice = 750;
  final String _selectedCraft = 'টেরাকোটা সাজসজ্জার ফুলদানি (Terracotta Vase)';

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    final totalAmount = _quantity * _unitPrice;
        final artisanDirectProfit = totalAmount * 0.65;

    final guidance = loc.isBengali
        ? 'এটি পাইকারি কোটেশন জেনারেটর। বড় হোটেল বা কর্পোরেট ক্রেতাদের জন্য সরাসরি কাঁচামালের খরচ হিসাব করে আকর্ষণীয় ইনভয়েস তৈরি করুন এবং ১-ক্লিকে হোয়াটসঅ্যাপে পাঠান।'
        : 'This is your B2B Bulk Quotation Generator. Compute raw material costs and create professional proforma invoices for bulk buyers in 1 tap.';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          loc.b2bQuotationTitle,
          style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 16),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 20),
          onPressed: () => context.pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE2E8F0), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Voice Guidance
            VoiceAssistantCompanion(
              customMessage: guidance,
              autoPlay: false,
            ),

            // Buyer / Org Card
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
                    loc.buyerOrgNameLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _orgController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      prefixIcon: const Icon(Icons.business_rounded, color: Color(0xFF2563EB), size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 14),

                  // Quantity Slider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.bulkQuantityLabel,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF0F172A)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$_quantity ${loc.isBengali ? "পিস" : "pcs"}',
                          style: const TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _quantity.toDouble(),
                    min: 20,
                    max: 500,
                    divisions: 48,
                    activeColor: const Color(0xFF2563EB),
                    inactiveColor: const Color(0xFFDBEAFE),
                    onChanged: (val) {
                      setState(() {
                        _quantity = val.toInt();
                        if (_quantity >= 200) {
                          _unitPrice = 650;
                        } else if (_quantity >= 100) {
                          _unitPrice = 750;
                        } else {
                          _unitPrice = 850;
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Quotation Preview Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF2563EB).withValues(alpha: 0.3), width: 1.5),
                boxShadow: const [
                  BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4)),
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
                          const Icon(Icons.receipt_long_rounded, color: Color(0xFF2563EB), size: 22),
                          const SizedBox(width: 6),
                          Text(
                            loc.isBengali ? 'পাইকারি প্রফর্মা ইনভয়েস' : 'B2B Proforma Invoice',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          loc.isBengali ? 'জিআই সার্টিফায়েড ✓' : 'GI Certified ✓',
                          style: const TextStyle(color: Color(0xFF059669), fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0xFFE2E8F0), height: 24),

                  _buildQuoteRow(loc.isBengali ? 'হস্তশিল্প পণ্য' : 'Handicraft Item', _selectedCraft),
                  _buildQuoteRow(loc.isBengali ? 'পাইকারি একক দর' : 'Wholesale Unit Rate', '₹${_unitPrice.toInt()} / pc'),
                  _buildQuoteRow(loc.isBengali ? 'মোট পরিমাণ' : 'Total Quantity', '$_quantity pcs'),
                  _buildQuoteRow(loc.isBengali ? 'প্রস্তাবিত সময়' : 'Production Timeline', loc.isBengali ? '২৫ দিন (হাতে তৈরি)' : '25 Days (Handcrafted)'),
                  const Divider(color: Color(0xFFE2E8F0), height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.isBengali ? 'মোট কোটেশন মূল্য' : 'Total Quotation Value',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF475569)),
                      ),
                      Text(
                        '₹${totalAmount.toInt()}',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: Color(0xFF2563EB)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.isBengali ? 'আপনার নিট মুনাফা (৬৫%)' : 'Artisan Net Margin (65%)',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: Color(0xFF059669)),
                      ),
                      Text(
                        '₹${artisanDirectProfit.toInt()}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF059669)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(loc.isBengali ? 'হোয়াটসঅ্যাপে কোটেশন পাঠানো হয়েছে!' : 'Quotation shared on WhatsApp!'),
                          backgroundColor: const Color(0xFF059669),
                        ),
                      );
                    },
                    icon: const Icon(Icons.share_rounded, color: Colors.white, size: 18),
                    label: Text(loc.shareWhatsappBtn, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(loc.isBengali ? 'পিডিএফ ইনভয়েস ডাউনলোড সম্পন্ন!' : 'PDF Invoice downloaded!'),
                          backgroundColor: const Color(0xFF2563EB),
                        ),
                      );
                    },
                    icon: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFF2563EB), size: 18),
                    label: Text(loc.downloadPdfQuoteBtn, style: const TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w700, fontSize: 12.5)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildQuoteRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
