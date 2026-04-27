import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_prompt_sheet.dart';
import '../../domain/models/conversation_summary_model.dart';
import '../../domain/providers/chat_provider.dart';

class ConversationsListScreen extends ConsumerWidget {
  const ConversationsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.chatListTitle)),
      body: user == null
          ? _SignInPrompt(l10n: l10n)
          : _ConversationsList(userId: user.id),
    );
  }
}

class _ConversationsList extends ConsumerWidget {
  const _ConversationsList({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(userConversationsProvider(userId));
    return RefreshIndicator(
      onRefresh: () async =>
          ref.invalidate(userConversationsProvider(userId)),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => ListView(
          children: [
            const SizedBox(height: 120),
            const Center(child: Icon(Icons.error_outline, size: 48)),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(err.toString(), textAlign: TextAlign.center),
            ),
            const SizedBox(height: 16),
            Center(
              child: FilledButton(
                onPressed: () =>
                    ref.invalidate(userConversationsProvider(userId)),
                child: Text(l10n.retry),
              ),
            ),
          ],
        ),
        data: (conversations) {
          if (conversations.isEmpty) {
            return _EmptyState(l10n: l10n);
          }
          return ListView.separated(
            itemCount: conversations.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 0, indent: 80, endIndent: 16),
            itemBuilder: (context, index) {
              final c = conversations[index];
              return _ConversationTile(
                summary: c,
                onTap: () => context.push('/chat/${c.id}'),
                l10n: l10n,
              );
            },
          );
        },
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.summary,
    required this.onTap,
    required this.l10n,
  });

  final ConversationSummaryModel summary;
  final VoidCallback onTap;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isGroup = summary.isGroupChat;
    final hasUnread = summary.unreadCount > 0;
    final name = isGroup
        ? (summary.otherUserName?.trim().isNotEmpty == true
            ? summary.otherUserName!
            : l10n.chatListGroupTitle)
        : (summary.otherUserName ?? l10n.chatListUnknownUser);
    final subtitle = summary.lastMessage?.trim().isNotEmpty == true
        ? summary.lastMessage!
        : (summary.deviceTitle ?? l10n.chatListNoMessagesYet);
    final timestamp = summary.lastMessageAt ?? summary.createdAt;

    return ListTile(
      onTap: onTap,
      leading: isGroup
          ? const _GroupAvatar()
          : _Avatar(
              imageUrl: summary.otherUserAvatarUrl,
              fallback: name,
            ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              name,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isGroup) ...[
            const SizedBox(width: 6),
            _GroupTag(label: l10n.chatListGroupTag),
          ],
          const Spacer(),
          Text(
            _formatTimestamp(context, timestamp),
            style: theme.textTheme.labelSmall?.copyWith(
              color: hasUnread
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
              fontWeight: hasUnread ? FontWeight.w700 : null,
            ),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (summary.deviceTitle != null &&
              summary.deviceTitle!.trim().isNotEmpty)
            Text(
              summary.deviceTitle!,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: hasUnread
                      ? theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        )
                      : null,
                ),
              ),
              if (hasUnread) ...[
                const SizedBox(width: 8),
                _UnreadBadge(count: summary.unreadCount),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(BuildContext context, DateTime ts) {
    final tag = Localizations.localeOf(context).toLanguageTag();
    final local = ts.toLocal();
    final now = DateTime.now();
    final isToday = local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    if (isToday) return DateFormat.jm(tag).format(local);
    final isThisYear = local.year == now.year;
    return isThisYear
        ? DateFormat.MMMd(tag).format(local)
        : DateFormat.yMd(tag).format(local);
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = count > 99 ? '99+' : '$count';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(11),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _GroupAvatar extends StatelessWidget {
  const _GroupAvatar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CircleAvatar(
      radius: 24,
      backgroundColor: theme.colorScheme.primaryContainer,
      child: Icon(
        Icons.groups,
        color: theme.colorScheme.onPrimaryContainer,
        size: 26,
      ),
    );
  }
}

class _GroupTag extends StatelessWidget {
  const _GroupTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.groups, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.imageUrl, required this.fallback});

  final String? imageUrl;
  final String fallback;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const size = 48.0;
    if (imageUrl == null || imageUrl!.isEmpty) {
      final initial =
          fallback.trim().isEmpty ? '?' : fallback.trim()[0].toUpperCase();
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: theme.colorScheme.secondaryContainer,
        child: Text(
          initial,
          style: TextStyle(
            color: theme.colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: imageUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, _) => const ColoredBox(color: Colors.black12),
        errorWidget: (_, _, _) => CircleAvatar(
          radius: size / 2,
          child: Text(
            fallback.isEmpty ? '?' : fallback[0].toUpperCase(),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 120),
        const Center(child: Icon(Icons.chat_bubble_outline, size: 64)),
        const SizedBox(height: 12),
        Center(child: Text(l10n.chatListEmpty)),
      ],
    );
  }
}

class _SignInPrompt extends StatelessWidget {
  const _SignInPrompt({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_outline, size: 48),
          const SizedBox(height: 12),
          Text(l10n.authPromptToMessage),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => showAuthPromptSheet(
              context,
              reason: l10n.authPromptToMessage,
            ),
            child: Text(l10n.authSignIn),
          ),
        ],
      ),
    );
  }
}
