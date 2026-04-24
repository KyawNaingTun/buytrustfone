import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/push_notification_service.dart';
import '../../domain/providers/push_notification_provider.dart';

/// Listens for foreground FCM messages and shows them as a MaterialBanner
/// at the top of the app. Wrap the app's body with this widget.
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

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<PushNotificationPayload>>(
      foregroundPushMessagesProvider,
      (previous, next) {
        final payload = next.value;
        if (payload != null && previous?.value != payload) {
          _show(payload);
        }
      },
    );
    return widget.child;
  }
}
