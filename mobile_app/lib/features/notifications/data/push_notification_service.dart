import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/notifications/notification_templates.dart';

/// A foreground push message surfaced to the UI layer.
///
/// `data` is the raw FCM data payload — pass it to `NotificationRouter.handle`
/// when the user taps the in-app banner.
class PushNotificationPayload {
  const PushNotificationPayload({
    required this.title,
    required this.body,
    required this.data,
    required this.notificationType,
  });

  final String title;
  final String body;
  final Map<String, dynamic> data;
  final String notificationType;
}

class PushNotificationService {
  PushNotificationService(
    this._client, {
    FirebaseMessaging? messaging,
    String Function()? langCodeReader,
  }) : _messaging = messaging ?? FirebaseMessaging.instance,
       _langCodeReader = langCodeReader ?? (() => 'en');

  final SupabaseClient _client;
  final FirebaseMessaging _messaging;
  final String Function() _langCodeReader;

  final StreamController<PushNotificationPayload> _foregroundController =
      StreamController<PushNotificationPayload>.broadcast();
  final StreamController<RemoteMessage> _tapsController =
      StreamController<RemoteMessage>.broadcast();

  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _tapSub;
  StreamSubscription<String>? _tokenRefreshSub;
  bool _initialMessageDelivered = false;

  /// In-app foreground messages, with title/body already rendered (event
  /// templates resolved against the current locale; news read directly from
  /// the data payload).
  Stream<PushNotificationPayload> get foregroundMessages =>
      _foregroundController.stream;

  /// Notification taps from background or terminated states. The router uses
  /// `message.data` to navigate.
  Stream<RemoteMessage> get notificationTaps => _tapsController.stream;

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
    _tapSub ??= FirebaseMessaging.onMessageOpenedApp.listen(_emitTap);

    if (!_initialMessageDelivered) {
      _initialMessageDelivered = true;
      final initial = await _messaging.getInitialMessage();
      if (initial != null) _emitTap(initial);
    }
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
    final data = message.data;
    final notifType = data['notification_type']?.toString() ?? 'event';
    final langCode = _langCodeReader();

    String title;
    String body;

    if (notifType == 'news') {
      title = data['title']?.toString() ?? '';
      body = data['body']?.toString() ?? '';
    } else {
      final key = data['key']?.toString() ?? '';
      final params = _parseParams(data['params']);
      final template = NotificationTemplates.of(langCode)[key];
      // Fall back to embedded notification block (e.g. when sender included
      // notification.title/body for legacy reasons).
      title = template?.title(params) ?? message.notification?.title ?? key;
      body = template?.body(params) ?? message.notification?.body ?? '';
    }

    if (title.isEmpty && body.isEmpty) return;
    _foregroundController.add(
      PushNotificationPayload(
        title: title,
        body: body,
        data: data,
        notificationType: notifType,
      ),
    );
  }

  void _emitTap(RemoteMessage message) {
    _tapsController.add(message);
  }

  Map<String, String> _parseParams(dynamic raw) {
    if (raw == null) return const {};
    if (raw is Map) {
      return raw.map(
        (k, v) => MapEntry(k.toString(), v?.toString() ?? ''),
      );
    }
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return decoded.map(
            (k, v) => MapEntry(k.toString(), v?.toString() ?? ''),
          );
        }
      } catch (_) {
        // Fall through
      }
    }
    return const {};
  }

  Future<void> dispose() async {
    await _foregroundSub?.cancel();
    await _tapSub?.cancel();
    await _tokenRefreshSub?.cancel();
    await _foregroundController.close();
    await _tapsController.close();
  }
}
