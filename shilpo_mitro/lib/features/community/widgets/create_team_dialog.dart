import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shilpo_mitro/core/localization/app_localizations.dart';
import 'package:shilpo_mitro/features/onboarding/providers/onboarding_provider.dart';
import '../providers/community_provider.dart';
import '../../../models/artisan_team_model.dart';

class CreateTeamDialog extends ConsumerStatefulWidget {
  const CreateTeamDialog({super.key});

  @override
  ConsumerState<CreateTeamDialog> createState() => _CreateTeamDialogState();
}

class _CreateTeamDialogState extends ConsumerState<CreateTeamDialog> {
  final _nameController = TextEditingController();
  final _districtController = TextEditingController();
  final _capacityController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedCraft = 'তাঁত ও টেক্সটাইল';

  @override
  Widget build(BuildContext context) {
    final selectedLanguage = ref.watch(selectedLanguageProvider);
    final loc = AppLoc(selectedLanguage);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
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
                    loc.isBengali ? 'নতুন কারিগর দল তৈরি করুন' : 'Create Artisan Team',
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
                loc.isBengali ? 'দলের নাম (Team / Guild Name)' : 'Team / Guild Name',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: loc.isBengali
                      ? 'যেমন: শান্তিপুর নবজাগরণ তাঁতি দল'
                      : 'e.g. Bengal Heritage Weavers Guild',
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
                          loc.isBengali ? 'জেলা / অঞ্চল' : 'District',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _districtController,
                          decoration: InputDecoration(
                            hintText: loc.isBengali ? 'নদিয়া / বাঁকুড়া' : 'Nadia',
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
                          loc.isBengali ? 'মাসিক ক্ষমতা (পিস)' : 'Capacity / Month',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _capacityController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '500',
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
                  'তাঁত ও টেক্সটাইল',
                  'পোড়ামাটি ও মৃৎশিল্প',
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
                loc.isBengali ? 'দলের উদ্দেশ্য ও দক্ষতা' : 'Team Vision & Skills',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _descController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: loc.isBengali
                      ? 'দলের বিশেষ কারুকাজ এবং যৌথ উৎপাদন ক্ষমতা সম্পর্কে লিখুন...'
                      : 'Describe your collective specialties, tools, and expertise...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    final name = _nameController.text.trim();
                    final district = _districtController.text.trim().isEmpty
                        ? 'শান্তিপুর'
                        : _districtController.text.trim();
                    final cap = int.tryParse(_capacityController.text) ?? 500;

                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(loc.isBengali ? 'দলের নাম লিখুন' : 'Enter team name')),
                      );
                      return;
                    }

                    final newTeam = ArtisanTeam(
                      id: 'team_${DateTime.now().millisecondsSinceEpoch}',
                      name: name,
                      craftType: _selectedCraft,
                      district: district,
                      state: 'পশ্চিমবঙ্গ',
                      leaderName: 'রামেশ্বরী দেবী (আমি)',
                      memberCount: 1,
                      monthlyCapacity: cap,
                      activeProjectsCount: 0,
                      rating: 5.0,
                      description: _descController.text.trim().isEmpty
                          ? 'যৌথ উৎপাদন ও সহযোগিতার লক্ষ্যে গঠিত নতুন কারিগর দল।'
                          : _descController.text.trim(),
                      skills: const ['গুণগত বুনন', 'যৌথ উৎপাদন', 'সময়ানুবর্তিতা'],
                      avatarEmoji: '👥',
                    );

                    ref.read(artisanTeamsProvider.notifier).createTeam(newTeam);
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          loc.isBengali
                              ? '🎉 নতুন কারিগর দল সফলভাবে গঠিত হয়েছে!'
                              : '🎉 Artisan team created successfully!',
                        ),
                        backgroundColor: const Color(0xFF059669),
                      ),
                    );
                  },
                  child: Text(
                    loc.isBengali ? 'দল গঠন সম্পন্ন করুন ➔' : 'Register Team ➔',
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
