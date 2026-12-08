import 'package:flutter/foundation.dart';
import '../core/services/supabase_service.dart';
import '../models/order_model.dart';
import '../models/cart_model.dart';

class OrderRepository {
  final List<OrderModel> _orders = [];

  bool _isUuid(String str) {
    return RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(str);
  }

  Future<List<OrderModel>> getCustomerOrders(String customerId) async {
    try {
      if (SupabaseService.isInitialized) {
        final response = await SupabaseService.client
            .from('orders')
            .select()
            .eq('customer_id', customerId)
            .order('created_at', ascending: false);
        return (response as List).map((json) => OrderModel.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching orders from Supabase: $e');
    }
    return _orders;
  }

  Future<List<OrderModel>> getFarmerOrders(String farmId) async {
    if (farmId.isEmpty) return [];
    try {
      if (SupabaseService.isInitialized) {
        var query = SupabaseService.client.from('orders').select();
        if (_isUuid(farmId)) {
          query = query.eq('farm_id', farmId);
        } else {
          query = query.eq('farm_id', farmId);
        }
        final response = await query.order('created_at', ascending: false);
        return (response as List).map((json) => OrderModel.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching farmer orders: $e');
    }
    return _orders.where((o) => o.farmId == farmId).toList();
  }

  Future<OrderModel> createOrder({
    required String customerId,
    required String customerName,
    required String customerPhone,
    required String deliveryAddress,
    required String deliveryType,
    required String paymentMethod,
    required List<CartItemModel> items,
    required double totalAmount,
    required double shippingFee,
  }) async {
    final orderNumber = 'FF-${(100000 + DateTime.now().millisecondsSinceEpoch % 899999)}';
    final farmId = items.isNotEmpty ? items.first.farmId : 'farm-1';
    final farmName = items.isNotEmpty ? items.first.farmName : 'Local Farm';

    final newOrder = OrderModel(
      id: 'ord-${DateTime.now().millisecondsSinceEpoch}',
      orderNumber: orderNumber,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      farmId: farmId,
      farmName: farmName,
      items: items,
      totalAmount: totalAmount,
      shippingFee: shippingFee,
      status: 'Confirmed',
      deliveryType: deliveryType,
      deliveryAddress: deliveryAddress,
      paymentMethod: paymentMethod,
      isPaid: true,
      createdAt: DateTime.now(),
      estimatedDelivery: DateTime.now().add(const Duration(days: 2)),
    );

    if (SupabaseService.isInitialized) {
      try {
        String targetFarmId = farmId;
        if (!_isUuid(targetFarmId)) {
          final anyFarm = await SupabaseService.client.from('farms').select('id').limit(1).maybeSingle();
          if (anyFarm != null) {
            targetFarmId = anyFarm['id'];
          }
        }

        String targetCustomerId = customerId;
        if (!_isUuid(targetCustomerId)) {
          final currentUser = SupabaseService.client.auth.currentUser;
          if (currentUser != null) {
            targetCustomerId = currentUser.id;
          } else {
            final anyProfile = await SupabaseService.client.from('profiles').select('id').limit(1).maybeSingle();
            if (anyProfile != null) {
              targetCustomerId = anyProfile['id'];
            }
          }
        }

        if (_isUuid(targetFarmId) && _isUuid(targetCustomerId)) {
          final orderPayload = {
            'order_number': orderNumber,
            'customer_id': targetCustomerId,
            'customer_name': customerName,
            'customer_phone': customerPhone,
            'farm_id': targetFarmId,
            'farm_name': farmName,
            'total_amount': totalAmount,
            'shipping_fee': shippingFee,
            'status': 'Confirmed',
            'delivery_type': deliveryType,
            'delivery_address': deliveryAddress,
            'payment_method': paymentMethod,
            'is_paid': true,
          };
          final insertedOrder = await SupabaseService.client.from('orders').insert(orderPayload).select().single();
          debugPrint('Successfully inserted order into Supabase: ${insertedOrder['id']}');
        }
      } catch (e) {
        debugPrint('Supabase insert order error: $e');
      }
    }

    _orders.insert(0, newOrder);
    return newOrder;
  }

  Future<OrderModel> cancelOrder(String orderId) async {
    return updateOrderStatus(orderId, 'Cancelled');
  }

  Future<OrderModel> updateOrderStatus(String orderId, String status, {String? trackingNumber, String? carrier}) async {
    if (SupabaseService.isInitialized) {
      try {
        final Map<String, dynamic> updatePayload = {
          'status': status,
        };
        if (trackingNumber != null && trackingNumber.isNotEmpty) {
          updatePayload['tracking_number'] = trackingNumber;
        }
        if (carrier != null && carrier.isNotEmpty) {
          updatePayload['carrier'] = carrier;
        }

        await SupabaseService.client.from('orders').update(updatePayload).eq('id', orderId);
        debugPrint('Successfully updated order status in Supabase for $orderId to $status');
      } catch (e) {
        debugPrint('Supabase update status error: $e');
      }
    }

    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      final updated = _orders[index].copyWith(
        status: status,
        trackingNumber: trackingNumber,
        carrier: carrier,
      );
      _orders[index] = updated;
      return updated;
    }

    return OrderModel(
      id: orderId,
      orderNumber: 'FF-ORDER',
      customerId: 'cust-1',
      customerName: 'Customer',
      customerPhone: '010-0000-0000',
      farmId: 'farm-1',
      farmName: 'Farm',
      items: [],
      totalAmount: 0,
      shippingFee: 0,
      status: status,
      deliveryType: 'Local Delivery',
      deliveryAddress: '',
      paymentMethod: 'Credit Card',
      createdAt: DateTime.now(),
    );
  }
}
