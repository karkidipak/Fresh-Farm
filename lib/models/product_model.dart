class ProductModel {
  final String id;
  final String farmId;
  final String farmName;
  final String name;
  final String description;
  final String category;
  final double price;
  final double availableQuantity;
  final String unit; // kg, gram, piece, box, bundle, etc.
  final List<String> images;
  final DateTime? harvestDate;
  final String storageInstructions;
  final bool isOrganic;
  final bool isPickupAvailable;
  final bool isShippingEligible;
  final bool isAvailable;
  final double rating;
  final int reviewCount;
  final DateTime createdAt;

  ProductModel({
    required this.id,
    required this.farmId,
    required this.farmName,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.availableQuantity,
    required this.unit,
    required this.images,
    this.harvestDate,
    required this.storageInstructions,
    this.isOrganic = false,
    this.isPickupAvailable = true,
    this.isShippingEligible = true,
    this.isAvailable = true,
    this.rating = 4.9,
    this.reviewCount = 12,
    required this.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? '',
      farmId: json['farm_id'] ?? json['farmId'] ?? '',
      farmName: json['farm_name'] ?? json['farmName'] ?? 'Green Acres',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'Vegetables',
      price: (json['price'] ?? 0.0).toDouble(),
      availableQuantity: (json['available_quantity'] ?? json['availableQuantity'] ?? 0.0).toDouble(),
      unit: json['unit'] ?? 'kg',
      images: json['images'] != null ? List<String>.from(json['images']) : [],
      harvestDate: json['harvest_date'] != null
          ? DateTime.parse(json['harvest_date'])
          : null,
      storageInstructions: json['storage_instructions'] ?? json['storageInstructions'] ?? 'Keep in cool dry place',
      isOrganic: json['is_organic'] ?? json['isOrganic'] ?? false,
      isPickupAvailable: json['is_pickup_available'] ?? json['isPickupAvailable'] ?? true,
      isShippingEligible: json['is_shipping_eligible'] ?? json['isShippingEligible'] ?? true,
      isAvailable: json['is_available'] ?? json['isAvailable'] ?? true,
      rating: (json['rating'] ?? 4.9).toDouble(),
      reviewCount: json['review_count'] ?? json['reviewCount'] ?? 12,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farm_id': farmId,
      'farm_name': farmName,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'available_quantity': availableQuantity,
      'unit': unit,
      'images': images,
      'harvest_date': harvestDate?.toIso8601String(),
      'storage_instructions': storageInstructions,
      'is_organic': isOrganic,
      'is_pickup_available': isPickupAvailable,
      'is_shipping_eligible': isShippingEligible,
      'is_available': isAvailable,
      'rating': rating,
      'review_count': reviewCount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  ProductModel copyWith({
    String? name,
    String? description,
    String? category,
    double? price,
    double? availableQuantity,
    String? unit,
    List<String>? images,
    DateTime? harvestDate,
    String? storageInstructions,
    bool? isOrganic,
    bool? isPickupAvailable,
    bool? isShippingEligible,
    bool? isAvailable,
  }) {
    return ProductModel(
      id: id,
      farmId: farmId,
      farmName: farmName,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      availableQuantity: availableQuantity ?? this.availableQuantity,
      unit: unit ?? this.unit,
      images: images ?? this.images,
      harvestDate: harvestDate ?? this.harvestDate,
      storageInstructions: storageInstructions ?? this.storageInstructions,
      isOrganic: isOrganic ?? this.isOrganic,
      isPickupAvailable: isPickupAvailable ?? this.isPickupAvailable,
      isShippingEligible: isShippingEligible ?? this.isShippingEligible,
      isAvailable: isAvailable ?? this.isAvailable,
      rating: rating,
      reviewCount: reviewCount,
      createdAt: createdAt,
    );
  }
}
