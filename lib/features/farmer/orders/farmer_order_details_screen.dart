import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/order_provider.dart';

class FarmerOrderDetailsScreen extends ConsumerStatefulWidget {
  final String orderId;

  const FarmerOrderDetailsScreen({super.key, required this.orderId});

  @override
  ConsumerState<FarmerOrderDetailsScreen> createState() => _FarmerOrderDetailsScreenState();
}

class _FarmerOrderDetailsScreenState extends ConsumerState<FarmerOrderDetailsScreen> {
  final _trackingController = TextEditingController(text: 'TRK-9821034');
  final _carrierController = TextEditingController(text: 'FreshFarm Express Eco-Van');

  @override
  void dispose() {
    _trackingController.dispose();
    _carrierController.dispose();
    super.dispose();
  }

  void _updateStatus(String newStatus) async {
    await ref.read(orderRepositoryProvider).updateOrderStatus(
      widget.orderId,
      newStatus,
      trackingNumber: _trackingController.text.trim(),
      carrier: _carrierController.text.trim(),
    );
    ref.invalidate(farmerOrdersProvider('farm-1'));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Order Status Updated to $newStatus')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(farmerOrdersProvider('farm-1'));

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Customer Order')),
      body: ordersAsync.when(
        data: (orders) {
          final order = orders.firstWhere((o) => o.id == widget.orderId, orElse: () => orders.first);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order #${order.orderNumber}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text('Customer: ${order.customerName} • ${order.customerPhone}', style: const TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 16),

                // Order Status Selector
                const Text('Update Order Fulfillment Status:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildStatusChip(order.status, 'Confirmed'),
                    _buildStatusChip(order.status, 'Preparing'),
                    _buildStatusChip(order.status, 'Ready for Pickup'),
                    _buildStatusChip(order.status, 'Shipped'),
                    _buildStatusChip(order.status, 'In Transit'),
                    _buildStatusChip(order.status, 'Delivered'),
                  ],
                ),
                const SizedBox(height: 24),

                // Carrier & Tracking Info Card
                const Text('Shipment & Carrier Info', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _carrierController,
                          decoration: const InputDecoration(labelText: 'Courier / Carrier Name', prefixIcon: Icon(Icons.local_shipping_outlined)),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _trackingController,
                          decoration: const InputDecoration(labelText: 'Tracking Number', prefixIcon: Icon(Icons.qr_code_rounded)),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => _updateStatus(order.status),
                          child: const Text('Save Tracking Info'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Products Ordered List
                const Text('Ordered Items:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                ...order.items.map((item) => Card(
                      child: ListTile(
                        leading: Image.network(item.imageUrl, width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: AppColors.primary, width: 40, height: 40)),
                        title: Text(item.productName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${Formatters.formatQuantity(item.quantity, item.unit)} x ${Formatters.formatCurrency(item.unitPrice)}'),
                        trailing: Text(Formatters.formatCurrency(item.totalPrice), style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    )),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildStatusChip(String currentStatus, String targetStatus) {
    final isSelected = currentStatus == targetStatus;
    return ChoiceChip(
      label: Text(targetStatus),
      selected: isSelected,
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.textDark, fontWeight: FontWeight.bold),
      onSelected: (val) {
        if (val) _updateStatus(targetStatus);
      },
    );
  }
}
