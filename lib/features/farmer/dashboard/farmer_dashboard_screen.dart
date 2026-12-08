import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_locale.dart';
import '../../../core/localization/app_translations.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/farm_provider.dart';
import '../../../providers/order_provider.dart';
import '../../../providers/product_provider.dart';
import '../../../widgets/language_selector_widget.dart';

class FarmerDashboardScreen extends ConsumerWidget {
  const FarmerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final currentLocale = ref.watch(localeProvider);
    final farmAsync = ref.watch(currentFarmerFarmProvider(user?.id ?? ''));
    final farm = farmAsync.value;
    final farmId = farm?.id ?? '';
    final farmName = farm?.name ?? (user != null ? "${user.fullName}'s Farm" : 'My Farm');

    final ordersAsync = ref.watch(farmerOrdersProvider(farmId));
    final productsAsync = ref.watch(farmerProductsProvider(farmId));

    String tr(String key) => AppTranslations.get(currentLocale.languageCode, key);

    final products = productsAsync.value ?? [];
    final orders = ordersAsync.value ?? [];

    final activeProductsCount = products.length;
    final lowStockCount = products.where((p) => p.availableQuantity < 5).length;
    final totalOrdersCount = orders.length;

    final calculatedSales = orders.fold<double>(0.0, (sum, o) => sum + o.totalAmount);
    final totalSalesAmount = calculatedSales;

    return Scaffold(
      appBar: AppBar(
        title: Text(tr('farmerDashboard')),
        actions: [
          IconButton(
            icon: const Icon(Icons.language_rounded, color: AppColors.primary),
            onPressed: () => LanguageSelectorWidget.showLanguageBottomSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () => context.push('/farmer/analytics'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Farm Header
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.agriculture_rounded, color: AppColors.primary, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${tr('welcome')}, ${user?.fullName ?? 'Farmer'}!',
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$farmName • Verified',
                          style: const TextStyle(color: AppColors.secondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Statistics Grid (4 Metric Cards)
            Row(
              children: [
                Expanded(child: _buildMetricCard(tr('totalSales'), Formatters.formatCurrency(totalSalesAmount), Icons.monetization_on_rounded, AppColors.success)),
                const SizedBox(width: 12),
                Expanded(child: _buildMetricCard(tr('totalOrders'), '$totalOrdersCount ${tr('orders')}', Icons.shopping_bag_rounded, AppColors.info)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildMetricCard(tr('activeProducts'), '$activeProductsCount ${tr('listed')}', Icons.inventory_2_rounded, AppColors.primary)),
                const SizedBox(width: 12),
                Expanded(child: _buildMetricCard(tr('lowStock'), '$lowStockCount ${tr('alerts')}', Icons.warning_amber_rounded, AppColors.warning)),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Actions Bar
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(tr('addProduct'), style: const TextStyle(fontSize: 12)),
                    onPressed: () => context.push('/farmer/add-product'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.inventory_outlined, size: 18),
                    label: Text(tr('inventory'), style: const TextStyle(fontSize: 12)),
                    onPressed: () => context.push('/farmer/inventory'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.bar_chart_rounded, size: 18),
                    label: Text(tr('analytics'), style: const TextStyle(fontSize: 12)),
                    onPressed: () => context.push('/farmer/analytics'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Weekly Sales Overview Chart
            const Text('Weekly Sales Performance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 12),
            Container(
              height: 180,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                          if (value.toInt() < days.length) {
                            return Text(days[value.toInt()], style: const TextStyle(fontSize: 10, color: AppColors.textMuted));
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 120, color: AppColors.primary, width: 14)]),
                    BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 240, color: AppColors.primary, width: 14)]),
                    BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 180, color: AppColors.primary, width: 14)]),
                    BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 310, color: AppColors.primary, width: 14)]),
                    BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 220, color: AppColors.primary, width: 14)]),
                    BarChartGroupData(x: 5, barRods: [BarChartRodData(toY: 450, color: AppColors.primary, width: 14)]),
                    BarChartGroupData(x: 6, barRods: [BarChartRodData(toY: 380, color: AppColors.primary, width: 14)]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Recent Orders Section
            Text(tr('recentOrders'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 12),
            ordersAsync.when(
              data: (orders) {
                if (orders.isEmpty) {
                  return const Text('No orders received yet for your farm');
                }
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: orders.length,
                  separatorBuilder: (c, i) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        title: Text('Order #${order.orderNumber} - ${order.customerName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Text('${order.items.length} item(s) • ${Formatters.formatCurrency(order.totalAmount)}'),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                          child: Text(order.status, style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                        onTap: () => context.push('/farmer/order-details/${order.id}'),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Text('Error: $e'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
        ],
      ),
    );
  }
}
