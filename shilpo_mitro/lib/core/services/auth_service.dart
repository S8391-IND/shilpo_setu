import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _roleKey = 'user_role';
  static const String _phoneKey = 'saved_phone';
  static const String _rememberMeKey = 'remember_me';
  static const String _userNameKey = 'user_name';
  static const String _isVerifiedKey = 'is_verified';

  // Mobile Number + OTP Login
  Future<bool> loginWithOtp({
    required String phone,
    required String otp,
    required String role,
    bool rememberMe = true,
    String? userName,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // Verify Demo OTP (or any 6 digit)
    if (otp.length == 6) {
      final token = 'token_${phone}_${DateTime.now().millisecondsSinceEpoch}';

      await prefs.setString(_tokenKey, token);
      await prefs.setString(_roleKey, role);
      await prefs.setString(_phoneKey, phone);
      await prefs.setBool(_rememberMeKey, rememberMe);
      if (userName != null) {
        await prefs.setString(_userNameKey, userName);
      }
      await prefs.setBool(_isVerifiedKey, true);
      return true;
    }
    return false;
  }

  // Register New User (Sign Up)
  Future<bool> registerWithOtp({
    required String phone,
    required String otp,
    required String role,
    required String name,
    bool rememberMe = true,
  }) async {
    return loginWithOtp(
      phone: phone,
      otp: otp,
      role: role,
      rememberMe: rememberMe,
      userName: name,
    );
  }

  // Check if session is remembered across restarts
  Future<bool> isRemembered() async {
    final prefs = await SharedPreferences.getInstance();
    final remember = prefs.getBool(_rememberMeKey) ?? false;
    final token = prefs.getString(_tokenKey);
    return remember && (token != null && token.isNotEmpty);
  }

  // Get Saved Phone Number for Auto-Fill
  Future<String?> getSavedPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_phoneKey);
  }

  // Get Saved User Name
  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  // Check Auth State
  Future<bool> isAuthenticated() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    return token != null && token.isNotEmpty;
  }

  // Get User Role
  Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

  // Logout & Clear Session
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPhone = prefs.getString(_phoneKey);
    await prefs.clear();
    // Preserve phone for convenience if user logged out
    if (savedPhone != null) {
      await prefs.setString(_phoneKey, savedPhone);
    }
  }

  // Legacy compatibility methods
  Future<bool> login(String phone, String otp) async {
    return loginWithOtp(phone: phone, otp: otp, role: 'seller');
  }

  Future<bool> register(Map<String, dynamic> data) async {
    return true;
  }

  Future<void> saveUserRole(String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_roleKey, role);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }
}
