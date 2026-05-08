import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/web_view_sheet.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../../credits/domain/models/credit_spend_rate_model.dart';
import '../../../credits/domain/providers/credits_provider.dart';
import '../../../devices/domain/providers/device_provider.dart';
import '../../../safe_trading/data/safe_trading_repository.dart';
import '../../../safe_trading/domain/models/safe_trading_model.dart';
import '../../domain/models/conversation_model.dart';
import '../../domain/models/conversation_participant_model.dart';
import '../../domain/models/message_model.dart';
import '../../domain/providers/chat_provider.dart';
import '../../domain/providers/chat_sound_provider.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _composerController = TextEditingController();
  final _scrollController = ScrollController();
  bool _sending = false;
  bool _requestingSafeTrading = false;
  bool _didInitialScroll = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _markRead();
      ref
          .read(currentlyViewingConversationProvider.notifier)
          .set(widget.conversationId);
    });
  }

  @override
  void dispose() {
    final notifier = ref.read(currentlyViewingConversationProvider.notifier);
    if (ref.read(currentlyViewingConversationProvider) ==
        widget.conversationId) {
      notifier.set(null);
    }
    _composerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _markRead() {
    if (!mounted) return;
    ref
        .read(chatRepositoryProvider)
        .markConversationRead(widget.conversationId);
  }

  Future<void> _send() async {
    await _sendText(_composerController.text);
  }

  Future<void> _sendText(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final result = await ref
        .read(chatRepositoryProvider)
        .sendMessage(conversationId: widget.conversationId, content: text);
    if (!mounted) return;
    result.fold(
      (failure) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message))),
      (_) {
        _composerController.clear();
        if (ref.read(chatSoundsEnabledProvider)) {
          ref.read(chatSoundServiceProvider).playSent();
        }
      },
    );
    setState(() => _sending = false);
  }

  Future<void> _requestSafeTrading(ConversationModel conversation) async {
    if (_requestingSafeTrading) return;
    final l10n = AppLocalizations.of(context);

    // Re-check just before opening the dialog: the stream may have emitted an
    // existing request between the first build and this tap.
    if (ref
            .read(safeTradingRequestForConversationProvider(conversation.id))
            .value !=
        null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.chatRequestSafeTradingAlreadyRequested)),
      );
      return;
    }

    // Pull the buyer fee from the public spend-rates list — null while
    // loading or if the API is unreachable, in which case we simply hide
    // the cost line rather than block the dialog.
    final buyerFee = ref
        .read(creditSpendRateProvider(CreditRateKey.safeTradingBuyer))
        ?.amount;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.chatRequestSafeTradingConfirmTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.chatRequestSafeTradingConfirmBody),
            if (buyerFee != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(ctx).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.toll_outlined,
                      size: 18,
                      color: Theme.of(ctx).colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.chatRequestSafeTradingCostHint(buyerFee),
                        style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                              color:
                                  Theme.of(ctx).colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.chatRequestSafeTradingConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    // Re-check again after the dialog — the stream could have emitted while
    // the dialog was open (e.g. another participant on a second device).
    if (ref
            .read(safeTradingRequestForConversationProvider(conversation.id))
            .value !=
        null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.chatRequestSafeTradingAlreadyRequested)),
      );
      return;
    }

    setState(() => _requestingSafeTrading = true);
    final result = await ref
        .read(safeTradingRepositoryProvider)
        .createRequest(
          conversationId: conversation.id,
          sellerId: conversation.sellerId,
        );
    if (!mounted) return;
    setState(() => _requestingSafeTrading = false);

    final messenger = ScaffoldMessenger.of(context);
    result.fold(
      (failure) =>
          messenger.showSnackBar(SnackBar(content: Text(failure.message))),
      (_) {
        // Force the watcher to re-resolve immediately so the banner hides
        // without having to wait for the realtime INSERT event to arrive
        // (and as a safety net if the table isn't in the realtime publication).
        ref.invalidate(
          safeTradingRequestForConversationProvider(conversation.id),
        );
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.chatRequestSafeTradingSuccess)),
        );
      },
    );
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  void _jumpToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
  }

  @override
  Widget build(BuildContext context) {
    final conversationAsync = ref.watch(
      conversationProvider(widget.conversationId),
    );
    final participantsAsync = ref.watch(
      conversationParticipantsProvider(widget.conversationId),
    );
    final messagesAsync = ref.watch(
      messagesStreamProvider(widget.conversationId),
    );
    final l10n = AppLocalizations.of(context);
    final currentUserId = ref.watch(currentUserProvider)?.id;

    // Scroll to bottom and auto-mark-as-read whenever new messages arrive.
    ref.listen(messagesStreamProvider(widget.conversationId), (_, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      _markRead();
    });

    final ConversationModel? conversation = conversationAsync.value;
    final List<ConversationParticipantModel> participants =
        participantsAsync.value ?? const [];
    final isGroup = conversation?.isGroupChat ?? false;

    final isShowQuickReplies = messagesAsync.maybeWhen(
      data: (messages) => messages.length < 2,
      orElse: () => false,
    );

    final existingSafeTradingRequestAsync = ref.watch(
      safeTradingRequestForConversationProvider(widget.conversationId),
    );
    final existingRequest = existingSafeTradingRequestAsync.value;
    final isBuyer =
        conversation != null &&
        currentUserId != null &&
        currentUserId == conversation.buyerId;
    final isSeller =
        conversation != null &&
        currentUserId != null &&
        currentUserId == conversation.sellerId;
    // Only the buyer can initiate, and only once the stream has resolved with
    // no existing request — loading/error states keep the CTA disabled to
    // prevent duplicates against an already-pending one.
    final canCreateRequest =
        isBuyer &&
        existingSafeTradingRequestAsync.maybeWhen(
          data: (request) => request == null,
          orElse: () => false,
        );
    // Show the banner whenever there is a tradeable relationship: either a
    // request already exists (then we render its current status), or the
    // current user is the buyer who hasn't requested yet (then we render the
    // CTA).
    final showSafeTradingBanner =
        (existingRequest != null && (isBuyer || isSeller)) || canCreateRequest;

    return Scaffold(
      appBar: AppBar(
        title: _ChatAppBarTitle(
          conversation: conversation,
          participants: participants,
          currentUserId: currentUserId,
          l10n: l10n,
        ),
        actions: [
          if (conversation?.deviceId != null)
            IconButton(
              icon: const Icon(Icons.smartphone_outlined),
              tooltip: l10n.chatViewDevice,
              onPressed: () =>
                  context.push('/devices/${conversation!.deviceId}'),
            ),
        ],
      ),
      body: Column(
        children: [
          if (isGroup) _GroupHeader(participants: participants, l10n: l10n),
          if (showSafeTradingBanner)
            _SafeTradingBanner(
              request: existingRequest,
              canCreate: canCreateRequest,
              loading: _requestingSafeTrading,
              onCreate: () => _requestSafeTrading(conversation),
              l10n: l10n,
            ),
          Expanded(
            child: messagesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => _ErrorView(
                message: err is AppException ? err.message : err.toString(),
                onRetry: () => ref.invalidate(
                  messagesStreamProvider(widget.conversationId),
                ),
              ),
              data: (messages) {
                if (messages.isEmpty) {
                  return Center(child: Text(l10n.chatEmpty));
                }
                // First time we get a non-empty list, jump to the most recent
                // message instead of waiting for the user to scroll. Subsequent
                // updates animate via the `ref.listen` above.
                if (!_didInitialScroll) {
                  _didInitialScroll = true;
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => _jumpToBottom(),
                  );
                }
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isOwn = message.senderId == currentUserId;
                    final participant = _findParticipant(
                      participants,
                      message.senderId,
                    );
                    return _MessageBubble(
                      message: message,
                      participant: participant,
                      isOwn: isOwn,
                      showRoleBadge: isGroup,
                      l10n: l10n,
                    );
                  },
                );
              },
            ),
          ),
          if (isShowQuickReplies)
            _QuickReplies(
              replies: [
                l10n.chatQuickReplyGreeting,
                l10n.chatQuickReplyStillAvailable,
              ],
              enabled: !_sending,
              onTap: _sendText,
            ),
          _Composer(
            controller: _composerController,
            enabled: !_sending,
            onSend: _send,
            l10n: l10n,
          ),
        ],
      ),
    );
  }

  ConversationParticipantModel? _findParticipant(
    List<ConversationParticipantModel> participants,
    String userId,
  ) {
    for (final p in participants) {
      if (p.userId == userId) return p;
    }
    return null;
  }
}

class _ChatAppBarTitle extends ConsumerWidget {
  const _ChatAppBarTitle({
    required this.conversation,
    required this.participants,
    required this.currentUserId,
    required this.l10n,
  });

  final ConversationModel? conversation;
  final List<ConversationParticipantModel> participants;
  final String? currentUserId;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final otherName = _otherParticipantName();
    final deviceId = conversation?.deviceId;
    final deviceTitle = deviceId == null
        ? null
        : ref
              .watch(deviceDetailProvider(deviceId))
              .maybeWhen(data: (device) => device.title, orElse: () => null);

    final primary = otherName ?? l10n.chatTitle;
    final subtitle = deviceTitle;

    if (subtitle == null || subtitle.isEmpty) {
      return Text(primary);
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(primary, maxLines: 1, overflow: TextOverflow.ellipsis),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  String? _otherParticipantName() {
    if (participants.isEmpty || currentUserId == null) return null;
    final others = participants
        .where((p) => p.userId != currentUserId)
        .toList();
    if (others.isEmpty) return null;
    if (others.length == 1) return others.first.user?.name;
    return others.map((p) => p.user?.name).whereType<String>().join(', ');
  }
}

class _SafeTradingBanner extends StatefulWidget {
  const _SafeTradingBanner({
    required this.request,
    required this.canCreate,
    required this.loading,
    required this.onCreate,
    required this.l10n,
  });

  final SafeTradingRequestModel? request;
  final bool canCreate;
  final bool loading;
  final VoidCallback onCreate;
  final AppLocalizations l10n;

  @override
  State<_SafeTradingBanner> createState() => _SafeTradingBannerState();
}

class _SafeTradingBannerState extends State<_SafeTradingBanner> {
  bool _expanded = true;

  Future<void> _showLearnMore(BuildContext context) {
    return showWebViewSheet(
      context,
      url: AppConstants.safeTradingLearnMoreUrl,
      title: widget.l10n.chatSafeTradingLearnMoreTitle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = widget.l10n;
    final status = widget.request?.status;
    final color = status == null
        ? theme.colorScheme.primary
        : _statusColor(theme, status);
    final icon = status == null ? Icons.shield_outlined : _statusIcon(status);
    final title = status == null
        ? l10n.chatRequestSafeTrading
        : _statusLabel(status, l10n);
    final subtitle = status == null
        ? l10n.chatRequestSafeTradingSubtitle
        : _statusDescription(status, l10n);

    return Material(
      color: color.withValues(alpha: 0.14),
      child: InkWell(
        onTap: widget.canCreate
            ? null
            : () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),

                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                alignment: Alignment.topLeft,
                child: _expanded || widget.canCreate
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(26, 2, 4, 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (widget.canCreate) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () => _showLearnMore(context),
                                    child: Text(l10n.chatLearnMore),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton(
                                    onPressed: widget.loading
                                        ? null
                                        : widget.onCreate,
                                    child: widget.loading
                                        ? const SizedBox(
                                            height: 14,
                                            width: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Text(
                                            l10n.chatRequestSafeTradingConfirmAction,
                                          ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _statusLabel(SafeTradingStatus status, AppLocalizations l10n) {
  switch (status) {
    case SafeTradingStatus.pending:
      return l10n.safeTradingStatusPending;
    case SafeTradingStatus.accepted:
      return l10n.safeTradingStatusAccepted;
    case SafeTradingStatus.paymentVerified:
      return l10n.safeTradingStatusPaymentVerified;
    case SafeTradingStatus.deliveryVerified:
      return l10n.safeTradingStatusDeliveryVerified;
    case SafeTradingStatus.completed:
      return l10n.safeTradingStatusCompleted;
    case SafeTradingStatus.rejected:
      return l10n.safeTradingStatusRejected;
    case SafeTradingStatus.disputed:
      return l10n.safeTradingStatusDisputed;
  }
}

String _statusDescription(SafeTradingStatus status, AppLocalizations l10n) {
  switch (status) {
    case SafeTradingStatus.pending:
      return l10n.safeTradingStatusPendingDesc;
    case SafeTradingStatus.accepted:
      return l10n.safeTradingStatusAcceptedDesc;
    case SafeTradingStatus.paymentVerified:
      return l10n.safeTradingStatusPaymentVerifiedDesc;
    case SafeTradingStatus.deliveryVerified:
      return l10n.safeTradingStatusDeliveryVerifiedDesc;
    case SafeTradingStatus.completed:
      return l10n.safeTradingStatusCompletedDesc;
    case SafeTradingStatus.rejected:
      return l10n.safeTradingStatusRejectedDesc;
    case SafeTradingStatus.disputed:
      return l10n.safeTradingStatusDisputedDesc;
  }
}

IconData _statusIcon(SafeTradingStatus status) {
  switch (status) {
    case SafeTradingStatus.pending:
      return Icons.hourglass_bottom;
    case SafeTradingStatus.accepted:
      return Icons.how_to_reg;
    case SafeTradingStatus.paymentVerified:
      return Icons.payments_outlined;
    case SafeTradingStatus.deliveryVerified:
      return Icons.local_shipping_outlined;
    case SafeTradingStatus.completed:
      return Icons.check_circle;
    case SafeTradingStatus.rejected:
      return Icons.cancel_outlined;
    case SafeTradingStatus.disputed:
      return Icons.warning_amber_rounded;
  }
}

Color _statusColor(ThemeData theme, SafeTradingStatus status) {
  final scheme = theme.colorScheme;
  switch (status) {
    case SafeTradingStatus.pending:
    case SafeTradingStatus.accepted:
    case SafeTradingStatus.paymentVerified:
    case SafeTradingStatus.deliveryVerified:
      return scheme.primary;
    case SafeTradingStatus.completed:
      return scheme.tertiary;
    case SafeTradingStatus.rejected:
    case SafeTradingStatus.disputed:
      return scheme.error;
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.participants, required this.l10n});

  final List<ConversationParticipantModel> participants;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        child: Row(
          children: [
            Icon(
              Icons.shield_outlined,
              size: 16,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.chatSafeTradingActive,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            _StackedParticipantAvatars(participants: participants),
          ],
        ),
      ),
    );
  }
}

class _StackedParticipantAvatars extends StatelessWidget {
  const _StackedParticipantAvatars({required this.participants});

  final List<ConversationParticipantModel> participants;

  @override
  Widget build(BuildContext context) {
    if (participants.isEmpty) return const SizedBox.shrink();
    const avatarSize = 24.0;
    const overlap = 8.0;
    final step = avatarSize - overlap;
    final width = avatarSize + (participants.length - 1) * step;
    final theme = Theme.of(context);
    final ringBg = theme.colorScheme.primaryContainer;

    return SizedBox(
      width: width,
      height: avatarSize,
      child: Stack(
        children: [
          for (var i = 0; i < participants.length; i++)
            Positioned(
              left: i * step,
              child: Tooltip(
                message: participants[i].user?.name ?? '—',
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: ringBg, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: _roleRingColor(
                          participants[i].role,
                        ).withValues(alpha: 0.6),
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: _Avatar(
                    url: participants[i].user?.avatarUrl,
                    name: participants[i].user?.name ?? '—',
                    size: avatarSize - 4,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _roleRingColor(ParticipantRole role) {
    return switch (role) {
      ParticipantRole.buyer => Colors.blue,
      ParticipantRole.seller => Colors.green,
      ParticipantRole.admin => Colors.deepPurple,
    };
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.name, this.size = 32});

  final String? url;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (url == null || url!.isEmpty) {
      final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: theme.colorScheme.secondaryContainer,
        child: Text(
          initial,
          style: TextStyle(
            color: theme.colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.bold,
            fontSize: size * 0.42,
          ),
        ),
      );
    }
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, _) =>
            Container(width: size, height: size, color: Colors.black12),
        errorWidget: (_, _, _) => CircleAvatar(
          radius: size / 2,
          child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role, required this.l10n});

  final ParticipantRole role;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (role) {
      ParticipantRole.buyer => (Colors.blue, l10n.chatRoleBuyer),
      ParticipantRole.seller => (Colors.green, l10n.chatRoleSeller),
      ParticipantRole.admin => (Colors.deepPurple, l10n.chatRoleAdmin),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.participant,
    required this.isOwn,
    required this.showRoleBadge,
    required this.l10n,
  });

  final MessageModel message;
  final ConversationParticipantModel? participant;
  final bool isOwn;
  final bool showRoleBadge;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAdmin = participant?.role == ParticipantRole.admin;
    final bubbleColor = isOwn
        ? theme.colorScheme.primaryContainer
        : isAdmin
        ? theme.colorScheme.tertiaryContainer
        : theme.colorScheme.surfaceContainerHighest;
    final textColor = isOwn
        ? theme.colorScheme.onPrimaryContainer
        : isAdmin
        ? theme.colorScheme.onTertiaryContainer
        : theme.colorScheme.onSurface;

    final displayName = isOwn ? l10n.chatYou : (participant?.user?.name ?? '—');
    final timestamp = DateFormat.jm(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(message.createdAt.toLocal());

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isOwn
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isOwn) ...[
            _Avatar(
              url: participant?.user?.avatarUrl,
              name: participant?.user?.name ?? '—',
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isOwn
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      displayName,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (showRoleBadge && participant != null) ...[
                      const SizedBox(width: 6),
                      _RoleBadge(role: participant!.role, l10n: l10n),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Column(
                  crossAxisAlignment: isOwn
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    if (message.hasImage)
                      _MessageImage(
                        url: message.imageUrl!,
                        maxWidth: MediaQuery.of(context).size.width * 0.72,
                      ),
                    if (message.hasImage && message.hasText)
                      const SizedBox(height: 4),
                    if (message.hasText)
                      Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.72,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: bubbleColor,
                          borderRadius: BorderRadius.circular(14),
                          border: isAdmin
                              ? Border.all(
                                  color: Colors.deepPurple.withValues(
                                    alpha: 0.4,
                                  ),
                                  width: 1,
                                )
                              : null,
                        ),
                        child: Text(
                          message.content!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: textColor,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  timestamp,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageImage extends StatelessWidget {
  const _MessageImage({required this.url, required this.maxWidth});

  final String url;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openFullScreen(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: 280),
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            placeholder: (_, _) => Container(
              width: maxWidth,
              height: 180,
              color: Colors.black12,
              alignment: Alignment.center,
              child: const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            errorWidget: (_, _, _) => Container(
              width: maxWidth,
              height: 180,
              color: Colors.black12,
              alignment: Alignment.center,
              child: const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
      ),
    );
  }

  void _openFullScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _ImageViewerScreen(url: url),
      ),
    );
  }
}

class _ImageViewerScreen extends StatelessWidget {
  const _ImageViewerScreen({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: InteractiveViewer(
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.contain,
            placeholder: (_, _) => const CircularProgressIndicator(),
            errorWidget: (_, _, _) =>
                const Icon(Icons.broken_image_outlined, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _QuickReplies extends StatelessWidget {
  const _QuickReplies({
    required this.replies,
    required this.enabled,
    required this.onTap,
  });

  final List<String> replies;
  final bool enabled;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final reply in replies) ...[
              ActionChip(
                label: Text(reply),
                onPressed: enabled ? () => onTap(reply) : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                backgroundColor: theme.colorScheme.primary,
                labelStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.surface,
                  fontWeight: FontWeight.w500,
                ),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.enabled,
    required this.onSend,
    required this.l10n,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(
            top: BorderSide(color: theme.dividerColor, width: 0.5),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: enabled,
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText: l10n.chatMessageHint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: enabled ? onSend : null,
              icon: enabled
                  ? const Icon(Icons.send)
                  : const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
              tooltip: l10n.chatSend,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      ),
    );
  }
}
