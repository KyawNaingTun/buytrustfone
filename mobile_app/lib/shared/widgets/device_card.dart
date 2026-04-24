import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../features/devices/domain/models/device_model.dart';
import '../../l10n/generated/app_localizations.dart';

class DeviceCard extends StatelessWidget {
  const DeviceCard({
    super.key,
    required this.device,
    required this.onTap,
    this.showStatusBadge = false,
    this.trailing,
  });

  final DeviceModel device;
  final VoidCallback onTap;
  final bool showStatusBadge;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final price = NumberFormat.currency(symbol: '\$', decimalDigits: 0)
        .format(device.price);
    final primaryImage = _primaryImageUrl();

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 110,
                child: primaryImage == null
                    ? Container(
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: const Icon(Icons.smartphone, size: 40),
                      )
                    : CachedNetworkImage(
                        imageUrl: primaryImage,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => const ColoredBox(
                          color: Colors.black12,
                        ),
                        errorWidget: (_, _, _) => const Icon(Icons.error),
                      ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        device.title,
                        style: theme.textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      if (device.brand != null || device.model != null)
                        Text(
                          [
                            device.brand?.name,
                            device.model,
                            if (device.year != null) device.year.toString(),
                          ].whereType<String>().join(' · '),
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            price,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          if (device.condition != null)
                            _Chip(label: device.condition!.name),
                          if (showStatusBadge) ...[
                            const SizedBox(width: 6),
                            _StatusBadge(status: device.status),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (trailing != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Center(child: trailing),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String? _primaryImageUrl() {
    if (device.images.isEmpty) return null;
    final primary = device.images.firstWhere(
      (i) => i.isPrimary,
      orElse: () => device.images.first,
    );
    return primary.url;
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSecondaryContainer,
        ),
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
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
