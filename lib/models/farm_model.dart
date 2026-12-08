class FarmModel {
  final String id;
  final String farmerId;
  final String name;
  final String farmerName;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  final String phone;
  final double rating;
  final List<String> images;
  final String? logoUrl;
  final bool isVerified;
  final DateTime createdAt;

  FarmModel({
    required this.id,
    required this.farmerId,
    required this.name,
    required this.farmerName,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phone,
    this.rating = 4.8,
    required this.images,
    this.logoUrl,
    this.isVerified = true,
    required this.createdAt,
  });

  factory FarmModel.fromJson(Map<String, dynamic> json) {
    return FarmModel(
      id: json['id'] ?? '',
      farmerId: json['farmer_id'] ?? json['farmerId'] ?? '',
      name: json['name'] ?? 'Local Farm',
      farmerName: json['farmer_name'] ?? json['farmerName'] ?? 'Local Farmer',
      description: json['description'] ?? '',
      address: json['address'] ?? '',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      phone: json['phone'] ?? '',
      rating: (json['rating'] ?? 4.8).toDouble(),
      images: json['images'] != null ? List<String>.from(json['images']) : [],
      logoUrl: json['logo_url'] ?? json['logoUrl'],
      isVerified: json['is_verified'] ?? json['isVerified'] ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmer_id': farmerId,
      'name': name,
      'farmer_name': farmerName,
      'description': description,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'phone': phone,
      'rating': rating,
      'images': images,
      'logo_url': logoUrl,
      'is_verified': isVerified,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
