import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/harvest_schedule_model.dart';
import '../repositories/harvest_repository.dart';

final harvestRepositoryProvider = Provider<HarvestRepository>((ref) => HarvestRepository());

final harvestSchedulesProvider = FutureProvider.family<List<HarvestScheduleModel>, String>((ref, farmId) async {
  final repo = ref.watch(harvestRepositoryProvider);
  return repo.getHarvestSchedules(farmId);
});
