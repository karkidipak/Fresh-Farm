import 'package:flutter/foundation.dart';
import '../core/services/supabase_service.dart';
import '../models/harvest_schedule_model.dart';
import 'mock_data.dart';

class HarvestRepository {
  final List<HarvestScheduleModel> _schedules = List.from(MockData.harvestSchedules);

  bool _isUuid(String str) {
    return RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(str);
  }

  Future<List<HarvestScheduleModel>> getHarvestSchedules(String farmId) async {
    if (farmId.isEmpty) return [];
    try {
      if (SupabaseService.isInitialized) {
        var query = SupabaseService.client.from('harvest_schedules').select();
        if (_isUuid(farmId)) {
          query = query.eq('farm_id', farmId);
        } else {
          query = query.eq('farm_id', farmId);
        }
        final response = await query.order('harvest_date', ascending: true);
        return (response as List).map((json) => HarvestScheduleModel.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching harvest schedules: $e');
    }
    return _schedules.where((h) => h.farmId == farmId).toList();
  }

  Future<HarvestScheduleModel> addHarvestSchedule(HarvestScheduleModel schedule) async {
    if (SupabaseService.isInitialized) {
      try {
        final res = await SupabaseService.client.from('harvest_schedules').insert(schedule.toJson()).select().single();
        final added = HarvestScheduleModel.fromJson(res);
        _schedules.insert(0, added);
        return added;
      } catch (e) {
        debugPrint('Error adding harvest to Supabase: $e');
      }
    }
    _schedules.insert(0, schedule);
    return schedule;
  }

  Future<HarvestScheduleModel> updateHarvestStatus(String id, String newStatus) async {
    final index = _schedules.indexWhere((h) => h.id == id);
    if (index != -1) {
      final old = _schedules[index];
      final updated = HarvestScheduleModel(
        id: old.id,
        farmId: old.farmId,
        productName: old.productName,
        expectedQuantity: old.expectedQuantity,
        unit: old.unit,
        harvestDate: old.harvestDate,
        status: newStatus,
        notes: old.notes,
        createdAt: old.createdAt,
      );
      _schedules[index] = updated;

      if (SupabaseService.isInitialized) {
        try {
          await SupabaseService.client.from('harvest_schedules').update({'status': newStatus}).eq('id', id);
        } catch (_) {}
      }
      return updated;
    }
    throw Exception('Harvest schedule not found');
  }
}
