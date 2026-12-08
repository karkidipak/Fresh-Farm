import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/product_provider.dart';

class FreshnessTrackerScreen extends ConsumerWidget {
  final String productId;

  const FreshnessTrackerScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Traceability & Freshness'),
      ),
      body: productsAsync.when(
        data: (products) {
          final product = products.firstWhere((p) => p.id == productId, orElse: () => products.first);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Product Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.accent),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          product.images.isNotEmpty ? product.images.first : '',
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => Container(color: AppColors.primary, width: 64, height: 64),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textDark)),
                            const SizedBox(height: 4),
                            Text('Origin: ${product.farmName}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                const Text('Farm-to-Table Timeline', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                const SizedBox(height: 12),

                _buildStep(
                  step: '1',
                  title: 'Harvested Date',
                  subtitle: Formatters.formatDateTime(product.harvestDate ?? DateTime.now().subtract(const Duration(hours: 12))),
                  description: 'Hand-harvested at peak nutritional richness by local growers.',
                  isDone: true,
                ),
                _buildStep(
                  step: '2',
                  title: 'Quality & Storage Packaging',
                  subtitle: Formatters.formatDate(DateTime.now().subtract(const Duration(hours: 8))),
                  description: 'Sorted and packaged in eco-friendly protective materials.',
                  isDone: true,
                ),
                _buildStep(
                  step: '3',
                  title: 'Dispatched for Local Delivery',
                  subtitle: 'Scheduled for climate-controlled transit',
                  description: product.storageInstructions,
                  isDone: true,
                ),
                const SizedBox(height: 24),

                // Certified Guarantee Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.verified_user_rounded, color: AppColors.primary, size: 36),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('FreshFarm 100% Quality Guarantee', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            SizedBox(height: 2),
                            Text('If your produce arrives damaged or spoiled, submit a complaint within 24 hours for a instant refund.', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildStep({
    required String step,
    required String title,
    required String subtitle,
    required String description,
    required bool isDone,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: isDone ? AppColors.primary : AppColors.border,
            child: Text(step, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: isDone ? FontWeight.bold : FontWeight.normal, fontSize: 15, color: isDone ? AppColors.textDark : AppColors.textMuted)),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
