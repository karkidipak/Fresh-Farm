import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/farm_model.dart';
import '../repositories/farm_repository.dart';

final farmRepositoryProvider = Provider<FarmRepository>((ref) => FarmRepository());

final farmsListProvider = FutureProvider<List<FarmModel>>((ref) async {
  final repo = ref.watch(farmRepositoryProvider);
  return repo.getFarms();
});

final currentFarmerFarmProvider = FutureProvider.family<FarmModel?, String>((ref, farmerId) async {
  final repo = ref.watch(farmRepositoryProvider);
  return repo.getFarmerFarm(farmerId);
});
