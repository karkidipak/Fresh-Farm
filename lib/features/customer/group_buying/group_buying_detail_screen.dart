import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/group_buying_provider.dart';

class GroupBuyingDetailScreen extends ConsumerStatefulWidget {
  final String groupDealId;

  const GroupBuyingDetailScreen({super.key, required this.groupDealId});

  @override
  ConsumerState<GroupBuyingDetailScreen> createState() => _GroupBuyingDetailScreenState();
}

class _GroupBuyingDetailScreenState extends ConsumerState<GroupBuyingDetailScreen> {
  double _joinQuantity = 5.0;

  @override
  Widget build(BuildContext context) {
    final groupDeals = ref.watch(groupBuyingListProvider);
    final deal = groupDeals.firstWhere((d) => d.id == widget.groupDealId, orElse: () => groupDeals.first);

    return Scaffold(
      appBar: AppBar(title: Text(deal.title)),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(deal.imageUrl, height: 180, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: AppColors.primary)),
            ),
            const SizedBox(height: 16),
            Text(deal.productName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            Text('Farm: ${deal.farmName}', style: const TextStyle(fontSize: 14, color: AppColors.textMuted)),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Group Deal Price', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    Text('${Formatters.formatCurrency(deal.groupPrice)} / ${deal.unit}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Regular Price', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    Text(Formatters.formatCurrency(deal.originalPrice), style: const TextStyle(fontSize: 16, decoration: TextDecoration.lineThrough, color: AppColors.textMuted)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            const Text('Choose Your Contribution Quantity:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline_rounded, size: 32),
                  onPressed: () {
                    if (_joinQuantity > 1) setState(() => _joinQuantity -= 1);
                  },
                ),
                Text(Formatters.formatQuantity(_joinQuantity, deal.unit), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 32, color: AppColors.primary),
                  onPressed: () => setState(() => _joinQuantity += 1),
                ),
              ],
            ),
            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(groupBuyingListProvider.notifier).joinGroupPurchase(deal.id, _joinQuantity);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Joined Group Purchase for ${Formatters.formatQuantity(_joinQuantity, deal.unit)}!')),
                  );
                  Navigator.pop(context);
                },
                child: Text('Confirm Participation (${Formatters.formatCurrency(deal.groupPrice * _joinQuantity)})'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
