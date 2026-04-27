import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

class _MyDevicesList extends ConsumerWidget {
  const _MyDevicesList({required this.sellerId});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(devicesBySellerProvider(sellerId));
    final l10n = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(devicesBySellerProvider(sellerId)),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => ListView(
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
              child: Text(err.toString(), textAlign: TextAlign.center),
            ),
            const SizedBox(height: 16),
            Center(
              child: FilledButton(
                onPressed: () =>
                    ref.invalidate(devicesBySellerProvider(sellerId)),
                child: Text(l10n.retry),
              ),
            ),
          ],
        ),
        data: (devices) {
          if (devices.isEmpty) return const _EmptyState();
          final grouped = _groupByStatus(devices);
          return CustomScrollView(
            slivers: [
              for (final status in _statusOrder)
                if (grouped[status]?.isNotEmpty ?? false) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Text(
                        _statusTitle(l10n, status),
                        style:
                            Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.55,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final d = grouped[status]![index];
                          return DeviceCard(
                            device: d,
                            showStatusBadge: true,
                            onTap: () => context.push('/devices/${d.id}'),
                            trailing: PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert, size: 18),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints.tightFor(
                                width: 28,
                                height: 28,
                              ),
                              itemBuilder: (_) => [
                                if (d.status == 'active' ||
                                    d.status == 'pending')
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text(l10n.myDevicesEdit),
                                  ),
                                if (d.status == 'active')
                                  PopupMenuItem(
                                    value: 'mark_sold',
                                    child: Text(l10n.myDevicesMarkSold),
                                  ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text(l10n.delete),
                                ),
                              ],
                              onSelected: (value) =>
                                  _onAction(context, ref, d, value),
                            ),
                          );
                        },
                        childCount: grouped[status]!.length,
                      ),
                    ),
                  ),
                ],
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        },
      ),
    );
  }

  static const _statusOrder = ['active', 'pending', 'sold', 'rejected'];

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
    WidgetRef ref,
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
          result.getOrElse(
            (failure) => throw AppException(failure.message),
          );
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
          result.getOrElse(
            (failure) => throw AppException(failure.message),
          );
      }
      ref.invalidate(devicesBySellerProvider(sellerId));
      ref.invalidate(activeDevicesProvider);
    } on AppException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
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
