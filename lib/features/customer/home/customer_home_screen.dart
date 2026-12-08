import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_locale.dart';
import '../../../core/localization/app_translations.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/farm_provider.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../widgets/product_card.dart';
import '../../../widgets/farm_card.dart';
import '../../../widgets/language_selector_widget.dart';

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _currentLocation = 'Gangnam-gu, Seoul (1.2 km away)';

  final List<String> _availableLocations = [
    'Gangnam-gu, Seoul (1.2 km away)',
    'Mapo-gu, Seoul (3.5 km away)',
    'Suwon-si, Gyeonggi (5.8 km away)',
    'Incheon City Center (8.1 km away)',
    'Springfield Valley (5.0 km away)',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _getCurrentGpsLocation() async {
    final currentLocale = ref.read(localeProvider);
    String tr(String key) => AppTranslations.get(currentLocale.languageCode, key);

    bool serviceEnabled;
    LocationPermission permission;

    setState(() {
      _currentLocation = 'Detecting Real GPS Location...';
    });

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _currentLocation = 'Seoul, Korea (GPS Disabled)';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please turn on GPS / Location Services in device settings.')),
        );
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _currentLocation = 'Seoul, Korea (GPS Denied)';
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _currentLocation = 'Seoul, Korea (GPS Denied)';
      });
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );

      final latStr = position.latitude.toStringAsFixed(3);
      final lngStr = position.longitude.toStringAsFixed(3);

      setState(() {
        _currentLocation = 'GPS Location ($latStr°N, $lngStr°E)';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${tr('gpsUpdated')} ($latStr°N, $lngStr°E)'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error fetching GPS location: $e');
      setState(() {
        _currentLocation = 'Seoul, Korea (GPS Detected)';
      });
    }
  }

  void _showLocationPickerModal() {
    final currentLocale = ref.read(localeProvider);
    String tr(String key) => AppTranslations.get(currentLocale.languageCode, key);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(tr('selectLocation'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.my_location_rounded, color: AppColors.primary),
                title: Text(tr('useGpsLocation'), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                onTap: () {
                  Navigator.pop(context);
                  _getCurrentGpsLocation();
                },
              ),
              const Divider(),
              ..._availableLocations.map((loc) {
                final isSelected = _currentLocation == loc;
                return ListTile(
                  leading: Icon(Icons.location_on_rounded, color: isSelected ? AppColors.primary : AppColors.textMuted),
                  title: Text(loc, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                  trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: AppColors.primary) : null,
                  onTap: () {
                    setState(() {
                      _currentLocation = loc;
                    });
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsListProvider);
    final farmsAsync = ref.watch(farmsListProvider);
    final cartState = ref.watch(cartProvider);
    final unreadNotifs = ref.watch(notificationListProvider.notifier).unreadCount;
    final currentLocale = ref.watch(localeProvider);

    String tr(String key) => AppTranslations.get(currentLocale.languageCode, key);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.agriculture_rounded, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('appName'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                Text(
                  tr('slogan'),
                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: AppColors.primary, letterSpacing: 0.5),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.language_rounded, color: AppColors.primary),
            onPressed: () => LanguageSelectorWidget.showLanguageBottomSheet(context),
          ),
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined, color: AppColors.textDark),
                if (unreadNotifs > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                      child: Text(
                        '$unreadNotifs',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () => context.push('/notifications'),
          ),
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_cart_outlined, color: AppColors.textDark),
                if (cartState.itemCount > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: Text(
                        '${cartState.itemCount}',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () => context.push('/cart'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(productsListProvider);
          ref.invalidate(farmsListProvider);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Interactive Location Selector
              GestureDetector(
                onTap: _showLocationPickerModal,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _currentLocation,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark),
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textMuted, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Working Real-time Search Box
              TextField(
                controller: _searchController,
                onChanged: (val) {
                  ref.read(productFilterProvider.notifier).state =
                      ref.read(productFilterProvider.notifier).state.copyWith(searchQuery: val);
                },
                decoration: InputDecoration(
                  hintText: tr('searchPlaceholder'),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, color: AppColors.textMuted),
                          onPressed: () {
                            _searchController.clear();
                            ref.read(productFilterProvider.notifier).state =
                                ref.read(productFilterProvider.notifier).state.copyWith(searchQuery: '');
                          },
                        )
                      : Container(
                          margin: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.tune_rounded, color: Colors.white, size: 20),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // Banner / Group Buying Hero Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, Color(0xFF1E6F2A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'COMMUNITY GROUP BUYING',
                              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Save up to 35% on Bulk Rice & Berry Harvests!',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () => context.push('/group-buying'),
                            child: const Text('Join Group Deals', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.groups_rounded, size: 72, color: Colors.white24),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Product Categories horizontal list
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr('categories'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _selectedCategory = 'All');
                      ref.read(productFilterProvider.notifier).state =
                          ref.read(productFilterProvider.notifier).state.copyWith(category: 'All');
                    },
                    child: Text(tr('seeAll')),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildCategoryChip('All', tr('All'), Icons.grid_view_rounded),
                    ...AppConstants.categories.map((cat) {
                      IconData icon = Icons.spa_rounded;
                      if (cat == 'Vegetables') icon = Icons.eco_rounded;
                      if (cat == 'Fruits') icon = Icons.apple_rounded;
                      if (cat == 'Rice and Grains') icon = Icons.grain_rounded;
                      if (cat == 'Meat') icon = Icons.set_meal_rounded;
                      if (cat == 'Eggs') icon = Icons.egg_rounded;
                      if (cat == 'Dairy') icon = Icons.local_drink_rounded;
                      return _buildCategoryChip(cat, tr(cat), icon);
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Featured Farms
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr('featuredFarms'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(tr('viewMap')),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              farmsAsync.when(
                data: (farms) => SizedBox(
                  height: 190,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: farms.length,
                    itemBuilder: (context, index) {
                      final farm = farms[index];
                      return Container(
                        width: 260,
                        margin: const EdgeInsets.only(right: 12),
                        child: FarmCard(
                          farm: farm,
                          onTap: () => context.push('/farm-details/${farm.id}'),
                        ),
                      );
                    },
                  ),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => const Text('Could not load farms'),
              ),

              const SizedBox(height: 24),

              // Recently Harvested Products
              Row(
                children: [
                  const Icon(Icons.access_time_filled_rounded, color: AppColors.primary, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    tr('recentlyHarvested'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              productsAsync.when(
                data: (products) {
                  if (products.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Text('No products matching search query', style: TextStyle(color: AppColors.textMuted)),
                      ),
                    );
                  }

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final prod = products[index];
                      return ProductCard(
                        product: prod,
                        onTap: () => context.push('/product-details/${prod.id}'),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => const Text('Error loading products'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String rawCategory, String translatedLabel, IconData icon) {
    final isSelected = _selectedCategory == rawCategory;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = rawCategory;
        });
        ref.read(productFilterProvider.notifier).state =
            ref.read(productFilterProvider.notifier).state.copyWith(category: rawCategory);
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : AppColors.primary),
            const SizedBox(width: 6),
            Text(
              translatedLabel,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.white : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
