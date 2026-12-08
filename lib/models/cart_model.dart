class CartItemModel {
  final String id;
  final String productId;
  final String productName;
  final String farmId;
  final String farmName;
  final double unitPrice;
  final double quantity;
  final String unit;
  final String imageUrl;
  final double availableStock;

  CartItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.farmId,
    required this.farmName,
    required this.unitPrice,
    required this.quantity,
    required this.unit,
    required this.imageUrl,
    required this.availableStock,
  });

  double get totalPrice => unitPrice * quantity;

  CartItemModel copyWith({
    double? quantity,
  }) {
    return CartItemModel(
      id: id,
      productId: productId,
      productName: productName,
      farmId: farmId,
      farmName: farmName,
      unitPrice: unitPrice,
      quantity: quantity ?? this.quantity,
      unit: unit,
      imageUrl: imageUrl,
      availableStock: availableStock,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] ?? '',
      productId: json['product_id'] ?? json['productId'] ?? '',
      productName: json['product_name'] ?? json['productName'] ?? '',
      farmId: json['farm_id'] ?? json['farmId'] ?? '',
      farmName: json['farm_name'] ?? json['farmName'] ?? '',
      unitPrice: (json['unit_price'] ?? json['unitPrice'] ?? 0.0).toDouble(),
      quantity: (json['quantity'] ?? 1.0).toDouble(),
      unit: json['unit'] ?? 'kg',
      imageUrl: json['image_url'] ?? json['imageUrl'] ?? '',
      availableStock: (json['available_stock'] ?? json['availableStock'] ?? 100.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'farm_id': farmId,
      'farm_name': farmName,
      'unit_price': unitPrice,
      'quantity': quantity,
      'unit': unit,
      'image_url': imageUrl,
      'available_stock': availableStock,
    };
  }
}
