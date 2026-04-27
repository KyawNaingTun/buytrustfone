import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/notifications/notification_router.dart';
import '../../data/push_notification_service.dart';
import '../../domain/providers/notifications_provider.dart';
import '../../domain/providers/push_notification_provider.dart';

/// Listens for foreground FCM messages and shows them as a MaterialBanner
/// at the top of the app, and routes background/terminated notification taps
/// via [NotificationRouter]. Wrap the app's body with this widget.
class PushNotificationBanner extends ConsumerStatefulWidget {
  const PushNotificationBanner({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PushNotificationBanner> createState() =>
      _PushNotificationBannerState();
}

class _PushNotificationBannerState
    extends ConsumerState<PushNotificationBanner> {
  Timer? _dismissTimer;

  @override
  void dispose() {
    _dismissTimer?.cancel();
    super.dispose();
  }

  void _show(PushNotificationPayload payload) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    _dismissTimer?.cancel();
    messenger.clearMaterialBanners();
    messenger.showMaterialBanner(
      MaterialBanner(
        leading: const Icon(Icons.notifications_active_outlined),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (payload.title.isNotEmpty)
              Text(
                payload.title,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            if (payload.body.isNotEmpty) Text(payload.body),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              messenger.hideCurrentMaterialBanner();
              NotificationRouter.handle(
                context,
                payload.data,
                notificationType: payload.notificationType,
              );
            },
            child: const Text('View'),
          ),
          TextButton(
            onPressed: () => messenger.hideCurrentMaterialBanner(),
            child: const Text('Dismiss'),
          ),
        ],
      ),
    );
    _dismissTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.hideCurrentMaterialBanner();
    });
  }

  void _routeTap(RemoteMessage message) {
    if (!mounted) return;
    final type = message.data['notification_type']?.toString();
    NotificationRouter.handle(context, message.data, notificationType: type);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<PushNotificationPayload>>(
      foregroundPushMessagesProvider,
      (previous, next) {
        final payload = next.value;
        if (payload != null && previous?.value != payload) {
          // New foreground notification — refresh the inbox and badge.
          ref.invalidate(notificationsProvider);
          ref.invalidate(unreadNotificationCountProvider);
          _show(payload);
        }
      },
    );

    ref.listen<AsyncValue<RemoteMessage>>(
      notificationTapsProvider,
      (previous, next) {
        final message = next.value;
        if (message != null && previous?.value != message) {
          ref.invalidate(unreadNotificationCountProvider);
          _routeTap(message);
        }
      },
    );

    return widget.child;
  }
}
