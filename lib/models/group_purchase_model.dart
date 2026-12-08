class GroupPurchaseModel {
  final String id;
  final String title;
  final String productId;
  final String productName;
  final String farmId;
  final String farmName;
  final String imageUrl;
  final double targetQuantity;
  final double currentQuantity;
  final double groupPrice;
  final double originalPrice;
  final String unit;
  final DateTime deadline;
  final String status; // Open, Goal Reached, Completed, Cancelled
  final int participantsCount;

  GroupPurchaseModel({
    required this.id,
    required this.title,
    required this.productId,
    required this.productName,
    required this.farmId,
    required this.farmName,
    required this.imageUrl,
    required this.targetQuantity,
    required this.currentQuantity,
    required this.groupPrice,
    required this.originalPrice,
    required this.unit,
    required this.deadline,
    required this.status,
    required this.participantsCount,
  });

  double get progressPercentage => (currentQuantity / targetQuantity).clamp(0.0, 1.0);

  factory GroupPurchaseModel.fromJson(Map<String, dynamic> json) {
    return GroupPurchaseModel(
      id: json['id'] ?? '',
      title: json['title'] ?? 'Community Harvest Deal',
      productId: json['product_id'] ?? json['productId'] ?? '',
      productName: json['product_name'] ?? json['productName'] ?? 'Farm Produce',
      farmId: json['farm_id'] ?? json['farmId'] ?? '',
      farmName: json['farm_name'] ?? json['farmName'] ?? 'Green Acres',
      imageUrl: json['image_url'] ?? json['imageUrl'] ?? '',
      targetQuantity: (json['target_quantity'] ?? json['targetQuantity'] ?? 100.0).toDouble(),
      currentQuantity: (json['current_quantity'] ?? json['currentQuantity'] ?? 0.0).toDouble(),
      groupPrice: (json['group_price'] ?? json['groupPrice'] ?? 0.0).toDouble(),
      originalPrice: (json['original_price'] ?? json['originalPrice'] ?? 0.0).toDouble(),
      unit: json['unit'] ?? 'kg',
      deadline: json['deadline'] != null
          ? DateTime.parse(json['deadline'])
          : DateTime.now().add(const Duration(days: 3)),
      status: json['status'] ?? 'Open',
      participantsCount: json['participants_count'] ?? json['participantsCount'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'product_id': productId,
      'product_name': productName,
      'farm_id': farmId,
      'farm_name': farmName,
      'image_url': imageUrl,
      'target_quantity': targetQuantity,
      'current_quantity': currentQuantity,
      'group_price': groupPrice,
      'original_price': originalPrice,
      'unit': unit,
      'deadline': deadline.toIso8601String(),
      'status': status,
      'participants_count': participantsCount,
    };
  }
}
