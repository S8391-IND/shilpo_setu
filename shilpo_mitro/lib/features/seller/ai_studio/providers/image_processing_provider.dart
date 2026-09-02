import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedCraftTitleProvider =
    StateProvider<String>((ref) => 'বিষ্ণুপুরি টেরাকোটা ফুলদানি');
final selectedCraftCategoryProvider =
    StateProvider<String>((ref) => 'পোড়ামাটি ও মৃৎশিল্প');
final rawImageUrlProvider = StateProvider<String>((ref) =>
    'https://images.unsplash.com/photo-1610030469983-98e550d6193c?auto=format&fit=crop&w=800&q=80');
final enhancedImageUrlProvider = StateProvider<String>((ref) =>
    'https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?auto=format&fit=crop&w=800&q=80');
final customImageBytesProvider =
    StateProvider<Uint8List?>((ref) => null);
final isolatedTransparentBytesProvider =
    StateProvider<Uint8List?>((ref) => null);

final selectedBackgroundProvider = StateProvider<String>((ref) => 'white');
final isProcessingProvider = StateProvider<bool>((ref) => false);
