import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_locale.dart';
import '../../../core/localization/app_translations.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/language_selector_widget.dart';

class FarmerProfileScreen extends ConsumerWidget {
  const FarmerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final currentLocale = ref.watch(localeProvider);
    final currentLang = ref.read(localeProvider.notifier).currentAppLanguage;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.get(currentLocale.languageCode, 'myProfile')),
        actions: [
          IconButton(
            icon: const Icon(Icons.language_rounded, color: AppColors.primary),
            onPressed: () => LanguageSelectorWidget.showLanguageBottomSheet(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Center(
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 44,
                    backgroundColor: AppColors.secondary,
                    child: Icon(Icons.agriculture_rounded, size: 44, color: AppColors.primary),
                  ),
                  const SizedBox(height: 12),
                  Text(user?.fullName ?? 'John Appleseed (Farmer)', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const Text('Valley Organic Greens Farm', style: TextStyle(color: AppColors.textMuted)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.language_rounded, color: AppColors.primary),
                    title: Text(AppTranslations.get(currentLocale.languageCode, 'language')),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(currentLang.flag, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 6),
                        Text(currentLang.nativeName, style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                      ],
                    ),
                    onTap: () => LanguageSelectorWidget.showLanguageBottomSheet(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.account_balance_rounded, color: AppColors.primary),
                    title: const Text('Payout Bank Account & Settlement'),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                    onTap: () => context.push('/farmer/payout-settings'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.storefront_rounded, color: AppColors.primary),
                    title: const Text('Edit Farm Registration Info'),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                    onTap: () => context.push('/farmer/farm-setup'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.inventory_2_rounded, color: AppColors.primary),
                    title: Text(AppTranslations.get(currentLocale.languageCode, 'inventory')),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                    onTap: () => context.push('/farmer/inventory'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded, color: AppColors.error),
                    title: Text(AppTranslations.get(currentLocale.languageCode, 'logout'), style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
                    onTap: () async {
                      await ref.read(authProvider.notifier).logout();
                      if (context.mounted) {
                        context.go('/login');
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
