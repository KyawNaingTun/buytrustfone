import 'dart:async';
import 'dart:developer' as developer;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';

/// A foreground push message surfaced to the UI layer.
class PushNotificationPayload {
  const PushNotificationPayload({
    required this.title,
    required this.body,
    this.data = const <String, dynamic>{},
  });

  final String title;
  final String body;
  final Map<String, dynamic> data;
}

class PushNotificationService {
  PushNotificationService(this._client, {FirebaseMessaging? messaging})
      : _messaging = messaging ?? FirebaseMessaging.instance;

  final SupabaseClient _client;
  final FirebaseMessaging _messaging;

  final StreamController<PushNotificationPayload> _foregroundController =
      StreamController<PushNotificationPayload>.broadcast();

  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<String>? _tokenRefreshSub;

  /// Stream of foreground messages, for the in-app banner.
  Stream<PushNotificationPayload> get foregroundMessages =>
      _foregroundController.stream;

  /// Request permission, fetch FCM token, persist it to `users.fcm_token`
  /// for the signed-in user, and subscribe to foreground messages. Safe to
  /// call without a signed-in user; token save is skipped until one exists.
  Future<void> initialize() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      developer.log(
        'Notification permission denied',
        name: 'trustfone.notifications',
      );
      return;
    }

    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    await _syncToken();

    _tokenRefreshSub ??= _messaging.onTokenRefresh.listen(
      _persistToken,
      onError: (Object error, StackTrace stack) {
        developer.log(
          'FCM token refresh failed',
          name: 'trustfone.notifications',
          error: error,
          stackTrace: stack,
        );
      },
    );

    _foregroundSub ??= FirebaseMessaging.onMessage.listen(_handleForeground);
  }

  Future<void> _syncToken() async {
    try {
      final token = await _messaging.getToken();
      if (token != null) {
        await _persistToken(token);
      }
    } catch (e, s) {
      developer.log(
        'Failed to fetch FCM token',
        name: 'trustfone.notifications',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> _persistToken(String token) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await _client
          .from(SupabaseTables.users)
          .update({'fcm_token': token}).eq('id', userId);
    } on PostgrestException catch (e, s) {
      developer.log(
        'Failed to persist FCM token',
        name: 'trustfone.notifications',
        error: e,
        stackTrace: s,
      );
    }
  }

  void _handleForeground(RemoteMessage message) {
    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString() ?? '';
    final body = notification?.body ?? message.data['body']?.toString() ?? '';
    if (title.isEmpty && body.isEmpty) return;
    _foregroundController.add(
      PushNotificationPayload(title: title, body: body, data: message.data),
    );
  }

  Future<void> dispose() async {
    await _foregroundSub?.cancel();
    await _tokenRefreshSub?.cancel();
    await _foregroundController.close();
  }
}
