import 'package:flutter/foundation.dart';
import '../core/services/supabase_service.dart';
import '../models/product_model.dart';
import 'mock_data.dart';

class ProductRepository {
  final List<ProductModel> _localProducts = List.from(MockData.products);
  bool _hasSeeded = false;

  bool _isUuid(String str) {
    return RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(str);
  }

  Future<void> _seedInitialDataIfNeeded() async {
    if (_hasSeeded || !SupabaseService.isInitialized) return;
    _hasSeeded = true;
    try {
      final existingProducts = await SupabaseService.client.from('products').select('id').limit(1);
      if ((existingProducts as List).isNotEmpty) return;

      debugPrint('Seeding initial farms and products into Supabase...');

      final currentUser = SupabaseService.client.auth.currentUser;
      String farmerProfileId;
      if (currentUser != null) {
        farmerProfileId = currentUser.id;
      } else {
        final existingProfiles = await SupabaseService.client.from('profiles').select('id').limit(1);
        if ((existingProfiles as List).isNotEmpty) {
          farmerProfileId = existingProfiles.first['id'];
        } else {
          farmerProfileId = '00000000-0000-0000-0000-000000000001';
          try {
            await SupabaseService.client.from('profiles').insert({
              'id': farmerProfileId,
              'email': 'farmer@freshfarm.com',
              'full_name': 'John Appleseed (Farmer)',
              'role': 'farmer',
            });
          } catch (_) {}
        }
      }

      // Check or insert default Farm
      String farmUuid;
      final existingFarm = await SupabaseService.client.from('farms').select('id').limit(1).maybeSingle();
      if (existingFarm != null) {
        farmUuid = existingFarm['id'];
      } else {
        final farmRes = await SupabaseService.client.from('farms').insert({
          'farmer_id': farmerProfileId,
          'name': 'Valley Organic Greens Farm (한빛 유기농 농장)',
          'farmer_name': 'John Appleseed (김정민)',
          'description': 'Family-owned certified organic farm specializing in fresh leafy greens, tomatoes, root vegetables, and herbs.',
          'address': 'Seoul, Gangnam-gu, Yangjae-dong 104',
          'phone': '010-3928-1829',
        }).select('id').single();
        farmUuid = farmRes['id'];
      }

      for (final p in MockData.products) {
        final payload = {
          'farm_id': farmUuid,
          'farm_name': p.farmName,
          'name': p.name,
          'description': p.description,
          'category': p.category,
          'price': p.price,
          'available_quantity': p.availableQuantity,
          'unit': p.unit,
          'images': p.images,
          'harvest_date': (p.harvestDate ?? DateTime.now()).toIso8601String(),
          'storage_instructions': p.storageInstructions,
          'is_organic': p.isOrganic,
          'is_pickup_available': p.isPickupAvailable,
          'is_shipping_eligible': p.isShippingEligible,
          'is_available': p.isAvailable,
        };
        await SupabaseService.client.from('products').insert(payload);
      }
      debugPrint('Successfully seeded farms and products into Supabase database!');
    } catch (e) {
      debugPrint('Error seeding Supabase data: $e');
    }
  }

  Future<List<ProductModel>> getProducts({
    String? category,
    String? searchQuery,
    double? maxPrice,
    String? sortBy, // price_asc, price_desc, popularity
    bool? organicOnly,
    bool? pickupOnly,
  }) async {
    try {
      if (SupabaseService.isInitialized) {
        await _seedInitialDataIfNeeded();

        var query = SupabaseService.client.from('products').select();
        if (category != null && category.isNotEmpty && category != 'All') {
          query = query.eq('category', category);
        }
        if (organicOnly == true) {
          query = query.eq('is_organic', true);
        }
        final response = await query;
        List<ProductModel> remoteProducts = (response as List).map((json) => ProductModel.fromJson(json)).toList();

        if (remoteProducts.isNotEmpty) {
          _localProducts.clear();
          _localProducts.addAll(remoteProducts);
          return _applyFilters(remoteProducts, searchQuery, maxPrice, sortBy);
        }
      }
    } catch (e) {
      debugPrint('Error fetching products from Supabase: $e');
    }

    // Fallback to local products
    List<ProductModel> result = List.from(_localProducts);
    if (category != null && category.isNotEmpty && category != 'All') {
      result = result.where((p) => p.category.toLowerCase() == category.toLowerCase()).toList();
    }
    if (organicOnly == true) {
      result = result.where((p) => p.isOrganic).toList();
    }
    if (pickupOnly == true) {
      result = result.where((p) => p.isPickupAvailable).toList();
    }
    return _applyFilters(result, searchQuery, maxPrice, sortBy);
  }

  Future<List<ProductModel>> getFarmerProducts(String farmId) async {
    try {
      if (SupabaseService.isInitialized && _isUuid(farmId)) {
        final response = await SupabaseService.client
            .from('products')
            .select()
            .eq('farm_id', farmId)
            .order('created_at', ascending: false);

        return (response as List).map((json) => ProductModel.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching farmer products: $e');
    }
    return _localProducts.where((p) => p.farmId == farmId).toList();
  }

  List<ProductModel> _applyFilters(List<ProductModel> products, String? searchQuery, double? maxPrice, String? sortBy) {
    var result = List<ProductModel>.from(products);
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      result = result.where((p) => p.name.toLowerCase().contains(q) || p.description.toLowerCase().contains(q)).toList();
    }
    if (maxPrice != null && maxPrice > 0) {
      result = result.where((p) => p.price <= maxPrice).toList();
    }

    if (sortBy == 'price_asc') {
      result.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortBy == 'price_desc') {
      result.sort((a, b) => b.price.compareTo(a.price));
    } else if (sortBy == 'popularity') {
      result.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    }
    return result;
  }

  Future<ProductModel?> getProductById(String id) async {
    try {
      if (SupabaseService.isInitialized && _isUuid(id)) {
        final response = await SupabaseService.client.from('products').select().eq('id', id).single();
        return ProductModel.fromJson(response);
      }
    } catch (e) {
      debugPrint('Error fetching product details: $e');
    }
    try {
      return _localProducts.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<ProductModel> addProduct(ProductModel product) async {
    if (SupabaseService.isInitialized) {
      try {
        await _seedInitialDataIfNeeded();
        String targetFarmId = product.farmId;

        // Resolve valid UUID for farm_id if farmId is non-UUID
        if (!_isUuid(targetFarmId)) {
          final currentUser = SupabaseService.client.auth.currentUser;
          if (currentUser != null) {
            final existingFarm = await SupabaseService.client
                .from('farms')
                .select('id')
                .eq('farmer_id', currentUser.id)
                .maybeSingle();

            if (existingFarm != null) {
              targetFarmId = existingFarm['id'];
            } else {
              // Create Farm in Supabase for current user
              final farmInsert = await SupabaseService.client.from('farms').insert({
                'farmer_id': currentUser.id,
                'name': product.farmName.isNotEmpty ? product.farmName : 'Valley Organic Greens Farm',
                'farmer_name': currentUser.userMetadata?['full_name'] ?? 'John Appleseed',
                'description': 'Fresh local organic farm produce',
                'address': 'Seoul, Gangnam-gu',
                'phone': '010-3928-1829',
              }).select('id').single();
              targetFarmId = farmInsert['id'];
            }
          } else {
            // Fetch any existing farm in Supabase database
            final anyFarm = await SupabaseService.client.from('farms').select('id').limit(1).maybeSingle();
            if (anyFarm != null) {
              targetFarmId = anyFarm['id'];
            } else {
              // Fallback create farm
              final existingProfile = await SupabaseService.client.from('profiles').select('id').limit(1).maybeSingle();
              final farmInsert = await SupabaseService.client.from('farms').insert({
                'farmer_id': existingProfile != null ? existingProfile['id'] : '00000000-0000-0000-0000-000000000001',
                'name': product.farmName.isNotEmpty ? product.farmName : 'Valley Organic Greens Farm',
                'farmer_name': 'John Appleseed',
                'description': 'Fresh local organic farm produce',
                'address': 'Seoul, Gangnam-gu',
                'phone': '010-3928-1829',
              }).select('id').single();
              targetFarmId = farmInsert['id'];
            }
          }
        }

        final Map<String, dynamic> insertPayload = {
          'farm_id': targetFarmId,
          'farm_name': product.farmName,
          'name': product.name,
          'description': product.description,
          'category': product.category,
          'price': product.price,
          'available_quantity': product.availableQuantity,
          'unit': product.unit,
          'images': product.images,
          'harvest_date': (product.harvestDate ?? DateTime.now()).toIso8601String(),
          'storage_instructions': product.storageInstructions,
          'is_organic': product.isOrganic,
          'is_pickup_available': product.isPickupAvailable,
          'is_shipping_eligible': product.isShippingEligible,
          'is_available': product.isAvailable,
        };

        if (_isUuid(product.id)) {
          insertPayload['id'] = product.id;
        }

        final response = await SupabaseService.client.from('products').insert(insertPayload).select().single();
        final newProd = ProductModel.fromJson(response);
        _localProducts.insert(0, newProd);
        debugPrint('Successfully inserted product into Supabase: ${newProd.id}');
        return newProd;
      } catch (e) {
        debugPrint('Error inserting product into Supabase: $e');
        rethrow;
      }
    }

    _localProducts.insert(0, product);
    return product;
  }

  Future<ProductModel> updateProduct(ProductModel product) async {
    if (SupabaseService.isInitialized && _isUuid(product.id)) {
      try {
        final Map<String, dynamic> updatePayload = {
          'name': product.name,
          'description': product.description,
          'category': product.category,
          'price': product.price,
          'available_quantity': product.availableQuantity,
          'unit': product.unit,
          'images': product.images,
          'storage_instructions': product.storageInstructions,
          'is_organic': product.isOrganic,
          'is_pickup_available': product.isPickupAvailable,
          'is_shipping_eligible': product.isShippingEligible,
          'is_available': product.isAvailable,
        };
        await SupabaseService.client.from('products').update(updatePayload).eq('id', product.id);
      } catch (e) {
        debugPrint('Error updating product in Supabase: $e');
        rethrow;
      }
    }
    final index = _localProducts.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _localProducts[index] = product;
    }
    return product;
  }

  Future<void> deleteProduct(String id) async {
    if (SupabaseService.isInitialized && _isUuid(id)) {
      try {
        await SupabaseService.client.from('products').delete().eq('id', id);
      } catch (e) {
        debugPrint('Error deleting product in Supabase: $e');
      }
    }
    _localProducts.removeWhere((p) => p.id == id);
  }
}
