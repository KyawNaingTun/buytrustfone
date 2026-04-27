import 'package:flutter/material.dart';

import '../../domain/models/notification_model.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    required this.langCode,
    required this.onTap,
  });

  final NotificationModel notification;
  final String langCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUnread = !notification.isRead;
    return ListTile(
      onTap: onTap,
      tileColor: isUnread
          ? theme.colorScheme.primary.withValues(alpha: 0.05)
          : null,
      leading: _LeadingIcon(notification: notification),
      title: Text(
        notification.localizedTitle(langCode),
        style: TextStyle(
          fontWeight: isUnread ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notification.localizedBody(langCode),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13),
          ),
          if (notification.hasNewsAction &&
              notification.actionType == 'external_url')
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                children: [
                  const Icon(Icons.open_in_new, size: 12),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      notification.actionUrl ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      trailing: Text(
        _timeAgo(notification.createdAt, langCode),
        style: TextStyle(
          fontSize: 11,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  static String _timeAgo(DateTime dt, String lang) {
    final diff = DateTime.now().difference(dt);
    final isMy = lang == 'my';
    if (diff.inMinutes < 1) return isMy ? 'ယခုပင်' : 'now';
    if (diff.inMinutes < 60) {
      return isMy ? '${diff.inMinutes} မိနစ်' : '${diff.inMinutes}m';
    }
    if (diff.inHours < 24) {
      return isMy ? '${diff.inHours} နာရီ' : '${diff.inHours}h';
    }
    return isMy ? '${diff.inDays} ရက်' : '${diff.inDays}d';
  }
}

class _LeadingIcon extends StatelessWidget {
  const _LeadingIcon({required this.notification});

  final NotificationModel notification;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (notification.type == NotificationType.news) {
      return CircleAvatar(
        backgroundColor: theme.colorScheme.primaryContainer,
        foregroundColor: theme.colorScheme.onPrimaryContainer,
        child: const Icon(Icons.campaign_outlined),
      );
    }
    final key = notification.key ?? '';
    final IconData icon;
    if (key.startsWith('device')) {
      icon = Icons.phone_android;
    } else if (key.startsWith('chat')) {
      icon = Icons.chat_bubble_outline;
    } else if (key.startsWith('safe_trading')) {
      icon = Icons.shield_outlined;
    } else if (key.startsWith('rating')) {
      icon = Icons.star_outline;
    } else if (key.startsWith('account')) {
      icon = Icons.person_outline;
    } else {
      icon = Icons.notifications_outlined;
    }
    return CircleAvatar(
      backgroundColor: theme.colorScheme.surfaceContainerHighest,
      foregroundColor: theme.colorScheme.onSurfaceVariant,
      child: Icon(icon),
    );
  }
}
