import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/providers/supabase_provider.dart';
import '../../data/push_notification_service.dart';

part 'push_notification_provider.g.dart';

@Riverpod(keepAlive: true)
PushNotificationService pushNotificationService(Ref ref) {
  final service = PushNotificationService(ref.watch(supabaseClientProvider));
  ref.onDispose(service.dispose);
  return service;
}

@riverpod
Stream<PushNotificationPayload> foregroundPushMessages(Ref ref) {
  return ref.watch(pushNotificationServiceProvider).foregroundMessages;
}
