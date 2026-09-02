import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Raw bytes exactly as captured from camera/gallery (JPEG).
final customImageBytesProvider = StateProvider<Uint8List?>((ref) => null);

/// Transparent RGBA PNG of the isolated craft. Null while unprocessed.
final isolatedTransparentBytesProvider = StateProvider<Uint8List?>((ref) => null);

/// True while the compute() isolate is segmenting the subject.
final isCutoutProcessingProvider = StateProvider<bool>((ref) => false);

final rawImageUrlProvider = StateProvider<String?>((ref) => null);
final enhancedImageUrlProvider = StateProvider<String?>((ref) => null);
final selectedCraftTitleProvider = StateProvider<String>((ref) => '');
final selectedCraftCategoryProvider = StateProvider<String>((ref) => '');
final selectedBackdropProvider = StateProvider<String>((ref) => 'white');
