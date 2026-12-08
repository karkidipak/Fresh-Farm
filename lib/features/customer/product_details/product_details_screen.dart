import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/phone_launcher.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/cart_provider.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  double _quantity = 1.0;

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsListProvider);
    final favorites = ref.watch(favoritesProvider);
    final isFav = favorites.contains(widget.productId);

    return Scaffold(
      body: productsAsync.when(
        data: (products) {
          final product = products.firstWhere(
            (p) => p.id == widget.productId,
            orElse: () => products.first,
          );

          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  // App Bar with Image Carousel
                  SliverAppBar(
                    expandedHeight: 300,
                    pinned: true,
                    actions: [
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), shape: BoxShape.circle),
                          child: Icon(
                            isFav ? Icons.favorite_rounded : Icons.favorite_outline,
                            color: isFav ? AppColors.error : AppColors.textDark,
                          ),
                        ),
                        onPressed: () {
                          ref.read(favoritesProvider.notifier).toggleFavorite(product.id);
                        },
                      ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: Image.network(
                        product.images.isNotEmpty ? product.images.first : '',
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(color: AppColors.secondary),
                      ),
                    ),
                  ),

                  // Content Body
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Farm Name & Organic Chip
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              GestureDetector(
                                onTap: () => context.push('/farm-details/${product.farmId}'),
                                child: Row(
                                  children: [
                                    const Icon(Icons.agriculture_rounded, color: AppColors.primary, size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      product.farmName,
                                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    const Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 18),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.phone_rounded, color: AppColors.primary, size: 20),
                                    onPressed: () {
                                      PhoneLauncher.makePhoneCall(context, '010-3928-1829');
                                    },
                                  ),
                                  if (product.isOrganic)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(12)),
                                      child: const Text('ORGANIC', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Product Title
                          Text(
                            product.name,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          ),
                          const SizedBox(height: 8),

                          // Price & Stock
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    Formatters.formatCurrency(product.price),
                                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.primary),
                                  ),
                                  Text(
                                    ' / ${product.unit}',
                                    style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.secondary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'In Stock: ${Formatters.formatQuantity(product.availableQuantity, product.unit)}',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textDark),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Freshness Banner
                          GestureDetector(
                            onTap: () => context.push('/freshness/${product.id}'),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.secondary,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.accent),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.verified_rounded, color: AppColors.primary),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Freshness & Harvest Tracker', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textDark)),
                                        Text('Harvested: ${Formatters.formatDate(product.harvestDate)}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.primary, size: 16),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Description
                          const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                          const SizedBox(height: 6),
                          Text(product.description, style: const TextStyle(fontSize: 14, color: AppColors.textBody, height: 1.5)),
                          const SizedBox(height: 20),

                          // Storage Instructions
                          const Text('Storage Instructions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                            child: Row(
                              children: [
                                const Icon(Icons.ac_unit_rounded, color: AppColors.info),
                                const SizedBox(width: 10),
                                Expanded(child: Text(product.storageInstructions, style: const TextStyle(fontSize: 13, color: AppColors.textBody))),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Quantity Selector
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Select Quantity:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline_rounded, size: 28),
                                    onPressed: () {
                                      if (_quantity > 1) {
                                        setState(() => _quantity -= 1);
                                      }
                                    },
                                  ),
                                  Text(
                                    Formatters.formatQuantity(_quantity, product.unit),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline_rounded, size: 28, color: AppColors.primary),
                                    onPressed: () {
                                      if (_quantity < product.availableQuantity) {
                                        setState(() => _quantity += 1);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Bottom Actions Bar
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -4))],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            final success = ref.read(cartProvider.notifier).addToCart(product, _quantity);
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Added ${product.name} to cart')),
                              );
                            }
                          },
                          child: const Text('Add to Cart'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            ref.read(cartProvider.notifier).addToCart(product, _quantity);
                            context.push('/cart');
                          },
                          child: const Text('Buy Now'),
                        ),
                      ),
                    ],
                  ),
                ),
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
