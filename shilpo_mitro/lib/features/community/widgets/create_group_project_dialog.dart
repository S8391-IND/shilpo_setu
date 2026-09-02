import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';
import '../providers/community_provider.dart';
import '../../../models/artisan_team_model.dart';

class CreateGroupProjectDialog extends ConsumerStatefulWidget {
  const CreateGroupProjectDialog({super.key});

  @override
  ConsumerState<CreateGroupProjectDialog> createState() =>
      _CreateGroupProjectDialogState();
}

class _CreateGroupProjectDialogState
    extends ConsumerState<CreateGroupProjectDialog> {
  final _titleController = TextEditingController();
  final _clientController = TextEditingController();
  final _unitsController = TextEditingController();
  final _rateController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedCraft = 'পোড়ামাটি ও মৃৎশিল্প';
  final String _deadline = '২০ দিন পর';

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 650),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    loc.isBengali ? 'নতুন যৌথ প্রজেক্ট শুরু করুন' : 'Start Group Project',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 10),
              Text(
                loc.isBengali ? 'প্রকল্পের শিরোনাম / অর্ডার বিবরণ' : 'Project Title / Bulk Order Name',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: loc.isBengali
                      ? 'যেমন: পুজো মেলা: ১৫০০টি টেরাকোটা প্রদীপ'
                      : 'e.g. Festival: 1,500 Terracotta Lamps',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                loc.isBengali ? 'ক্লায়েন্ট বা ক্রেতার নাম' : 'Client / Buyer Name',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _clientController,
                decoration: InputDecoration(
                  hintText: loc.isBengali ? 'যেমন: বেঙ্গল হস্তশিল্প এম্পোরিয়াম' : 'e.g. State Craft Board',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.isBengali ? 'মোট পরিমাণ (পিস)' : 'Total Units',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _unitsController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '1000',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.isBengali ? 'প্রতি পিস মজুরি (₹)' : 'Rate / Unit (₹)',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _rateController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '120',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                loc.isBengali ? 'হস্তশিল্পের ধরন' : 'Craft Category',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _selectedCraft,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: [
                  'পোড়ামাটি ও মৃৎশিল্প',
                  'তাঁত ও টেক্সটাইল',
                  'ধাতব ঢালাই ও ডোকরা',
                  'কাঠের ভাস্কর্য',
                  'বাটিক ও চামড়া',
                  'নকশী কাঁথা',
                ]
                    .map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13))))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedCraft = v);
                },
              ),
              const SizedBox(height: 14),
              Text(
                loc.isBengali ? 'বিস্তারিত নির্দেশনা' : 'Description & Specifications',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _descController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: loc.isBengali
                      ? 'গুণমান, কাঁচামালের সাশ্রয় ও ডেলিভারির নির্দেশাবলী লিখুন...'
                      : 'Quality standards, raw material pooling notes...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEA580C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    final title = _titleController.text.trim();
                    final units = int.tryParse(_unitsController.text) ?? 500;
                    final rate = int.tryParse(_rateController.text) ?? 100;
                    final client = _clientController.text.trim().isEmpty
                        ? 'সম্মিলিত আর্টিশান বায়ার'
                        : _clientController.text.trim();

                    if (title.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(loc.isBengali ? 'শিরোনাম লিখুন' : 'Enter title')),
                      );
                      return;
                    }

                    final newProj = GroupProject(
                      id: 'proj_${DateTime.now().millisecondsSinceEpoch}',
                      title: title,
                      clientName: client,
                      craftCategory: _selectedCraft,
                      totalUnits: units,
                      claimedUnits: 0,
                      unitPrice: rate,
                      totalValue: units * rate,
                      deadline: _deadline,
                      description: _descController.text.trim().isEmpty
                          ? 'সম্মিলিত কারিগর দল দ্বারা উৎপাদন সম্পন্ন করা হবে।'
                          : _descController.text.trim(),
                      teamName: 'আমার কারিগর সংঘ',
                      requiredArtisans: (units / 200).ceil().clamp(2, 10),
                      joinedArtisans: 1,
                      contributors: const [
                        ProjectArtisanQuota(
                          artisanName: 'আমার ওয়ার্কশপ (উদ্যোক্তা)',
                          location: 'শান্তিপুর',
                          unitsClaimed: 0,
                          payout: 0,
                          status: 'Organizer',
                        ),
                      ],
                    );

                    ref.read(groupProjectsProvider.notifier).addProject(newProj);
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          loc.isBengali
                              ? '🎉 নতুন যৌথ প্রজেক্ট সফলভাবে তৈরি হয়েছে!'
                              : '🎉 Group project created successfully!',
                        ),
                        backgroundColor: const Color(0xFF059669),
                      ),
                    );
                  },
                  child: Text(
                    loc.isBengali ? 'প্রজেক্ট লাইভ প্রকাশ করুন ➔' : 'Publish Group Project ➔',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
