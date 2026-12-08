class ComplaintModel {
  final String id;
  final String orderId;
  final String customerId;
  final String farmerId;
  final String productName;
  final String reason;
  final String description;
  final List<String> evidenceImages;
  final String status; // Submitted, Under Review, Approved, Rejected, Resolved
  final String? adminNotes;
  final DateTime createdAt;

  ComplaintModel({
    required this.id,
    required this.orderId,
    required this.customerId,
    required this.farmerId,
    required this.productName,
    required this.reason,
    required this.description,
    required this.evidenceImages,
    required this.status,
    this.adminNotes,
    required this.createdAt,
  });

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    return ComplaintModel(
      id: json['id'] ?? '',
      orderId: json['order_id'] ?? json['orderId'] ?? '',
      customerId: json['customer_id'] ?? json['customerId'] ?? '',
      farmerId: json['farmer_id'] ?? json['farmerId'] ?? '',
      productName: json['product_name'] ?? json['productName'] ?? 'Farm Produce',
      reason: json['reason'] ?? 'Other',
      description: json['description'] ?? '',
      evidenceImages: json['evidence_images'] != null
          ? List<String>.from(json['evidence_images'])
          : [],
      status: json['status'] ?? 'Submitted',
      adminNotes: json['admin_notes'] ?? json['adminNotes'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'customer_id': customerId,
      'farmer_id': farmerId,
      'product_name': productName,
      'reason': reason,
      'description': description,
      'evidence_images': evidenceImages,
      'status': status,
      'admin_notes': adminNotes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
