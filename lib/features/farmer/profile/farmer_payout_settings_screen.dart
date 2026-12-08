import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/farm_provider.dart';
import '../../../services/payment_service.dart';

class FarmerPayoutSettingsScreen extends ConsumerStatefulWidget {
  const FarmerPayoutSettingsScreen({super.key});

  @override
  ConsumerState<FarmerPayoutSettingsScreen> createState() => _FarmerPayoutSettingsScreenState();
}

class _FarmerPayoutSettingsScreenState extends ConsumerState<FarmerPayoutSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _accountNumberController = TextEditingController();
  final _accountHolderController = TextEditingController();

  String _selectedBank = 'Kakao Bank (카카오뱅크)';
  String _payoutSchedule = 'Weekly (Every Monday)';
  bool _isSaving = false;

  final List<String> _koreanBanks = [
    'Kakao Bank (카카오뱅크)',
    'Toss Bank (토스뱅크)',
    'KB Kookmin Bank (KB국민은행)',
    'Shinhan Bank (신한은행)',
    'NH Nonghyup Bank (NH농협은행)',
    'Woori Bank (우리은행)',
    'Hana Bank (하나은행)',
    'IBK Industrial Bank (IBK기업은행)',
    'Standard Chartered (SC제일은행)',
    'International Bank / Other',
  ];

  final List<String> _schedules = [
    'Weekly (Every Monday)',
    'Bi-weekly (1st & 15th of month)',
    'Monthly (1st of month)',
  ];

  @override
  void dispose() {
    _accountNumberController.dispose();
    _accountHolderController.dispose();
    super.dispose();
  }

  void _handleSavePayoutSettings() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final user = ref.read(authProvider).user;
      final farm = ref.read(currentFarmerFarmProvider(user?.id ?? '')).value;

      if (user != null) {
        await PaymentService.saveFarmerBankAccount(
          farmerId: user.id,
          farmId: farm?.id ?? '',
          bankName: _selectedBank,
          accountNumber: _accountNumberController.text.trim(),
          accountHolder: _accountHolderController.text.trim(),
          payoutSchedule: _payoutSchedule,
        );
      }

      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payout Bank Account Details Saved Successfully!'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save payout settings: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Farmer Payout & Bank Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFF1E6F2A)]),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.verified_user_rounded, color: Colors.white, size: 22),
                      SizedBox(width: 8),
                      Text('PAYOUT STATUS: READY FOR VERIFICATION', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text('Register your bank account below to receive automated weekly settlements.', style: TextStyle(color: Colors.white, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text('Payout Receiving Bank Account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 12),

            Form(
              key: _formKey,
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _selectedBank,
                        decoration: const InputDecoration(
                          labelText: 'Select Receiving Bank Name',
                          prefixIcon: Icon(Icons.account_balance_rounded),
                        ),
                        items: _koreanBanks.map((b) => DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(fontSize: 13)))).toList(),
                        onChanged: (val) => setState(() => _selectedBank = val!),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _accountNumberController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Bank Account Number',
                          prefixIcon: Icon(Icons.numbers_rounded),
                          hintText: 'e.g. 110-384-920194',
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Account number required' : null,
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _accountHolderController,
                        decoration: const InputDecoration(
                          labelText: 'Account Holder Full Name',
                          prefixIcon: Icon(Icons.person_pin_rounded),
                          hintText: 'Must match verified farm owner name',
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Account holder name required' : null,
                      ),
                      const SizedBox(height: 16),

                      DropdownButtonFormField<String>(
                        initialValue: _payoutSchedule,
                        decoration: const InputDecoration(
                          labelText: 'Payout Schedule Cycle',
                          prefixIcon: Icon(Icons.calendar_today_rounded),
                        ),
                        items: _schedules.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
                        onChanged: (val) => setState(() => _payoutSchedule = val!),
                      ),
                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _handleSavePayoutSettings,
                          child: _isSaving
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('Save Payout Bank Account'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Payout History
            const Text('Recent Payout Settlement History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 12),

            FutureBuilder<List<Map<String, dynamic>>>(
              future: PaymentService.getFarmerPayoutHistory(user?.id ?? ''),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final payouts = snapshot.data ?? [];
                if (payouts.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Center(
                        child: Text(
                          'No Payout Settlement History Yet.\nCompleted weekly bank transfers will appear here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                        ),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: payouts.length,
                  separatorBuilder: (c, i) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = payouts[index];
                    final netAmount = (item['net_payout'] ?? 0.0).toDouble();
                    final status = item['payout_status'] ?? 'Completed';
                    final dateStr = item['created_at'] != null ? Formatters.formatDateTime(DateTime.tryParse(item['created_at'])) : 'N/A';

                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        leading: const CircleAvatar(backgroundColor: AppColors.secondary, child: Icon(Icons.check_circle_rounded, color: AppColors.primary)),
                        title: Text('Settlement Payout - ${Formatters.formatCurrency(netAmount)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Text('Transferred to Registered Account • $dateStr', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                        trailing: Text(status.toUpperCase(), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
