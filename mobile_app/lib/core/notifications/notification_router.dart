import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

/// Navigates to the right destination after a notification tap.
///
/// Event notifications use `data['key']` to pick a route; news notifications
/// use `data['action_type']` + `data['action_url']`.
class NotificationRouter {
  const NotificationRouter._();

  /// Routes a notification payload (raw FCM data or notification row params).
  /// `notificationType` is `'event'` (default) or `'news'`.
  static Future<void> handle(
    BuildContext context,
    Map<String, dynamic> data, {
    String? notificationType,
  }) async {
    final type = notificationType ?? data['notification_type']?.toString();

    if (type == 'news') {
      final actionType = data['action_type']?.toString();
      final actionUrl = data['action_url']?.toString();

      if (actionUrl == null || actionUrl.isEmpty) {
        context.push('/notifications');
        return;
      }

      switch (actionType) {
        case 'external_url':
          await launchUrl(
            Uri.parse(actionUrl),
            mode: LaunchMode.externalApplication,
          );
          return;
        case 'deep_link':
          context.push(actionUrl);
          return;
        default:
          context.push('/notifications');
          return;
      }
    }

    final key = data['key']?.toString();
    switch (key) {
      case 'device.approved':
      case 'device.rejected':
      case 'device.sold':
      case 'device.expiring':
      case 'device.submitted':
        final id = data['device_id']?.toString();
        if (id != null && id.isNotEmpty) context.push('/devices/$id');
        return;
      case 'chat.new_message':
      case 'chat.first_buyer_message':
      case 'chat.no_reply_reminder':
      case 'safe_trading.accepted':
      case 'safe_trading.admin_joined':
      case 'safe_trading.payment_verified':
      case 'safe_trading.delivery_verified':
        final id = data['conversation_id']?.toString();
        if (id != null && id.isNotEmpty) context.push('/chat/$id');
        return;
      case 'safe_trading.requested':
      case 'safe_trading.rejected':
      case 'safe_trading.completed':
      case 'safe_trading.dispute_raised':
      case 'safe_trading.dispute_resolved':
      case 'rating.rate_reminder':
        final id = data['safe_trading_id']?.toString();
        if (id != null && id.isNotEmpty) context.push('/safe-trading/$id');
        return;
      case 'rating.new_rating':
        final id = data['rater_id']?.toString();
        if (id != null && id.isNotEmpty) context.push('/profile/$id');
        return;
      default:
        context.push('/notifications');
    }
  }
}
