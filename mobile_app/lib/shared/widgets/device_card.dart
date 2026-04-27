import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../features/auth/domain/providers/auth_provider.dart';
import '../../features/auth/presentation/widgets/auth_prompt_sheet.dart';
import '../../features/devices/domain/models/device_model.dart';
import '../../features/saved/domain/providers/saved_devices_provider.dart';
import '../../l10n/generated/app_localizations.dart';

class DeviceCard extends ConsumerWidget {
  const DeviceCard({super.key, required this.device, required this.onTap, this.showStatusBadge = false, this.showSaveButton = true, this.trailing});

  final DeviceModel device;
  final VoidCallback onTap;
  final bool showStatusBadge;
  final bool showSaveButton;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final price = l10n.currencyUnit(NumberFormat.decimalPattern(l10n.localeName).format(device.price));
    final imageUrl = _primaryImageUrl();
    final isSaved = ref.watch(savedDevicesProvider.select((s) => s.contains(device.id)));
    final warranty = device.storeWarrantyMonths > 0 ? l10n.deviceStoreWarrantyMonths(device.storeWarrantyMonths) : null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 5,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: imageUrl == null
                        ? Container(
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: const Icon(Icons.photo_album, size: 40, color: Colors.grey),
                          )
                        : CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (_, _) => const ColoredBox(color: Colors.black12),
                            errorWidget: (_, _, _) => const Icon(Icons.error),
                          ),
                  ),
                  if (device.hasCertificate) Positioned(left: 6, top: 6, child: _CertifiedBadge(label: l10n.feedCertifiedBadge)),
                  if (showStatusBadge) Positioned(left: 6, bottom: 6, child: _StatusBadge(status: device.status)),
                  if (trailing != null)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Material(color: theme.colorScheme.surface.withValues(alpha: 0.9), shape: const CircleBorder(), elevation: 1, child: trailing!),
                    )
                  else if (showSaveButton)
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: _SaveButton(isSaved: isSaved, tooltip: isSaved ? l10n.feedUnsaveTooltip : l10n.feedSaveTooltip, onPressed: () => _onSavePressed(context, ref)),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(2, 6, 2, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (device.brand != null)
                    Text(
                      device.brand!.name,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  Text(
                    device.title,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    price,
                    style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                  ),
                  if (warranty != null) ...[const SizedBox(height: 4), _WarrantyBadge(label: l10n.feedWarrantyBadge(warranty))],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _primaryImageUrl() {
    if (device.images.isEmpty) return null;
    final primary = device.images.firstWhere((i) => i.isPrimary, orElse: () => device.images.first);
    return primary.url;
  }

  Future<void> _onSavePressed(BuildContext context, WidgetRef ref) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      final l10n = AppLocalizations.of(context);
      final signedIn = await ensureSignedIn(context, reason: l10n.authPromptToFavorite);
      if (!signedIn) return;
    }
    await ref.read(savedDevicesProvider.notifier).toggle(device.id);
  }
}

class _CertifiedBadge extends StatelessWidget {
  const _CertifiedBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.green.shade700, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.3),
          ),
        ],
      ),
    );
  }
}

class _WarrantyBadge extends StatelessWidget {
  const _WarrantyBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final color = Colors.blue.shade700;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shield_outlined, size: 12, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.isSaved, required this.tooltip, required this.onPressed});

  final bool isSaved;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      elevation: 1,
      child: IconButton(
        tooltip: tooltip,
        iconSize: 18,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints.tightFor(width: 28, height: 28),
        onPressed: onPressed,
        icon: Icon(isSaved ? Icons.favorite : Icons.favorite_border, color: isSaved ? Colors.redAccent : theme.colorScheme.onSurface),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (color, label) = switch (status) {
      'active' => (Colors.green, l10n.statusActive),
      'sold' => (Colors.blueGrey, l10n.statusSold),
      'rejected' => (Colors.red, l10n.statusRejected),
      _ => (Colors.orange, l10n.statusPending),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.95), borderRadius: BorderRadius.circular(10)),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
