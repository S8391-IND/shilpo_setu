class OrderModel {
  final String id;
  final String buyerId;
  final String sellerId;
  final String productId;
  final int quantity;
  final double totalPrice;
  final String status;
  final String shippingAddress;
  final String? trackingId;
  final bool isCustomOrder;
  final String? customDescription;
  final double? negotiatedPrice;

  OrderModel({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.productId,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    required this.shippingAddress,
    this.trackingId,
    this.isCustomOrder = false,
    this.customDescription,
    this.negotiatedPrice,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      buyerId: json['buyerId'],
      sellerId: json['sellerId'],
      productId: json['productId'],
      quantity: json['quantity'] ?? 1,
      totalPrice: (json['totalPrice'] ?? 0).toDouble(),
      status: json['status'],
      shippingAddress: json['shippingAddress'],
      trackingId: json['trackingId'],
      isCustomOrder: json['isCustomOrder'] ?? false,
      customDescription: json['customDescription'],
      negotiatedPrice: json['negotiatedPrice'] != null ? (json['negotiatedPrice'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'buyerId': buyerId,
      'sellerId': sellerId,
      'productId': productId,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'status': status,
      'shippingAddress': shippingAddress,
      'trackingId': trackingId,
      'isCustomOrder': isCustomOrder,
      'customDescription': customDescription,
      'negotiatedPrice': negotiatedPrice,
    };
  }
}
