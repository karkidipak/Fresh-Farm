import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';
import '../repositories/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) => ProductRepository());

class ProductFilterState {
  final String category;
  final String searchQuery;
  final double? maxPrice;
  final String sortBy;
  final bool organicOnly;

  ProductFilterState({
    this.category = 'All',
    this.searchQuery = '',
    this.maxPrice,
    this.sortBy = 'popularity',
    this.organicOnly = false,
  });

  ProductFilterState copyWith({
    String? category,
    String? searchQuery,
    double? maxPrice,
    String? sortBy,
    bool? organicOnly,
  }) {
    return ProductFilterState(
      category: category ?? this.category,
      searchQuery: searchQuery ?? this.searchQuery,
      maxPrice: maxPrice ?? this.maxPrice,
      sortBy: sortBy ?? this.sortBy,
      organicOnly: organicOnly ?? this.organicOnly,
    );
  }
}

final productFilterProvider = StateProvider<ProductFilterState>((ref) => ProductFilterState());

final productsListProvider = FutureProvider<List<ProductModel>>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  final filter = ref.watch(productFilterProvider);

  return repository.getProducts(
    category: filter.category,
    searchQuery: filter.searchQuery,
    maxPrice: filter.maxPrice,
    sortBy: filter.sortBy,
    organicOnly: filter.organicOnly,
  );
});

final farmerProductsProvider = FutureProvider.family<List<ProductModel>, String>((ref, farmId) async {
  final repository = ref.watch(productRepositoryProvider);
  return repository.getFarmerProducts(farmId);
});

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) {
  return FavoritesNotifier();
});

class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier() : super({});

  void toggleFavorite(String productId) {
    if (state.contains(productId)) {
      state = Set.from(state)..remove(productId);
    } else {
      state = Set.from(state)..add(productId);
    }
  }

  bool isFavorite(String productId) => state.contains(productId);
}
