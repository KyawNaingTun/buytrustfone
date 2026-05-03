import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../devices/domain/models/device_model.dart';
import '../../domain/providers/compare_provider.dart';

class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final devices = ref.watch(compareProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.compareTitle),
        actions: [
          if (devices.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(compareProvider.notifier).clear(),
              child: Text(l10n.compareClearAll),
            ),
        ],
      ),
      body: devices.length < 2
          ? _EmptyState(count: devices.length)
          : _ComparisonView(left: devices[0], right: devices[1]),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.compare_arrows,
              size: 56,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              count == 0 ? l10n.compareEmpty : l10n.compareNeedsTwo,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.compareEmptyHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonView extends ConsumerWidget {
  const _ComparisonView({required this.left, required this.right});

  final DeviceModel left;
  final DeviceModel right;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rows = _buildRows(l10n);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _DeviceHeader(device: left)),
            const SizedBox(width: 12),
            Expanded(child: _DeviceHeader(device: right)),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++)
                  _ComparisonRow(
                    label: rows[i].label,
                    leftValue: rows[i].leftValue,
                    rightValue: rows[i].rightValue,
                    showDivider: i != rows.length - 1,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<_RowData> _buildRows(AppLocalizations l10n) {
    final leftPrice = l10n.currencyUnit(
      NumberFormat.decimalPattern(l10n.localeName).format(left.price),
    );
    final rightPrice = l10n.currencyUnit(
      NumberFormat.decimalPattern(l10n.localeName).format(right.price),
    );
    return [
      _RowData(l10n.comparePrice, leftPrice, rightPrice),
      _RowData(
        l10n.compareBrand,
        left.brand?.name,
        right.brand?.name,
      ),
      _RowData(l10n.compareModel, left.model, right.model),
      _RowData(
        l10n.compareYear,
        left.year?.toString(),
        right.year?.toString(),
      ),
      _RowData(
        l10n.compareCondition,
        left.condition?.name,
        right.condition?.name,
      ),
      _RowData(
        l10n.compareCategory,
        left.category?.name,
        right.category?.name,
      ),
      _RowData(
        l10n.specRam,
        left.specifications?.ram,
        right.specifications?.ram,
      ),
      _RowData(
        l10n.specStorage,
        left.specifications?.storage,
        right.specifications?.storage,
      ),
      _RowData(
        l10n.specProcessor,
        left.specifications?.processor,
        right.specifications?.processor,
      ),
      _RowData(
        l10n.specDisplay,
        left.specifications?.display,
        right.specifications?.display,
      ),
      _RowData(
        l10n.specCamera,
        left.specifications?.camera,
        right.specifications?.camera,
      ),
      _RowData(
        l10n.specBattery,
        left.specifications?.battery,
        right.specifications?.battery,
      ),
      _RowData(
        l10n.deviceStoreWarranty,
        _warrantyLabel(l10n, left.storeWarrantyMonths),
        _warrantyLabel(l10n, right.storeWarrantyMonths),
      ),
      _RowData(
        l10n.deviceCertificate,
        left.hasCertificate
            ? l10n.deviceCertificateAvailable
            : l10n.deviceCertificateNone,
        right.hasCertificate
            ? l10n.deviceCertificateAvailable
            : l10n.deviceCertificateNone,
      ),
      _RowData(
        l10n.deviceFeatures,
        left.features.isEmpty ? null : left.features.join(', '),
        right.features.isEmpty ? null : right.features.join(', '),
      ),
    ];
  }

  String _warrantyLabel(AppLocalizations l10n, int months) {
    if (months <= 0) return l10n.warrantyNone;
    return l10n.deviceStoreWarrantyMonths(months);
  }
}

class _RowData {
  const _RowData(this.label, this.leftValue, this.rightValue);

  final String label;
  final String? leftValue;
  final String? rightValue;
}

class _DeviceHeader extends ConsumerWidget {
  const _DeviceHeader({required this.device});

  final DeviceModel device;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final imageUrl = _primaryImageUrl(device);
    final price = l10n.currencyUnit(
      NumberFormat.decimalPattern(l10n.localeName).format(device.price),
    );

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/devices/${device.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: imageUrl == null
                      ? Container(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: const Icon(
                            Icons.smartphone,
                            size: 40,
                            color: Colors.grey,
                          ),
                        )
                      : CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, _) =>
                              const ColoredBox(color: Colors.black12),
                          errorWidget: (_, _, _) => const Icon(Icons.error),
                        ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Material(
                    color: theme.colorScheme.surface.withValues(alpha: 0.9),
                    shape: const CircleBorder(),
                    elevation: 1,
                    child: IconButton(
                      tooltip: l10n.compareRemoveTooltip,
                      iconSize: 18,
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      constraints:
                          const BoxConstraints.tightFor(width: 28, height: 28),
                      onPressed: () => ref
                          .read(compareProvider.notifier)
                          .remove(device.id),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    device.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    price,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.label,
    required this.leftValue,
    required this.rightValue,
    required this.showDivider,
  });

  final String label;
  final String? leftValue;
  final String? rightValue;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final dash = l10n.compareValueUnknown;
    final same = leftValue != null &&
        rightValue != null &&
        leftValue == rightValue;
    final highlightColor = theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  leftValue ?? dash,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: same ? highlightColor : null,
                    fontWeight: same ? FontWeight.w600 : null,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  rightValue ?? dash,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: same ? highlightColor : null,
                    fontWeight: same ? FontWeight.w600 : null,
                  ),
                ),
              ),
            ],
          ),
          if (showDivider) ...[
            const SizedBox(height: 10),
            Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.6)),
          ],
        ],
      ),
    );
  }
}
