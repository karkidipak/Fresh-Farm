import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/farm_provider.dart';
import '../../../providers/order_provider.dart';

class SalesAnalyticsScreen extends ConsumerWidget {
  const SalesAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final farmAsync = ref.watch(currentFarmerFarmProvider(user?.id ?? ''));
    final farm = farmAsync.value;
    final farmId = farm?.id ?? '';

    final ordersAsync = ref.watch(farmerOrdersProvider(farmId));
    final orders = ordersAsync.value ?? [];

    final double grossSales = orders.fold<double>(0.0, (sum, o) => sum + o.totalAmount);
    final double platformFees = grossSales * 0.05;
    final double refunds = 0.0;
    final double netEarnings = grossSales - platformFees - refunds;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales & Revenue Analytics'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Net Earnings Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.primary, Color(0xFF1E6F2A)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('NET FARM EARNINGS (THIS MONTH)', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  const SizedBox(height: 6),
                  Text(Formatters.formatCurrency(netEarnings), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.show_chart_rounded, color: Colors.white, size: 16),
                      const SizedBox(width: 4),
                      Text(' Total Orders: ${orders.length}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Payout Settings Quick Link
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.secondary,
                  child: Icon(Icons.account_balance_rounded, color: AppColors.primary),
                ),
                title: const Text('Payout Bank Account Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: const Text('Configure Bank Account for Weekly Payouts', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () => context.push('/farmer/payout-settings'),
              ),
            ),
            const SizedBox(height: 24),

            // Financial Breakdown Table
            const Text('Financial Breakdown', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 12),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildRow('Gross Produce Sales', Formatters.formatCurrency(grossSales), Colors.black),
                    const Divider(height: 20),
                    _buildRow('Platform Service Fee (5%)', '-${Formatters.formatCurrency(platformFees)}', AppColors.error),
                    const Divider(height: 20),
                    _buildRow('Customer Refund Adjustments', '-${Formatters.formatCurrency(refunds)}', AppColors.error),
                    const Divider(height: 20),
                    _buildRow('Net Payout Earnings', Formatters.formatCurrency(netEarnings), AppColors.primary, isBold: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Sales Trend Chart
            const Text('Monthly Sales Trend', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 12),
            Container(
              height: 220,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        const FlSpot(0, 0),
                        const FlSpot(1, 0),
                        FlSpot(2, grossSales / 2),
                        FlSpot(3, grossSales),
                      ],
                      isCurved: true,
                      color: AppColors.primary,
                      barWidth: 4,
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, Color valueColor, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: 14)),
        Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.w800 : FontWeight.bold, fontSize: 14, color: valueColor)),
      ],
    );
  }
}
