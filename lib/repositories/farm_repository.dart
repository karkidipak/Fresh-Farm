import 'package:flutter/foundation.dart';
import '../core/services/supabase_service.dart';
import '../models/farm_model.dart';
import 'mock_data.dart';

class FarmRepository {
  final List<FarmModel> _farms = List.from(MockData.farms);

  bool _isUuid(String str) {
    return RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(str);
  }

  Future<List<FarmModel>> getFarms() async {
    try {
      if (SupabaseService.isInitialized) {
        final response = await SupabaseService.client.from('farms').select();
        final List<FarmModel> remote = (response as List).map((json) => FarmModel.fromJson(json)).toList();
        if (remote.isNotEmpty) return remote;
      }
    } catch (e) {
      debugPrint('Error loading farms from Supabase: $e');
    }
    return _farms;
  }

  Future<FarmModel?> getFarmById(String id) async {
    try {
      if (SupabaseService.isInitialized && _isUuid(id)) {
        final response = await SupabaseService.client.from('farms').select().eq('id', id).single();
        return FarmModel.fromJson(response);
      }
    } catch (e) {
      debugPrint('Error loading farm details: $e');
    }
    try {
      return _farms.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<FarmModel?> getFarmerFarm(String farmerId) async {
    if (farmerId.isEmpty) return null;
    try {
      if (SupabaseService.isInitialized && _isUuid(farmerId)) {
        final existing = await SupabaseService.client
            .from('farms')
            .select()
            .eq('farmer_id', farmerId)
            .maybeSingle();

        if (existing != null) {
          return FarmModel.fromJson(existing);
        }

        // Auto-create clean new farm for new farmer in Supabase
        final currentUser = SupabaseService.client.auth.currentUser;
        final farmerName = currentUser?.userMetadata?['full_name'] ?? 'Local Farmer';
        final farmInsert = await SupabaseService.client.from('farms').insert({
          'farmer_id': farmerId,
          'name': "$farmerName's Farm",
          'farmer_name': farmerName,
          'description': 'Fresh local organic farm produce',
          'address': 'Seoul, Korea',
          'phone': '010-0000-0000',
        }).select().single();

        final newFarm = FarmModel.fromJson(farmInsert);
        _updateLocalFarm(newFarm);
        return newFarm;
      }
    } catch (e) {
      debugPrint('Error loading or creating farmer farm: $e');
    }

    try {
      return _farms.firstWhere((f) => f.farmerId == farmerId || f.id == farmerId);
    } catch (_) {
      return null;
    }
  }

  Future<FarmModel> registerOrUpdateFarm(FarmModel farm) async {
    if (SupabaseService.isInitialized) {
      try {
        final currentUser = SupabaseService.client.auth.currentUser;
        String farmerProfileId = farm.farmerId;
        if (!_isUuid(farmerProfileId)) {
          if (currentUser != null) {
            farmerProfileId = currentUser.id;
          } else {
            final anyProfile = await SupabaseService.client.from('profiles').select('id').limit(1).maybeSingle();
            if (anyProfile != null) {
              farmerProfileId = anyProfile['id'];
            }
          }
        }

        if (_isUuid(farmerProfileId)) {
          final farmPayload = {
            'farmer_id': farmerProfileId,
            'name': farm.name,
            'farmer_name': farm.farmerName,
            'description': farm.description,
            'address': farm.address,
            'latitude': farm.latitude,
            'longitude': farm.longitude,
            'phone': farm.phone,
            'rating': farm.rating,
            'images': farm.images,
            'is_verified': farm.isVerified,
          };
          if (_isUuid(farm.id)) {
            farmPayload['id'] = farm.id;
          }

          final response = await SupabaseService.client.from('farms').upsert(farmPayload).select().single();
          final updated = FarmModel.fromJson(response);
          _updateLocalFarm(updated);
          return updated;
        }
      } catch (e) {
        debugPrint('Supabase farm register error: $e');
      }
    }
    _updateLocalFarm(farm);
    return farm;
  }

  void _updateLocalFarm(FarmModel farm) {
    final idx = _farms.indexWhere((f) => f.id == farm.id || f.farmerId == farm.farmerId);
    if (idx != -1) {
      _farms[idx] = farm;
    } else {
      _farms.add(farm);
    }
  }
}
