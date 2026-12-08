import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/phone_launcher.dart';
import '../../../models/order_model.dart';
import '../../../providers/order_provider.dart';

class OrderDetailsScreen extends ConsumerWidget {
  final OrderModel? order;
  final String? orderId;

  const OrderDetailsScreen({super.key, this.order, this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Details')),
        body: const Center(child: Text('Order details unavailable')),
      );
    }

    final o = order!;
    final canCancel = o.status == 'Pending' || o.status == 'Confirmed' || o.status == 'Preparing';

    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${o.orderNumber}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status & Farm Header Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Order Status', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            o.status,
                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Farm: ${o.farmName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 2),
                              Text('Placed on: ${Formatters.formatDateTime(o.createdAt)}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                            ],
                          ),
                        ),

                        // Contact Farmer Directly Button
                        ElevatedButton.icon(
                          icon: const Icon(Icons.phone_rounded, size: 16),
                          label: const Text('Call Farmer', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          onPressed: () {
                            PhoneLauncher.makePhoneCall(context, '010-3928-1829');
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Freshness & Shipment Tracking Timeline
            const Text('Freshness & Delivery Timeline', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildTimelineTile('Recently Harvested Today at 6:00 AM', 'Hand-picked from soil', true, true),
                    _buildTimelineTile('Preparing & Quality Checked', 'Inspected for fresh standard', true, true),
                    _buildTimelineTile('Packed with Eco-Thermal Wrap', 'Sealed for temperature preservation', true, o.status == 'Shipped' || o.status == 'In Transit' || o.status == 'Delivered'),
                    _buildTimelineTile('Shipped & In Transit', o.carrier ?? 'FreshFarm Express Eco-Van', o.status == 'Shipped' || o.status == 'In Transit' || o.status == 'Delivered', o.status == 'Delivered'),
                    _buildTimelineTile('Delivered Fresh', o.deliveryAddress, o.status == 'Delivered', false),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Itemized Produce List
            const Text('Purchased Farm Products', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    ...o.items.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(item.imageUrl, width: 48, height: 48, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: AppColors.secondary, width: 48, height: 48)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.productName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                    Text('${Formatters.formatQuantity(item.quantity, item.unit)} x ${Formatters.formatCurrency(item.unitPrice)}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                                  ],
                                ),
                              ),
                              Text(Formatters.formatCurrency(item.totalPrice), style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                        )),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Amount Paid', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(Formatters.formatCurrency(o.totalAmount), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.primary)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Cancel Order Button
            if (canCancel) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.cancel_outlined, color: Colors.white),
                  label: const Text('Cancel This Order'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                  onPressed: () async {
                    await ref.read(orderRepositoryProvider).cancelOrder(o.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Order #${o.orderNumber} has been cancelled')),
                      );
                      Navigator.pop(context);
                    }
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Issue / Complaint Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.report_problem_outlined, color: AppColors.error),
                label: const Text('Report Issue or Request Refund', style: TextStyle(color: AppColors.error)),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.error)),
                onPressed: () => context.push('/submit-complaint/${o.id}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineTile(String title, String subtitle, bool isCompleted, bool showConnector) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: isCompleted ? AppColors.primary : AppColors.textMuted,
              size: 20,
            ),
            if (showConnector)
              Container(
                width: 2,
                height: 32,
                color: isCompleted ? AppColors.primary : AppColors.border,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal, fontSize: 13, color: isCompleted ? AppColors.textDark : AppColors.textMuted)),
              Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }
}
