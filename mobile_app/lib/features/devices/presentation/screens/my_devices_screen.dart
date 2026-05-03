import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/locale/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/device_card.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_prompt_sheet.dart';
import '../../domain/models/device_model.dart';
import '../../domain/providers/device_provider.dart';

class MyDevicesScreen extends ConsumerWidget {
  const MyDevicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myDevicesTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.myDevicesNewListing,
            onPressed: () => context.push('/devices/create'),
          ),
        ],
      ),
      body: user == null
          ? const _SignInPrompt()
          : _MyDevicesList(sellerId: user.id),
    );
  }
}

enum _ViewMode { manage, preview }

class _MyDevicesList extends ConsumerStatefulWidget {
  const _MyDevicesList({required this.sellerId});

  final String sellerId;

  @override
  ConsumerState<_MyDevicesList> createState() => _MyDevicesListState();
}

class _MyDevicesListState extends ConsumerState<_MyDevicesList> {
  _ViewMode _mode = _ViewMode.manage;

  static const _statusOrder = ['active', 'pending', 'sold', 'rejected'];

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(devicesBySellerProvider(widget.sellerId));
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SegmentedButton<_ViewMode>(
              segments: [
                ButtonSegment(
                  value: _ViewMode.manage,
                  icon: const Icon(Icons.tune, size: 18),
                  label: Text(l10n.myDevicesViewManage),
                ),
                ButtonSegment(
                  value: _ViewMode.preview,
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: Text(l10n.myDevicesViewPreview),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
              showSelectedIcon: false,
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(devicesBySellerProvider(widget.sellerId)),
            child: async.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => _ErrorList(
                message: err.toString(),
                onRetry: () =>
                    ref.invalidate(devicesBySellerProvider(widget.sellerId)),
              ),
              data: (devices) {
                if (devices.isEmpty) return const _EmptyState();
                final grouped = _groupByStatus(devices);
                return CustomScrollView(
                  slivers: [
                    for (final status in _statusOrder)
                      if (grouped[status]?.isNotEmpty ?? false) ...[
                        SliverToBoxAdapter(
                          child: _SectionHeader(
                            title: _statusTitle(l10n, status),
                            count: grouped[status]!.length,
                          ),
                        ),
                        if (_mode == _ViewMode.manage)
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            sliver: SliverList.separated(
                              itemCount: grouped[status]!.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final d = grouped[status]![index];
                                return _SellerDeviceRow(
                                  device: d,
                                  onTap: () => context.push('/devices/${d.id}'),
                                  onAction: (action) =>
                                      _onAction(context, d, action),
                                );
                              },
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            sliver: SliverMasonryGrid.count(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childCount: grouped[status]!.length,
                              itemBuilder: (context, index) {
                                final d = grouped[status]![index];
                                return DeviceCard(
                                  device: d,
                                  showSaveButton: false,
                                  onTap: () => context.push('/devices/${d.id}'),
                                );
                              },
                            ),
                          ),
                      ],
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Map<String, List<DeviceModel>> _groupByStatus(List<DeviceModel> devices) {
    final map = <String, List<DeviceModel>>{};
    for (final d in devices) {
      map.putIfAbsent(d.status, () => []).add(d);
    }
    return map;
  }

  String _statusTitle(AppLocalizations l10n, String status) {
    return switch (status) {
      'active' => l10n.myDevicesSectionActive,
      'pending' => l10n.myDevicesSectionPending,
      'sold' => l10n.myDevicesSectionSold,
      'rejected' => l10n.myDevicesSectionRejected,
      _ => status,
    };
  }

  Future<void> _onAction(
    BuildContext context,
    DeviceModel device,
    String action,
  ) async {
    final repo = ref.read(deviceRepositoryProvider);
    final lang = ref.read(langProvider);
    final l10n = AppLocalizations.of(context);
    try {
      switch (action) {
        case 'edit':
          context.push('/devices/${device.id}/edit');
          return;
        case 'mark_sold':
          final result = await repo.updateDeviceStatus(
            id: device.id,
            status: 'sold',
            lang: lang,
          );
          result.getOrElse((failure) => throw AppException(failure.message));
        case 'delete':
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l10n.myDevicesDeleteTitle),
              content: Text(l10n.myDevicesDeleteConfirm),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l10n.delete),
                ),
              ],
            ),
          );
          if (confirmed != true) return;
          final result = await repo.deleteDevice(device.id);
          result.getOrElse((failure) => throw AppException(failure.message));
      }
      ref.invalidate(devicesBySellerProvider(widget.sellerId));
      ref.invalidate(activeDevicesProvider);
    } on AppException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '·  $count',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SellerDeviceRow extends StatelessWidget {
  const _SellerDeviceRow({
    required this.device,
    required this.onTap,
    required this.onAction,
  });

  final DeviceModel device;
  final VoidCallback onTap;
  final void Function(String action) onAction;

  String? _primaryImageUrl() {
    if (device.images.isEmpty) return null;
    final primary = device.images.firstWhere(
      (i) => i.isPrimary,
      orElse: () => device.images.first,
    );
    return primary.url;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final imageUrl = _primaryImageUrl();
    final price = l10n.currencyUnit(
      NumberFormat.decimalPattern(l10n.localeName).format(device.price),
    );
    final isActive = device.status == 'active';
    final isPending = device.status == 'pending';

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => onAction('delete'),
                    icon: Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: theme.colorScheme.error,
                    ),
                    label: Text(
                      l10n.delete,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 72,
                      height: 72,
                      child: imageUrl == null
                          ? Container(
                              color: theme.colorScheme.surfaceContainerHighest,
                              child: const Icon(
                                Icons.smartphone_outlined,
                                color: Colors.grey,
                              ),
                            )
                          : CachedNetworkImage(
                              imageUrl: imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (_, _) =>
                                  const ColoredBox(color: Colors.black12),
                              errorWidget: (_, _, _) =>
                                  const Icon(Icons.broken_image_outlined),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          device.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          price,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            _StatusChip(status: device.status),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _listedOn(l10n, device.createdAt),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(height: 1),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (isActive || isPending)
                    TextButton.icon(
                      onPressed: () => onAction('edit'),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: Text(l10n.myDevicesEdit),
                    ),
                  if (isActive)
                    TextButton.icon(
                      onPressed: () => onAction('mark_sold'),
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: Text(l10n.myDevicesMarkSold),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _listedOn(AppLocalizations l10n, DateTime createdAt) {
    final formatted = DateFormat.yMMMd(l10n.localeName).format(createdAt);
    return l10n.deviceListedOn(formatted);
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (color, label) = switch (status) {
      'active' => (Colors.green.shade700, l10n.statusActive),
      'sold' => (Colors.blueGrey.shade600, l10n.statusSold),
      'rejected' => (Colors.red.shade700, l10n.statusRejected),
      _ => (Colors.orange.shade700, l10n.statusPending),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ErrorList extends StatelessWidget {
  const _ErrorList({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      children: [
        const SizedBox(height: 120),
        Icon(
          Icons.error_outline,
          size: 48,
          color: Theme.of(context).colorScheme.error,
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(message, textAlign: TextAlign.center),
        ),
        const SizedBox(height: 16),
        Center(
          child: FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.storefront_outlined, size: 64),
          const SizedBox(height: 12),
          Text(l10n.myDevicesEmpty),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => context.push('/devices/create'),
            icon: const Icon(Icons.add),
            label: Text(l10n.myDevicesListDevice),
          ),
        ],
      ),
    );
  }
}

class _SignInPrompt extends StatelessWidget {
  const _SignInPrompt();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_outline, size: 48),
          const SizedBox(height: 12),
          Text(l10n.authPromptToMyListings),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => showAuthPromptSheet(
              context,
              reason: l10n.authPromptToMyListings,
            ),
            child: Text(l10n.authSignIn),
          ),
        ],
      ),
    );
  }
}
