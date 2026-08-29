class UserModel {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String role; // seller, buyer, both
  final String languagePref;
  final String? avatarUrl;
  final String? bio;
  
  // Seller specific
  final String? craftType;
  final String? region;
  final String? state;
  final String? govtSchemeId;
  final bool isVerified;
  final String? badge;
  
  // Stats
  final int followerCount;
  final int productCount;
  final double rating;

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.role,
    this.languagePref = 'en',
    this.avatarUrl,
    this.bio,
    this.craftType,
    this.region,
    this.state,
    this.govtSchemeId,
    this.isVerified = false,
    this.badge,
    this.followerCount = 0,
    this.productCount = 0,
    this.rating = 0.0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      role: json['role'],
      languagePref: json['languagePref'] ?? 'en',
      avatarUrl: json['avatarUrl'],
      bio: json['bio'],
      craftType: json['craftType'],
      region: json['region'],
      state: json['state'],
      govtSchemeId: json['govtSchemeId'],
      isVerified: json['isVerified'] ?? false,
      badge: json['badge'],
      followerCount: json['followerCount'] ?? 0,
      productCount: json['productCount'] ?? 0,
      rating: (json['rating'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
      'languagePref': languagePref,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'craftType': craftType,
      'region': region,
      'state': state,
      'govtSchemeId': govtSchemeId,
      'isVerified': isVerified,
      'badge': badge,
      'followerCount': followerCount,
      'productCount': productCount,
      'rating': rating,
    };
  }
}
