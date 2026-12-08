import 'package:go_router/go_router.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/authentication/login_screen.dart';
import '../../features/authentication/register_screen.dart';
import '../../features/authentication/reset_password_screen.dart';
import '../../features/customer/customer_main_layout.dart';
import '../../features/customer/product_details/product_details_screen.dart';
import '../../features/customer/farm_details/farm_details_screen.dart';
import '../../features/customer/cart/cart_screen.dart';
import '../../features/customer/cart/checkout_screen.dart';
import '../../features/customer/freshness/freshness_tracker_screen.dart';
import '../../features/customer/group_buying/group_buying_screen.dart';
import '../../features/customer/group_buying/group_buying_detail_screen.dart';
import '../../features/customer/complaints/submit_complaint_screen.dart';
import '../../features/customer/profile/address_management_screen.dart';
import '../../features/customer/profile/customer_payment_methods_screen.dart';
import '../../features/customer/profile/customer_payment_history_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/farmer/farmer_main_layout.dart';
import '../../features/farmer/farm_profile/farm_registration_screen.dart';
import '../../features/farmer/products/add_edit_product_screen.dart';
import '../../features/farmer/orders/farmer_order_details_screen.dart';
import '../../features/farmer/inventory/inventory_management_screen.dart';
import '../../features/farmer/analytics/sales_analytics_screen.dart';
import '../../features/farmer/profile/farmer_payout_settings_screen.dart';
import '../../features/admin/admin_dashboard_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => const ResetPasswordScreen(),
      ),

      // Customer Main Shell
      GoRoute(
        path: '/customer',
        builder: (context, state) => const CustomerMainLayout(),
      ),
      GoRoute(
        path: '/product-details/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ProductDetailsScreen(productId: id);
        },
      ),
      GoRoute(
        path: '/farm-details/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FarmDetailsScreen(farmId: id);
        },
      ),
      GoRoute(
        path: '/cart',
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/customer/payment-methods',
        builder: (context, state) => const CustomerPaymentMethodsScreen(),
      ),
      GoRoute(
        path: '/customer/payment-history',
        builder: (context, state) => const CustomerPaymentHistoryScreen(),
      ),
      GoRoute(
        path: '/freshness/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FreshnessTrackerScreen(productId: id);
        },
      ),
      GoRoute(
        path: '/group-buying',
        builder: (context, state) => const GroupBuyingScreen(),
      ),
      GoRoute(
        path: '/group-buying-details/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return GroupBuyingDetailScreen(groupDealId: id);
        },
      ),
      GoRoute(
        path: '/submit-complaint/:orderId',
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '';
          return SubmitComplaintScreen(orderId: orderId);
        },
      ),
      GoRoute(
        path: '/address-management',
        builder: (context, state) => const AddressManagementScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      // Farmer Section
      GoRoute(
        path: '/farmer',
        builder: (context, state) => const FarmerMainLayout(),
      ),
      GoRoute(
        path: '/farmer/farm-setup',
        builder: (context, state) => const FarmRegistrationScreen(),
      ),
      GoRoute(
        path: '/farmer/add-product',
        builder: (context, state) => const AddEditProductScreen(),
      ),
      GoRoute(
        path: '/farmer/edit-product/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return AddEditProductScreen(productId: id);
        },
      ),
      GoRoute(
        path: '/farmer/order-details/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return FarmerOrderDetailsScreen(orderId: id);
        },
      ),
      GoRoute(
        path: '/farmer/inventory',
        builder: (context, state) => const InventoryManagementScreen(),
      ),
      GoRoute(
        path: '/farmer/analytics',
        builder: (context, state) => const SalesAnalyticsScreen(),
      ),
      GoRoute(
        path: '/farmer/payout-settings',
        builder: (context, state) => const FarmerPayoutSettingsScreen(),
      ),

      // Admin Section
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
    ],
  );
}
