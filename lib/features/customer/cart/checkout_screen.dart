import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order_model.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/product_provider.dart';
import '../../../services/payment_service.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _addressController = TextEditingController(text: '742 Teheran-ro, Gangnam-gu, Seoul');
  final _phoneController = TextEditingController(text: '010-3928-1829');
  String _selectedPaymentMethod = 'Korean Credit/Debit Card (PortOne)';
  bool _isProcessing = false;

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _handlePlaceOrder() async {
    final cartState = ref.read(cartProvider);
    final user = ref.read(authProvider).user;

    if (cartState.items.isEmpty) return;

    if (_addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid delivery address')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final result = await PaymentService.processOnlinePayment(
        customerId: user?.id ?? 'cust-1',
        customerName: user?.fullName ?? 'Customer',
        customerPhone: _phoneController.text.trim(),
        deliveryAddress: _addressController.text.trim(),
        deliveryType: cartState.deliveryType,
        paymentMethod: _selectedPaymentMethod,
        items: cartState.items,
        totalAmount: cartState.totalAmount,
        shippingFee: cartState.shippingFee,
      );

      if (result.success && result.order != null) {
        ref.read(cartProvider.notifier).clearCart();
        ref.invalidate(productsListProvider);

        if (mounted) {
          setState(() => _isProcessing = false);
          _showSuccessDialog(result.order!, result.paymentKey);
        }
      } else {
        if (mounted) {
          setState(() => _isProcessing = false);
          _showFailureDialog(result.errorMessage ?? 'Payment verification failed');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showFailureDialog(e.toString());
      }
    }
  }

  void _showSuccessDialog(OrderModel order, String paymentKey) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 64),
              ),
              const SizedBox(height: 16),
              const Text(
                'Payment Verified & Order Confirmed!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 8),
              Text(
                'Order #${order.orderNumber}\nTransaction Ref: $paymentKey',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: 8),
              const Text(
                'Payment processed and verified by server. Your farm order has been dispatched.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.go('/customer');
                },
                child: const Text('View My Orders'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFailureDialog(String errorMsg) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.error_outline_rounded, color: AppColors.error),
              SizedBox(width: 8),
              Text('Payment Failed', style: TextStyle(color: AppColors.error)),
            ],
          ),
          content: Text(
            'Payment processing or verification failed:\n\n$errorMsg\n\nPlease check your account balance or try another payment method.',
            style: const TextStyle(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Try Again'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout & Payment'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Delivery Address Card
            const Text('Delivery & Contact Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _addressController,
                      decoration: const InputDecoration(
                        labelText: 'Full Delivery Address',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Contact Phone Number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Payment Method Selection
            const Text('Select Payment Gateway Method', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: const Row(
                      children: [
                        Icon(Icons.credit_card_rounded, color: AppColors.primary),
                        SizedBox(width: 10),
                        Text('Korean Card (PortOne / Shinhan / KB)'),
                      ],
                    ),
                    value: 'Korean Credit/Debit Card (PortOne)',
                    groupValue: _selectedPaymentMethod,
                    onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                  ),
                  const Divider(height: 1),
                  RadioListTile<String>(
                    title: const Row(
                      children: [
                        Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary),
                        SizedBox(width: 10),
                        Text('KakaoPay (카카오페이)'),
                      ],
                    ),
                    value: 'KakaoPay (카카오페이)',
                    groupValue: _selectedPaymentMethod,
                    onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                  ),
                  const Divider(height: 1),
                  RadioListTile<String>(
                    title: const Row(
                      children: [
                        Icon(Icons.payments_rounded, color: AppColors.primary),
                        SizedBox(width: 10),
                        Text('Toss Pay (토스페이)'),
                      ],
                    ),
                    value: 'Toss Pay (토스페이)',
                    groupValue: _selectedPaymentMethod,
                    onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                  ),
                  const Divider(height: 1),
                  RadioListTile<String>(
                    title: const Row(
                      children: [
                        Icon(Icons.account_balance_rounded, color: AppColors.primary),
                        SizedBox(width: 10),
                        Text('Real-time Bank Transfer (계좌이체)'),
                      ],
                    ),
                    value: 'Bank Transfer (실시간 계좌이체)',
                    groupValue: _selectedPaymentMethod,
                    onChanged: (val) => setState(() => _selectedPaymentMethod = val!),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Order Summary List
            const Text('Order Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    ...cartState.items.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${Formatters.formatQuantity(item.quantity, item.unit)} x ${item.productName}',
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                            ),
                            Text(
                              Formatters.formatCurrency(item.totalPrice),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      );
                    }),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal', style: TextStyle(color: AppColors.textMuted)),
                        Text(Formatters.formatCurrency(cartState.subtotal)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Shipping (${cartState.deliveryType})', style: const TextStyle(color: AppColors.textMuted)),
                        Text(Formatters.formatCurrency(cartState.shippingFee)),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total KRW Payment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text(
                          Formatters.formatCurrency(cartState.totalAmount),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _handlePlaceOrder,
                child: _isProcessing
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                          SizedBox(width: 10),
                          Text('Verifying Online Payment...'),
                        ],
                      )
                    : Text('Pay ${Formatters.formatCurrency(cartState.totalAmount)} & Confirm'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
