import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/notification_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(notificationListProvider.notifier).markAllAsRead();
            },
            child: const Text('Mark All Read'),
          ),
        ],
      ),
      body: notifications.isEmpty
          ? const Center(child: Text('No notifications right now'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              separatorBuilder: (c, i) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final notif = notifications[index];
                return Card(
                  color: notif.isRead ? Colors.white : AppColors.secondary.withOpacity(0.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Icon(
                        notif.type == 'order' ? Icons.local_shipping_rounded : Icons.eco_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    title: Text(notif.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(notif.message, style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(Formatters.formatDateTime(notif.createdAt), style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
