import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_model.dart';
import '../models/product_model.dart';

class CartState {
  final List<CartItemModel> items;
  final String deliveryType; // Farm Pickup, Local Delivery, Nationwide Shipping
  final String? errorMessage;

  CartState({
    required this.items,
    this.deliveryType = 'Local Delivery',
    this.errorMessage,
  });

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);

  double get shippingFee {
    if (items.isEmpty) return 0.0;
    switch (deliveryType) {
      case 'Farm Pickup':
        return 0.0;
      case 'Nationwide Shipping':
        return 5000.0;
      case 'Local Delivery':
      default:
        return 3000.0;
    }
  }

  double get totalAmount => subtotal + shippingFee;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity.toInt());

  CartState copyWith({
    List<CartItemModel>? items,
    String? deliveryType,
    String? errorMessage,
  }) {
    return CartState(
      items: items ?? this.items,
      deliveryType: deliveryType ?? this.deliveryType,
      errorMessage: errorMessage,
    );
  }
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(CartState(items: []));

  void setDeliveryType(String type) {
    state = state.copyWith(deliveryType: type);
  }

  bool addToCart(ProductModel product, double quantity) {
    if (quantity > product.availableQuantity) {
      state = state.copyWith(errorMessage: 'Cannot add more than available stock (${product.availableQuantity} ${product.unit})');
      return false;
    }

    final existingIndex = state.items.indexWhere((item) => item.productId == product.id);

    List<CartItemModel> updatedItems = List.from(state.items);

    if (existingIndex != -1) {
      final existing = state.items[existingIndex];
      final newQty = existing.quantity + quantity;
      if (newQty > product.availableQuantity) {
        state = state.copyWith(errorMessage: 'Stock limit reached! Max available: ${product.availableQuantity}');
        return false;
      }
      updatedItems[existingIndex] = existing.copyWith(quantity: newQty);
    } else {
      updatedItems.add(
        CartItemModel(
          id: 'cart-${DateTime.now().millisecondsSinceEpoch}',
          productId: product.id,
          productName: product.name,
          farmId: product.farmId,
          farmName: product.farmName,
          unitPrice: product.price,
          quantity: quantity,
          unit: product.unit,
          imageUrl: product.images.isNotEmpty ? product.images.first : '',
          availableStock: product.availableQuantity,
        ),
      );
    }

    state = state.copyWith(items: updatedItems, errorMessage: null);
    return true;
  }

  void updateQuantity(String cartItemId, double newQuantity) {
    if (newQuantity <= 0) {
      removeItem(cartItemId);
      return;
    }

    final updatedItems = state.items.map((item) {
      if (item.id == cartItemId) {
        if (newQuantity > item.availableStock) {
          return item; // Keep current if exceeds stock
        }
        return item.copyWith(quantity: newQuantity);
      }
      return item;
    }).toList();

    state = state.copyWith(items: updatedItems);
  }

  void removeItem(String cartItemId) {
    final updatedItems = state.items.where((item) => item.id != cartItemId).toList();
    state = state.copyWith(items: updatedItems);
  }

  void clearCart() {
    state = state.copyWith(items: []);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier();
});
