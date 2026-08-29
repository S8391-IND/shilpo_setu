import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'core/services/storage_service.dart';
// import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await StorageService.init();

  // Initialize Firebase (commented out for now)
  // await Firebase.initializeApp();

  runApp(
    const ProviderScope(
      child: AppWidget(),
    ),
  );
}
