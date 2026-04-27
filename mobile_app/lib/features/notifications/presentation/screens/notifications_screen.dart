import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/locale/locale_provider.dart';
import '../../../../core/notifications/notification_router.dart';
import '../../domain/models/notification_model.dart';
import '../../domain/providers/notifications_provider.dart';
import '../widgets/notification_tile.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final langCode = ref.watch(langProvider);
    final notifications = ref.watch(notificationsProvider);
    final isMy = langCode == 'my';

    return Scaffold(
      appBar: AppBar(
        title: Text(isMy ? 'အကြောင်းကြားချက်များ' : 'Notifications'),
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(notificationsProvider.notifier).markAllAsRead(),
            child: Text(isMy ? 'အားလုံး ဖတ်ပြီး' : 'Mark all read'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(notificationsProvider.notifier).refresh(),
        child: notifications.when(
          data: (list) {
            if (list.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 120),
                  Center(
                    child: Text(
                      isMy
                          ? 'အကြောင်းကြားချက် မရှိသေးပါ'
                          : 'No notifications yet',
                    ),
                  ),
                ],
              );
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: list.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final n = list[index];
                return NotificationTile(
                  notification: n,
                  langCode: langCode,
                  onTap: () => _onTapNotification(context, ref, n, langCode),
                );
              },
            );
          },
          loading: () =>
              const Center(child: CircularProgressIndicator.adaptive()),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(isMy ? 'အမှား: $e' : 'Error: $e'),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onTapNotification(
    BuildContext context,
    WidgetRef ref,
    NotificationModel n,
    String langCode,
  ) async {
    await ref.read(notificationsProvider.notifier).markAsRead(n.id);
    if (!context.mounted) return;

    final data = <String, dynamic>{
      if (n.key != null) 'key': n.key,
      ...n.params,
    };
    final type = n.type == NotificationType.news ? 'news' : 'event';
    await NotificationRouter.handle(
      context,
      data,
      notificationType: type,
    );
  }
}
