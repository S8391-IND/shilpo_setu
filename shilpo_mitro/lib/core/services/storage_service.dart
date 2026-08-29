import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static const String _productsBox = 'products';
  static const String _userBox = 'user_profile';
  static const String _pendingUploadsBox = 'pending_uploads';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_productsBox);
    await Hive.openBox(_userBox);
    await Hive.openBox(_pendingUploadsBox);
  }

  Future<void> saveProduct(String id, Map<String, dynamic> data) async {
    final box = Hive.box(_productsBox);
    await box.put(id, data);
  }

  Future<List<Map<String, dynamic>>> getProducts() async {
    final box = Hive.box(_productsBox);
    return box.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> saveUserProfile(Map<String, dynamic> data) async {
    final box = Hive.box(_userBox);
    await box.put('profile', data);
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    final box = Hive.box(_userBox);
    final data = box.get('profile');
    if (data != null) {
      return Map<String, dynamic>.from(data);
    }
    return null;
  }

  Future<void> savePendingUpload(String id, Map<String, dynamic> data) async {
    final box = Hive.box(_pendingUploadsBox);
    await box.put(id, data);
  }

  Future<List<Map<String, dynamic>>> getPendingUploads() async {
    final box = Hive.box(_pendingUploadsBox);
    return box.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> clearAll() async {
    await Hive.box(_productsBox).clear();
    await Hive.box(_userBox).clear();
    await Hive.box(_pendingUploadsBox).clear();
  }
}
