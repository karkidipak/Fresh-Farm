import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/product_provider.dart';

class InventoryManagementScreen extends ConsumerWidget {
  const InventoryManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory & Stock Alerts'),
      ),
      body: productsAsync.when(
        data: (products) {
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            separatorBuilder: (c, i) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final prod = products[index];
              final isLowStock = prod.availableQuantity < 35;

              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isLowStock ? AppColors.warning.withOpacity(0.2) : AppColors.secondary,
                    child: Icon(
                      isLowStock ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded,
                      color: isLowStock ? AppColors.warning : AppColors.primary,
                    ),
                  ),
                  title: Text(prod.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Available Stock: ${Formatters.formatQuantity(prod.availableQuantity, prod.unit)}'),
                  trailing: isLowStock
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.warning, borderRadius: BorderRadius.circular(8)),
                          child: const Text('LOW STOCK', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        )
                      : null,
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
