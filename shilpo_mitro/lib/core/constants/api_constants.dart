class ApiConstants {
  static const String baseUrl = 'https://api.shilpomitro.com/v1'; // Configurable for dev/prod
  
  static const int connectTimeout = 10000;
  static const int receiveTimeout = 10000;

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyOtp = '/auth/verify-otp';

  // Seller endpoints
  static const String sellerProducts = '/seller/products';
  static const String sellerOrders = '/seller/orders';
  
  // Buyer endpoints
  static const String buyerProducts = '/buyer/products';
  static const String buyerOrders = '/buyer/orders';
  
  // Heritage endpoints
  static const String heritageCrafts = '/heritage/crafts';
  
  // Community endpoints
  static const String communityPosts = '/community/posts';
}
