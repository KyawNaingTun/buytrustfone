import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/locale/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/device_card.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_prompt_sheet.dart';
import '../../../devices/domain/models/device_model.dart';
import '../../data/saved_devices_repository.dart';
import '../../domain/providers/saved_devices_provider.dart';

/// Streams the saved-device-ids set, then re-fetches the full device records
/// when that set changes (so adding/removing a save updates the grid).
final _savedDevicesListProvider = FutureProvider.autoDispose<List<DeviceModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  // Re-run whenever the saved-id set changes.
  ref.watch(savedDevicesProvider);
  final lang = ref.watch(langProvider);
  final result = await ref.watch(savedDevicesRepositoryProvider).getSavedDevices(userId: user.id, lang: lang);
  return result.match((failure) => throw failure, (devices) => devices);
});

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedTitle)),
      body: user == null
          ? const _GuestView()
          : RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(_savedDevicesListProvider);
                await ref.read(_savedDevicesListProvider.future);
              },
              child: ref
                  .watch(_savedDevicesListProvider)
                  .when(
                    loading: () => const _LoadingView(),
                    error: (err, _) => _ErrorView(message: err.toString(), onRetry: () => ref.invalidate(_savedDevicesListProvider)),
                    data: (devices) => devices.isEmpty ? const _EmptyView() : _SavedGrid(devices: devices),
                  ),
            ),
    );
  }
}

class _SavedGrid extends StatelessWidget {
  const _SavedGrid({required this.devices});

  final List<DeviceModel> devices;

  @override
  Widget build(BuildContext context) {
    return MasonryGridView.count(
      padding: const EdgeInsets.all(12),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      itemCount: devices.length,
      itemBuilder: (context, i) {
        final device = devices[i];
        return DeviceCard(device: device, onTap: () => context.push('/devices/${device.id}'));
      },
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      // Need a scrollable child for RefreshIndicator's pull gesture.
      children: const [
        SizedBox(height: 120),
        Center(child: CircularProgressIndicator()),
      ],
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return ListView(
      // Allow RefreshIndicator to fire on pull.
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 96),
          child: Column(
            children: [
              Icon(Icons.favorite_border, size: 48, color: theme.colorScheme.outline),
              const SizedBox(height: 12),
              Text(l10n.savedEmpty, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                l10n.savedEmptyHint,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GuestView extends StatelessWidget {
  const _GuestView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 48),
            const SizedBox(height: 12),
            Text(l10n.authPromptToSaved),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => showAuthPromptSheet(context, reason: l10n.authPromptToSaved),
              child: Text(l10n.authSignIn),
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
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Padding(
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
      ],
    );
  }
}
