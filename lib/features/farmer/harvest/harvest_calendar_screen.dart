import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/harvest_schedule_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/farm_provider.dart';
import '../../../providers/harvest_provider.dart';

class HarvestCalendarScreen extends ConsumerStatefulWidget {
  const HarvestCalendarScreen({super.key});

  @override
  ConsumerState<HarvestCalendarScreen> createState() => _HarvestCalendarScreenState();
}

class _HarvestCalendarScreenState extends ConsumerState<HarvestCalendarScreen> {
  final _productNameController = TextEditingController();
  final _qtyController = TextEditingController();
  String _selectedUnit = AppConstants.units.first;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));

  @override
  void dispose() {
    _productNameController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  void _showAddHarvestDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Add Upcoming Harvest'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _productNameController,
                  decoration: const InputDecoration(labelText: 'Crop / Produce Name'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _qtyController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Expected Qty'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedUnit,
                        items: AppConstants.units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                        onChanged: (v) => setState(() => _selectedUnit = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Date: ${Formatters.formatDate(_selectedDate)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.calendar_today_rounded, color: AppColors.primary),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 180)),
                        );
                        if (picked != null) setState(() => _selectedDate = picked);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (_productNameController.text.isNotEmpty && _qtyController.text.isNotEmpty) {
                  final user = ref.read(authProvider).user;
                  final farm = ref.read(currentFarmerFarmProvider(user?.id ?? '')).value;
                  final farmId = farm?.id ?? '';

                  final newHarvest = HarvestScheduleModel(
                    id: 'harv-${DateTime.now().millisecondsSinceEpoch}',
                    farmId: farmId,
                    productName: _productNameController.text.trim(),
                    expectedQuantity: double.parse(_qtyController.text.trim()),
                    unit: _selectedUnit,
                    harvestDate: _selectedDate,
                    status: 'Growing',
                    notes: 'Planted with organic compost',
                    createdAt: DateTime.now(),
                  );
                  await ref.read(harvestRepositoryProvider).addHarvestSchedule(newHarvest);
                  ref.invalidate(harvestSchedulesProvider(farmId));
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Add to Calendar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final farmAsync = ref.watch(currentFarmerFarmProvider(user?.id ?? ''));
    final farm = farmAsync.value;
    final farmId = farm?.id ?? '';

    final harvestAsync = ref.watch(harvestSchedulesProvider(farmId));

    return Scaffold(
      appBar: AppBar(
        title: Text(farm != null ? '${farm.name} Harvest' : 'Harvest Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppColors.primary, size: 28),
            onPressed: _showAddHarvestDialog,
          ),
        ],
      ),
      body: harvestAsync.when(
        data: (schedules) {
          if (schedules.isEmpty) {
            return const Center(child: Text('No upcoming harvest schedules logged yet.'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 36),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Harvest Crop Schedule', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            SizedBox(height: 2),
                            Text('Keep your crop timeline updated to automatically notify local buyers when produce is ready.', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: schedules.length,
                  separatorBuilder: (c, i) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = schedules[index];
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(item.productName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(item.status, style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('Expected Yield: ${Formatters.formatQuantity(item.expectedQuantity, item.unit)}', style: const TextStyle(fontSize: 13, color: AppColors.textDark, fontWeight: FontWeight.bold)),
                            Text('Target Harvest Date: ${Formatters.formatDate(item.harvestDate)}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                            const SizedBox(height: 10),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4)),
                                  onPressed: () async {
                                    await ref.read(harvestRepositoryProvider).updateHarvestStatus(item.id, 'Ready for Harvest');
                                    ref.invalidate(harvestSchedulesProvider(farmId));
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Status updated & Notifications dispatched to interested buyers!')),
                                      );
                                    }
                                  },
                                  child: const Text('Mark Harvest Ready', style: TextStyle(fontSize: 11)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddHarvestDialog,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }
}
