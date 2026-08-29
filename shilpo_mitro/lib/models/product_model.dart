class ProductModel {
  final String id;
  final String sellerId;
  final String title;
  final String description;
  final String? descriptionNative;
  final String rawImageUrl;
  final List<String> processedImages;
  
  final List<String> tags;
  final String category;
  final String subcategory;
  final String material;
  final String technique;
  final String originRegion;
  
  final double suggestedPrice;
  final double finalPrice;
  final double costPrice;
  final String currency;
  final int stockQuantity;
  final String status;
  
  final String? heritageStory;
  final int viewsCount;
  final int likesCount;

  ProductModel({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.description,
    this.descriptionNative,
    required this.rawImageUrl,
    required this.processedImages,
    required this.tags,
    required this.category,
    required this.subcategory,
    required this.material,
    required this.technique,
    required this.originRegion,
    required this.suggestedPrice,
    required this.finalPrice,
    required this.costPrice,
    this.currency = 'INR',
    required this.stockQuantity,
    this.status = 'active',
    this.heritageStory,
    this.viewsCount = 0,
    this.likesCount = 0,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      sellerId: json['sellerId'],
      title: json['title'],
      description: json['description'],
      descriptionNative: json['descriptionNative'],
      rawImageUrl: json['rawImageUrl'],
      processedImages: List<String>.from(json['processedImages'] ?? []),
      tags: List<String>.from(json['tags'] ?? []),
      category: json['category'],
      subcategory: json['subcategory'],
      material: json['material'],
      technique: json['technique'],
      originRegion: json['originRegion'],
      suggestedPrice: (json['suggestedPrice'] ?? 0).toDouble(),
      finalPrice: (json['finalPrice'] ?? 0).toDouble(),
      costPrice: (json['costPrice'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'INR',
      stockQuantity: json['stockQuantity'] ?? 0,
      status: json['status'] ?? 'active',
      heritageStory: json['heritageStory'],
      viewsCount: json['viewsCount'] ?? 0,
      likesCount: json['likesCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sellerId': sellerId,
      'title': title,
      'description': description,
      'descriptionNative': descriptionNative,
      'rawImageUrl': rawImageUrl,
      'processedImages': processedImages,
      'tags': tags,
      'category': category,
      'subcategory': subcategory,
      'material': material,
      'technique': technique,
      'originRegion': originRegion,
      'suggestedPrice': suggestedPrice,
      'finalPrice': finalPrice,
      'costPrice': costPrice,
      'currency': currency,
      'stockQuantity': stockQuantity,
      'status': status,
      'heritageStory': heritageStory,
      'viewsCount': viewsCount,
      'likesCount': likesCount,
    };
  }
}
