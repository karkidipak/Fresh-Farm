import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../providers/product_provider.dart';
import '../../../widgets/product_card.dart';
import 'farm_discovery_map_screen.dart';

class ProductDiscoveryScreen extends ConsumerStatefulWidget {
  const ProductDiscoveryScreen({super.key});

  @override
  ConsumerState<ProductDiscoveryScreen> createState() => _ProductDiscoveryScreenState();
}

class _ProductDiscoveryScreenState extends ConsumerState<ProductDiscoveryScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isMapView = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(productFilterProvider);
    final productsAsync = ref.watch(productsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Local Produce'),
        actions: [
          IconButton(
            icon: Icon(_isMapView ? Icons.grid_view_rounded : Icons.map_rounded, color: AppColors.primary),
            onPressed: () {
              setState(() {
                _isMapView = !_isMapView;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      ref.read(productFilterProvider.notifier).state = filter.copyWith(searchQuery: val);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search products or farms...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchController.clear();
                                ref.read(productFilterProvider.notifier).state = filter.copyWith(searchQuery: '');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.tune_rounded, color: AppColors.primary),
                  onPressed: () => _showFilterBottomSheet(context),
                ),
              ],
            ),
          ),

          // Categories Horizontal Selector
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildCategoryPill('All'),
                ...AppConstants.categories.map((c) => _buildCategoryPill(c)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Body View (Grid or Map)
          Expanded(
            child: _isMapView
                ? const FarmDiscoveryMapScreen()
                : productsAsync.when(
                    data: (products) {
                      if (products.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search_off_rounded, size: 64, color: AppColors.textMuted),
                              const SizedBox(height: 16),
                              const Text(
                                'No products found',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Try adjusting your search query or filters',
                                style: TextStyle(color: AppColors.textMuted),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  _searchController.clear();
                                  ref.read(productFilterProvider.notifier).state = ProductFilterState();
                                },
                                child: const Text('Reset Filters'),
                              ),
                            ],
                          ),
                        );
                      }

                      return GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.72,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final prod = products[index];
                          return ProductCard(
                            product: prod,
                            onTap: () => context.push('/product-details/${prod.id}'),
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPill(String name) {
    final currentCat = ref.watch(productFilterProvider).category;
    final isSelected = currentCat == name;

    return GestureDetector(
      onTap: () {
        ref.read(productFilterProvider.notifier).state =
            ref.read(productFilterProvider.notifier).state.copyWith(category: name);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          name,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : AppColors.textDark,
          ),
        ),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final filter = ref.watch(productFilterProvider);

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sort & Filter Products', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  const Text('Sort By', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Popularity'),
                        selected: filter.sortBy == 'popularity',
                        onSelected: (val) {
                          ref.read(productFilterProvider.notifier).state = filter.copyWith(sortBy: 'popularity');
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Price: Low to High'),
                        selected: filter.sortBy == 'price_asc',
                        onSelected: (val) {
                          ref.read(productFilterProvider.notifier).state = filter.copyWith(sortBy: 'price_asc');
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Price: High to Low'),
                        selected: filter.sortBy == 'price_desc',
                        onSelected: (val) {
                          ref.read(productFilterProvider.notifier).state = filter.copyWith(sortBy: 'price_desc');
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  CheckboxListTile(
                    title: const Text('Certified Organic Only'),
                    value: filter.organicOnly,
                    activeColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (val) {
                      ref.read(productFilterProvider.notifier).state = filter.copyWith(organicOnly: val ?? false);
                    },
                  ),

                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Apply Filters'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
