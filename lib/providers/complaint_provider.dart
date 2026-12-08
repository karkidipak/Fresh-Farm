import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/complaint_model.dart';

final complaintsListProvider = StateNotifierProvider<ComplaintsNotifier, List<ComplaintModel>>((ref) {
  return ComplaintsNotifier();
});

class ComplaintsNotifier extends StateNotifier<List<ComplaintModel>> {
  ComplaintsNotifier() : super([]);

  void submitComplaint({
    required String orderId,
    required String customerId,
    required String farmerId,
    required String productName,
    required String reason,
    required String description,
    required List<String> evidenceImages,
  }) {
    final newComplaint = ComplaintModel(
      id: 'cmp-${DateTime.now().millisecondsSinceEpoch}',
      orderId: orderId,
      customerId: customerId,
      farmerId: farmerId,
      productName: productName,
      reason: reason,
      description: description,
      evidenceImages: evidenceImages,
      status: 'Submitted',
      createdAt: DateTime.now(),
    );

    state = [newComplaint, ...state];
  }

  void updateComplaintStatus(String id, String status, {String? adminNotes}) {
    state = state.map((c) {
      if (c.id == id) {
        return ComplaintModel(
          id: c.id,
          orderId: c.orderId,
          customerId: c.customerId,
          farmerId: c.farmerId,
          productName: c.productName,
          reason: c.reason,
          description: c.description,
          evidenceImages: c.evidenceImages,
          status: status,
          adminNotes: adminNotes ?? c.adminNotes,
          createdAt: c.createdAt,
        );
      }
      return c;
    }).toList();
  }
}
