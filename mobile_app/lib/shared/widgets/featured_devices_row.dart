import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../features/devices/domain/models/device_model.dart';
import '../../features/devices/domain/providers/device_provider.dart';
import '../../features/saved/domain/providers/saved_devices_provider.dart';
import '../../l10n/generated/app_localizations.dart';

class FeaturedDevicesRow extends ConsumerWidget {
  const FeaturedDevicesRow({super.key, required this.onTapDevice, this.maxItems = 10});

  final void Function(DeviceModel device) onTapDevice;
  final int maxItems;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final asyncDevices = ref.watch(activeDevicesProvider);

    return asyncDevices.when(
      loading: () => const SizedBox(height: 280, child: Center(child: CircularProgressIndicator())),
      error: (_, _) => const SizedBox.shrink(),
      data: (devices) {
        if (devices.isEmpty) return const SizedBox.shrink();
        final featured = devices.take(maxItems).toList();
        return _Section(
          title: l10n.feedFeaturedTitle,
          subtitle: l10n.feedFeaturedSubtitle,
          children: featured.map((d) => _FeaturedCard(device: d, onTap: () => onTapDevice(d))).toList(),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.subtitle, required this.children});

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 8, 0, 4),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          SizedBox(
            height: 340,
            child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: children.length, separatorBuilder: (_, _) => const SizedBox(width: 12), itemBuilder: (_, i) => children[i]),
          ),
        ],
      ),
    );
  }
}

class _FeaturedCard extends ConsumerWidget {
  const _FeaturedCard({required this.device, required this.onTap});

  final DeviceModel device;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final price = NumberFormat.currency(symbol: '\MMK ', decimalDigits: 0).format(device.price);
    final imageUrl = _primaryImageUrl();
    final isSaved = ref.watch(savedDevicesProvider.select((s) => s.contains(device.id)));

    return SizedBox(
      width: 160,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 3 / 4,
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
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: _SaveButton(isSaved: isSaved, tooltip: isSaved ? l10n.feedUnsaveTooltip : l10n.feedSaveTooltip, onPressed: () => ref.read(savedDevicesProvider.notifier).toggle(device.id)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                  const SizedBox(height: 4),
                  Text(
                    price,
                    style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                  ),
                  if (_warrantyDuration(l10n) != null) ...[const SizedBox(height: 4), _WarrantyBadge(label: l10n.feedWarrantyBadge(_warrantyDuration(l10n)!))],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _primaryImageUrl() {
    if (device.images.isEmpty) return null;
    final primary = device.images.firstWhere((i) => i.isPrimary, orElse: () => device.images.first);
    return primary.url;
  }

  String? _warrantyDuration(AppLocalizations l10n) {
    return device.storeWarrantyMonths > 0 ? l10n.deviceStoreWarrantyMonths(device.storeWarrantyMonths) : null;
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
    final theme = Theme.of(context);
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
        constraints: const BoxConstraints.tightFor(width: 20, height: 20),
        onPressed: onPressed,
        icon: Icon(isSaved ? Icons.favorite : Icons.favorite_border, color: isSaved ? Colors.redAccent : theme.colorScheme.onSurface),
      ),
    );
  }
}
