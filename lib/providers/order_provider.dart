import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) => OrderRepository());

final customerOrdersProvider = FutureProvider.family<List<OrderModel>, String>((ref, customerId) async {
  final repository = ref.watch(orderRepositoryProvider);
  return repository.getCustomerOrders(customerId);
});

final farmerOrdersProvider = FutureProvider.family<List<OrderModel>, String>((ref, farmId) async {
  final repository = ref.watch(orderRepositoryProvider);
  return repository.getFarmerOrders(farmId);
});
