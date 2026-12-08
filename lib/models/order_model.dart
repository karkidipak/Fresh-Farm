import 'cart_model.dart';

class OrderModel {
  final String id;
  final String orderNumber;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String farmId;
  final String farmName;
  final List<CartItemModel> items;
  final double totalAmount;
  final double shippingFee;
  final String status; // Pending, Confirmed, Preparing, Ready for Pickup, Shipped, In Transit, Delivered, Cancelled, Refund Requested, Refunded
  final String deliveryType; // Farm Pickup, Local Delivery, Nationwide Shipping
  final String deliveryAddress;
  final String? trackingNumber;
  final String? carrier;
  final String paymentMethod;
  final bool isPaid;
  final DateTime createdAt;
  final DateTime? estimatedDelivery;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.farmId,
    required this.farmName,
    required this.items,
    required this.totalAmount,
    required this.shippingFee,
    required this.status,
    required this.deliveryType,
    required this.deliveryAddress,
    this.trackingNumber,
    this.carrier,
    required this.paymentMethod,
    this.isPaid = true,
    required this.createdAt,
    this.estimatedDelivery,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    var rawItems = json['items'] as List? ?? [];
    List<CartItemModel> itemList = rawItems.map((item) => CartItemModel.fromJson(item)).toList();

    return OrderModel(
      id: json['id'] ?? '',
      orderNumber: json['order_number'] ?? json['orderNumber'] ?? '',
      customerId: json['customer_id'] ?? json['customerId'] ?? '',
      customerName: json['customer_name'] ?? json['customerName'] ?? 'Customer',
      customerPhone: json['customer_phone'] ?? json['customerPhone'] ?? '',
      farmId: json['farm_id'] ?? json['farmId'] ?? '',
      farmName: json['farm_name'] ?? json['farmName'] ?? 'Farm',
      items: itemList,
      totalAmount: (json['total_amount'] ?? json['totalAmount'] ?? 0.0).toDouble(),
      shippingFee: (json['shipping_fee'] ?? json['shippingFee'] ?? 0.0).toDouble(),
      status: json['status'] ?? 'Pending',
      deliveryType: json['delivery_type'] ?? json['deliveryType'] ?? 'Local Delivery',
      deliveryAddress: json['delivery_address'] ?? json['deliveryAddress'] ?? '',
      trackingNumber: json['tracking_number'] ?? json['trackingNumber'],
      carrier: json['carrier'],
      paymentMethod: json['payment_method'] ?? json['paymentMethod'] ?? 'Credit Card',
      isPaid: json['is_paid'] ?? json['isPaid'] ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      estimatedDelivery: json['estimated_delivery'] != null
          ? DateTime.parse(json['estimated_delivery'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'customer_id': customerId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'farm_id': farmId,
      'farm_name': farmName,
      'items': items.map((i) => i.toJson()).toList(),
      'total_amount': totalAmount,
      'shipping_fee': shippingFee,
      'status': status,
      'delivery_type': deliveryType,
      'delivery_address': deliveryAddress,
      'tracking_number': trackingNumber,
      'carrier': carrier,
      'payment_method': paymentMethod,
      'is_paid': isPaid,
      'created_at': createdAt.toIso8601String(),
      'estimated_delivery': estimatedDelivery?.toIso8601String(),
    };
  }

  OrderModel copyWith({
    String? status,
    String? trackingNumber,
    String? carrier,
    DateTime? estimatedDelivery,
  }) {
    return OrderModel(
      id: id,
      orderNumber: orderNumber,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      farmId: farmId,
      farmName: farmName,
      items: items,
      totalAmount: totalAmount,
      shippingFee: shippingFee,
      status: status ?? this.status,
      deliveryType: deliveryType,
      deliveryAddress: deliveryAddress,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      carrier: carrier ?? this.carrier,
      paymentMethod: paymentMethod,
      isPaid: isPaid,
      createdAt: createdAt,
      estimatedDelivery: estimatedDelivery ?? this.estimatedDelivery,
    );
  }
}
