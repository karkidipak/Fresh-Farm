import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/group_purchase_model.dart';
import '../repositories/mock_data.dart';

final groupBuyingListProvider = StateNotifierProvider<GroupBuyingNotifier, List<GroupPurchaseModel>>((ref) {
  return GroupBuyingNotifier();
});

class GroupBuyingNotifier extends StateNotifier<List<GroupPurchaseModel>> {
  GroupBuyingNotifier() : super(List.from(MockData.groupPurchases));

  void joinGroupPurchase(String groupDealId, double quantity) {
    state = state.map((deal) {
      if (deal.id == groupDealId) {
        final newQty = deal.currentQuantity + quantity;
        final newCount = deal.participantsCount + 1;
        final isGoalReached = newQty >= deal.targetQuantity;
        return GroupPurchaseModel(
          id: deal.id,
          title: deal.title,
          productId: deal.productId,
          productName: deal.productName,
          farmId: deal.farmId,
          farmName: deal.farmName,
          imageUrl: deal.imageUrl,
          targetQuantity: deal.targetQuantity,
          currentQuantity: newQty,
          groupPrice: deal.groupPrice,
          originalPrice: deal.originalPrice,
          unit: deal.unit,
          deadline: deal.deadline,
          status: isGoalReached ? 'Goal Reached' : deal.status,
          participantsCount: newCount,
        );
      }
      return deal;
    }).toList();
  }
}
