import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedLanguageProvider = StateProvider<String>((ref) => 'English');
final selectedRoleProvider = StateProvider<String?>((ref) => null);
final onboardingCompleteProvider = StateProvider<bool>((ref) => false);
final authStateProvider = StateProvider<bool>((ref) => false);

final sellerProfileProvider = StateProvider<Map<String, dynamic>>((ref) => {});
final buyerProfileProvider = StateProvider<Map<String, dynamic>>((ref) => {});
