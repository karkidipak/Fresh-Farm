import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/phone_launcher.dart';
import '../../../providers/farm_provider.dart';
import '../../../providers/product_provider.dart';
import '../../../widgets/product_card.dart';

class FarmDetailsScreen extends ConsumerWidget {
  final String farmId;

  const FarmDetailsScreen({super.key, required this.farmId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farmsAsync = ref.watch(farmsListProvider);
    final productsAsync = ref.watch(productsListProvider);

    return Scaffold(
      body: farmsAsync.when(
        data: (farms) {
          final farm = farms.firstWhere((f) => f.id == farmId, orElse: () => farms.first);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(farm.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  background: Image.network(
                    farm.images.isNotEmpty ? farm.images.first : '',
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(color: AppColors.primary),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundImage: farm.logoUrl != null ? NetworkImage(farm.logoUrl!) : null,
                            child: farm.logoUrl == null ? const Icon(Icons.agriculture_rounded, color: AppColors.primary) : null,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(farm.farmerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Text('Phone: ${farm.phone}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                                Row(
                                  children: [
                                    const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                                    Text(' ${farm.rating} Rating', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.phone_rounded, size: 16),
                            label: const Text('Call Farmer', style: TextStyle(fontSize: 12)),
                            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                            onPressed: () {
                              PhoneLauncher.makePhoneCall(context, farm.phone);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(farm.description, style: const TextStyle(fontSize: 14, color: AppColors.textBody, height: 1.4)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, color: AppColors.primary, size: 18),
                          const SizedBox(width: 6),
                          Expanded(child: Text(farm.address, style: const TextStyle(fontSize: 13, color: AppColors.textMuted))),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text('Products From This Farm', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              productsAsync.when(
                data: (products) {
                  final farmProducts = products.where((p) => p.farmId == farm.id).toList();
                  if (farmProducts.isEmpty) {
                    return const SliverToBoxAdapter(child: Center(child: Text('No active products listed')));
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.72,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final prod = farmProducts[index];
                          return ProductCard(
                            product: prod,
                            onTap: () => context.push('/product-details/${prod.id}'),
                          );
                        },
                        childCount: farmProducts.length,
                      ),
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
                error: (e, s) => SliverToBoxAdapter(child: Text('Error: $e')),
              ),
            ],
          );
        },
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, s) => Scaffold(body: Center(child: Text('Error: $e'))),
      ),
    );
  }
}
