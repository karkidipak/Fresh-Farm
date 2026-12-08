class HarvestScheduleModel {
  final String id;
  final String farmId;
  final String productName;
  final double expectedQuantity;
  final String unit;
  final DateTime harvestDate;
  final String status; // Planned, Growing, Ready for Harvest, Harvested, Sold Out
  final String notes;
  final DateTime createdAt;

  HarvestScheduleModel({
    required this.id,
    required this.farmId,
    required this.productName,
    required this.expectedQuantity,
    required this.unit,
    required this.harvestDate,
    required this.status,
    required this.notes,
    required this.createdAt,
  });

  factory HarvestScheduleModel.fromJson(Map<String, dynamic> json) {
    return HarvestScheduleModel(
      id: json['id'] ?? '',
      farmId: json['farm_id'] ?? json['farmId'] ?? '',
      productName: json['product_name'] ?? json['productName'] ?? '',
      expectedQuantity: (json['expected_quantity'] ?? json['expectedQuantity'] ?? 0.0).toDouble(),
      unit: json['unit'] ?? 'kg',
      harvestDate: json['harvest_date'] != null
          ? DateTime.parse(json['harvest_date'])
          : DateTime.now().add(const Duration(days: 7)),
      status: json['status'] ?? 'Growing',
      notes: json['notes'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farm_id': farmId,
      'product_name': productName,
      'expected_quantity': expectedQuantity,
      'unit': unit,
      'harvest_date': harvestDate.toIso8601String(),
      'status': status,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
