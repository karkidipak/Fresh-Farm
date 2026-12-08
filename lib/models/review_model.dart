class ReviewModel {
  final String id;
  final String productId;
  final String customerId;
  final String customerName;
  final String? customerAvatar;
  final double rating;
  final String comment;
  final List<String> images;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.productId,
    required this.customerId,
    required this.customerName,
    this.customerAvatar,
    required this.rating,
    required this.comment,
    required this.images,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] ?? '',
      productId: json['product_id'] ?? json['productId'] ?? '',
      customerId: json['customer_id'] ?? json['customerId'] ?? '',
      customerName: json['customer_name'] ?? json['customerName'] ?? 'Verified Customer',
      customerAvatar: json['customer_avatar'] ?? json['customerAvatar'],
      rating: (json['rating'] ?? 5.0).toDouble(),
      comment: json['comment'] ?? '',
      images: json['images'] != null ? List<String>.from(json['images']) : [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'customer_id': customerId,
      'customer_name': customerName,
      'customer_avatar': customerAvatar,
      'rating': rating,
      'comment': comment,
      'images': images,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
