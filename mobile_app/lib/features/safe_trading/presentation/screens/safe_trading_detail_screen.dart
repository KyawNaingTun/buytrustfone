import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/safe_trading_repository.dart';
import '../../domain/models/safe_trading_model.dart';

class SafeTradingDetailScreen extends ConsumerWidget {
  const SafeTradingDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestAsync = ref.watch(safeTradingRequestProvider(id));

    return Scaffold(
      appBar: AppBar(title: const Text('Safe Trading')),
      body: requestAsync.when(
        data: (request) => _SafeTradingBody(request: request),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorView(
          message: 'Could not load this request.\n$error',
          onRetry: () => ref.invalidate(safeTradingRequestProvider(id)),
        ),
      ),
    );
  }
}

class _SafeTradingBody extends StatelessWidget {
  const _SafeTradingBody({required this.request});

  final SafeTradingRequestModel request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOffPath = request.status == SafeTradingStatus.disputed ||
        request.status == SafeTradingStatus.rejected;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _StatusHeader(status: request.status),
        const SizedBox(height: 24),
        Text('Trade progress', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        _StatusTimeline(request: request),
        if (isOffPath) ...[
          const SizedBox(height: 16),
          _TerminalBanner(status: request.status),
        ],
        const SizedBox(height: 24),
        Text('Details', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        _MetaRow(label: 'Request', value: request.id),
        _MetaRow(label: 'Opened', value: _formatDate(request.createdAt)),
        if (request.adminId != null)
          _MetaRow(label: 'Admin', value: request.adminId!),
      ],
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({required this.status});

  final SafeTradingStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              _statusIcon(status),
              size: 32,
              color: _statusColor(context, status),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Current status', style: theme.textTheme.labelMedium),
                  const SizedBox(height: 2),
                  Text(
                    _statusLabel(status),
                    style: theme.textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({required this.request});

  final SafeTradingRequestModel request;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < safeTradingTimelineSteps.length; i++)
          _TimelineTile(
            step: safeTradingTimelineSteps[i],
            request: request,
            isFirst: i == 0,
            isLast: i == safeTradingTimelineSteps.length - 1,
          ),
      ],
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({
    required this.step,
    required this.request,
    required this.isFirst,
    required this.isLast,
  });

  final SafeTradingStatus step;
  final SafeTradingRequestModel request;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reached = request.isStepReached(step);
    final isCurrent = request.status == step;
    final activeColor = theme.colorScheme.primary;
    final inactiveColor = theme.colorScheme.outlineVariant;
    final lineColor = reached ? activeColor : inactiveColor;
    final timestamp = request.timestampFor(step);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: 2,
                    color: isFirst ? Colors.transparent : lineColor,
                  ),
                ),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: reached ? activeColor : theme.colorScheme.surface,
                    border: Border.all(color: lineColor, width: 2),
                  ),
                  child: reached
                      ? Icon(
                          Icons.check,
                          size: 14,
                          color: theme.colorScheme.onPrimary,
                        )
                      : null,
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast ? Colors.transparent : lineColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _statusLabel(step),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight:
                          isCurrent ? FontWeight.w700 : FontWeight.w500,
                      color: reached
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _statusDescription(step),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (timestamp != null && reached) ...[
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(timestamp),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: activeColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TerminalBanner extends StatelessWidget {
  const _TerminalBanner({required this.status});

  final SafeTradingStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDisputed = status == SafeTradingStatus.disputed;
    final background = isDisputed
        ? theme.colorScheme.errorContainer
        : theme.colorScheme.surfaceContainerHighest;
    final foreground = isDisputed
        ? theme.colorScheme.onErrorContainer
        : theme.colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isDisputed ? Icons.warning_amber_rounded : Icons.cancel_outlined,
            color: foreground,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isDisputed
                  ? 'This trade is under dispute. An admin is reviewing it.'
                  : 'This request was rejected by an admin.',
              style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

String _statusLabel(SafeTradingStatus status) {
  switch (status) {
    case SafeTradingStatus.pending:
      return 'Pending';
    case SafeTradingStatus.accepted:
      return 'Accepted by admin';
    case SafeTradingStatus.paymentVerified:
      return 'Payment verified';
    case SafeTradingStatus.deliveryVerified:
      return 'Delivery verified';
    case SafeTradingStatus.completed:
      return 'Completed';
    case SafeTradingStatus.rejected:
      return 'Rejected';
    case SafeTradingStatus.disputed:
      return 'Disputed';
  }
}

String _statusDescription(SafeTradingStatus status) {
  switch (status) {
    case SafeTradingStatus.pending:
      return 'Waiting for an admin to review your request.';
    case SafeTradingStatus.accepted:
      return 'An admin has joined the chat to assist with the trade.';
    case SafeTradingStatus.paymentVerified:
      return "The buyer's payment has been received and verified.";
    case SafeTradingStatus.deliveryVerified:
      return 'The device has been delivered and confirmed.';
    case SafeTradingStatus.completed:
      return 'Trade completed successfully. Funds released to the seller.';
    case SafeTradingStatus.rejected:
      return 'The request was rejected.';
    case SafeTradingStatus.disputed:
      return 'A dispute has been raised on this trade.';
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

Color _statusColor(BuildContext context, SafeTradingStatus status) {
  final scheme = Theme.of(context).colorScheme;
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

String _formatDate(DateTime date) {
  return DateFormat('MMM d, y · h:mm a').format(date);
}
