import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final rawImageProvider = StateProvider<File?>((ref) => null);
final selectedBackgroundProvider = StateProvider<String>((ref) => 'White');
final isProcessingProvider = StateProvider<bool>((ref) => false);

class ProcessedImageNotifier extends AsyncNotifier<File?> {
  @override
  Future<File?> build() async {
    return null;
  }

  Future<void> processImage(File rawImage, String background) async {
    state = const AsyncValue.loading();
    ref.read(isProcessingProvider.notifier).state = true;
    
    // Simulate API call
    await Future.delayed(const Duration(seconds: 3));
    
    // Mock result (would normally return new File)
    state = AsyncValue.data(rawImage);
    ref.read(isProcessingProvider.notifier).state = false;
  }
}

final processedImageProvider = AsyncNotifierProvider<ProcessedImageNotifier, File?>(() {
  return ProcessedImageNotifier();
});
