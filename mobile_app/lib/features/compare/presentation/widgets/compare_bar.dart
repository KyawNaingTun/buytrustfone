import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../devices/domain/models/device_model.dart';
import '../../domain/providers/compare_provider.dart';

/// Sticky bar shown above the bottom navigation when the user has at least
/// one device queued for comparison. Disappears entirely when the queue is
/// empty so it never takes up space unprompted.
class CompareBar extends ConsumerWidget {
  const CompareBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(compareProvider);
    if (devices.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final canCompare = devices.length == CompareNotifier.maxDevices;

    return Material(
      color: theme.colorScheme.surface,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    _Slot(device: devices.isNotEmpty ? devices[0] : null),
                    const SizedBox(width: 8),
                    _Slot(device: devices.length > 1 ? devices[1] : null),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: canCompare ? () => context.push('/compare') : null,
                icon: const Icon(Icons.compare_arrows, size: 18),
                label: Text(
                  canCompare
                      ? l10n.compareActionCompare
                      : l10n.compareSelectMore,
                ),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
              IconButton(
                tooltip: l10n.compareClearAll,
                onPressed: () => ref.read(compareProvider.notifier).clear(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slot extends ConsumerWidget {
  const _Slot({required this.device});

  final DeviceModel? device;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: theme.colorScheme.outlineVariant,
            width: 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: device == null
            ? _EmptySlot()
            : _FilledSlot(
                device: device!,
                onRemove: () =>
                    ref.read(compareProvider.notifier).remove(device!.id),
              ),
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Icon(
          Icons.add_circle_outline,
          size: 18,
          color: theme.colorScheme.outline,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            l10n.compareEmptySlot,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ),
      ],
    );
  }
}

class _FilledSlot extends StatelessWidget {
  const _FilledSlot({required this.device, required this.onRemove});

  final DeviceModel device;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = _primaryImageUrl(device);
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            width: 32,
            height: 32,
            child: imageUrl == null
                ? Container(
                    color: theme.colorScheme.surfaceContainer,
                    child: const Icon(Icons.smartphone, size: 18),
                  )
                : CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, _) =>
                        const ColoredBox(color: Colors.black12),
                    errorWidget: (_, _, _) =>
                        const Icon(Icons.error, size: 16),
                  ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            device.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        InkWell(
          onTap: onRemove,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Icon(
              Icons.close,
              size: 16,
              color: theme.colorScheme.outline,
            ),
          ),
        ),
      ],
    );
  }

  String? _primaryImageUrl(DeviceModel device) {
    if (device.images.isEmpty) return null;
    final primary = device.images.firstWhere(
      (i) => i.isPrimary,
      orElse: () => device.images.first,
    );
    return primary.url;
  }
}
