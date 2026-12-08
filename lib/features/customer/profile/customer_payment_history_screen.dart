import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/payment_service.dart';

class CustomerPaymentHistoryScreen extends ConsumerWidget {
  const CustomerPaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment & Transaction History'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: PaymentService.getCustomerPaymentHistory(user?.id ?? ''),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final payments = snapshot.data ?? [];
          if (payments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.receipt_long_outlined, size: 72, color: AppColors.textMuted),
                  const SizedBox(height: 16),
                  const Text('No Payment History Found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Completed online orders and receipts will appear here.', style: TextStyle(color: AppColors.textMuted)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: payments.length,
            separatorBuilder: (c, i) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = payments[index];
              final amount = (item['amount'] ?? 0.0).toDouble();
              final status = item['status'] ?? 'Succeeded';
              final provider = item['provider'] ?? 'Online Payment';
              final receiptUrl = item['receipt_url'] ?? '';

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
                          Text('Ref: ${item['payment_key'] ?? 'PAY-000'}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                            child: Text(status.toUpperCase(), style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Provider: $provider', style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w500)),
                          Text(Formatters.formatCurrency(amount), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('Date: ${Formatters.formatDateTime(DateTime.tryParse(item['created_at'] ?? ''))}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      if (receiptUrl.isNotEmpty) ...[
                        const Divider(height: 16),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            icon: const Icon(Icons.receipt_rounded, size: 16),
                            label: const Text('View Payment Receipt', style: TextStyle(fontSize: 12)),
                            onPressed: () async {
                              final uri = Uri.parse(receiptUrl);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri);
                              }
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
