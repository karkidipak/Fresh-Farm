import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_locale.dart';
import '../../core/localization/app_translations.dart';
import 'dashboard/farmer_dashboard_screen.dart';
import 'products/farmer_products_screen.dart';
import 'orders/farmer_orders_screen.dart';
import 'harvest/harvest_calendar_screen.dart';
import 'profile/farmer_profile_screen.dart';

class FarmerMainLayout extends ConsumerStatefulWidget {
  const FarmerMainLayout({super.key});

  @override
  ConsumerState<FarmerMainLayout> createState() => _FarmerMainLayoutState();
}

class _FarmerMainLayoutState extends ConsumerState<FarmerMainLayout> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    FarmerDashboardScreen(),
    FarmerProductsScreen(),
    FarmerOrdersScreen(),
    HarvestCalendarScreen(),
    FarmerProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final currentLocale = ref.watch(localeProvider);
    String tr(String key) => AppTranslations.get(currentLocale.languageCode, key);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard_outlined),
            activeIcon: const Icon(Icons.dashboard_rounded),
            label: tr('dashboard'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.inventory_2_outlined),
            activeIcon: const Icon(Icons.inventory_2_rounded),
            label: tr('products'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.receipt_long_outlined),
            activeIcon: const Icon(Icons.receipt_long_rounded),
            label: tr('orders'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_month_outlined),
            activeIcon: const Icon(Icons.calendar_month_rounded),
            label: tr('harvest'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person_rounded),
            label: tr('profile'),
          ),
        ],
      ),
    );
  }
}
