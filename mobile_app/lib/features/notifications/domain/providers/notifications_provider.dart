import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/providers/supabase_provider.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../data/notifications_repository.dart';
import '../models/notification_model.dart';

part 'notifications_provider.g.dart';

@riverpod
NotificationsRepository notificationsRepository(Ref ref) {
  return NotificationsRepository(ref.watch(supabaseClientProvider));
}

@riverpod
class Notifications extends _$Notifications {
  @override
  Future<List<NotificationModel>> build() async {
    final userId = ref.watch(currentUserProvider)?.id;
    if (userId == null) return const [];
    return ref.read(notificationsRepositoryProvider).list(userId: userId);
  }

  Future<void> markAsRead(String notificationId) async {
    await ref
        .read(notificationsRepositoryProvider)
        .markAsRead(notificationId);
    // Optimistic local update so the UI flips immediately.
    final current = state.value;
    if (current != null) {
      state = AsyncData([
        for (final n in current)
          if (n.id == notificationId) n.copyWith(isRead: true) else n,
      ]);
    }
    ref.invalidate(unreadNotificationCountProvider);
  }

  Future<void> markAllAsRead() async {
    final userId = ref.read(currentUserProvider)?.id;
    if (userId == null) return;
    await ref.read(notificationsRepositoryProvider).markAllAsRead(userId);
    final current = state.value;
    if (current != null) {
      state = AsyncData([
        for (final n in current) n.copyWith(isRead: true),
      ]);
    }
    ref.invalidate(unreadNotificationCountProvider);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

@riverpod
Future<int> unreadNotificationCount(Ref ref) async {
  final userId = ref.watch(currentUserProvider)?.id;
  if (userId == null) return 0;
  return ref.read(notificationsRepositoryProvider).unreadCount(userId);
}
