import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final isRecordingProvider = StateProvider<bool>((ref) => false);
final audioFileProvider = StateProvider<File?>((ref) => null);
final transcriptionProvider = StateProvider<String>((ref) => '');
final selectedLanguageProvider = StateProvider<String>((ref) => 'English');

class GeneratedListing {
  final String title;
  final String description;
  final List<String> tags;
  final double suggestedPrice;

  GeneratedListing({
    required this.title,
    required this.description,
    required this.tags,
    required this.suggestedPrice,
  });
}

class GeneratedListingNotifier extends AsyncNotifier<GeneratedListing?> {
  @override
  Future<GeneratedListing?> build() async {
    return null;
  }

  Future<void> generateListing(String transcription) async {
    state = const AsyncValue.loading();
    
    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));
    
    state = AsyncValue.data(GeneratedListing(
      title: 'Handcrafted Terracotta Vase',
      description: 'A beautiful vase made with natural clay.',
      tags: ['Terracotta', 'Handmade'],
      suggestedPrice: 450.0,
    ));
  }
}

final generatedListingProvider = AsyncNotifierProvider<GeneratedListingNotifier, GeneratedListing?>(() {
  return GeneratedListingNotifier();
});
