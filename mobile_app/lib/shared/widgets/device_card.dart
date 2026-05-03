import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../features/auth/domain/providers/auth_provider.dart';
import '../../features/auth/presentation/widgets/auth_prompt_sheet.dart';
import '../../features/compare/domain/providers/compare_provider.dart';
import '../../features/devices/domain/models/device_model.dart';
import '../../features/saved/domain/providers/saved_devices_provider.dart';
import '../../l10n/generated/app_localizations.dart';

class DeviceCard extends ConsumerWidget {
  const DeviceCard({
    super.key,
    required this.device,
    required this.onTap,
    this.showStatusBadge = false,
    this.showSaveButton = true,
    this.showCompareToggle = false,
    this.trailing,
  });

  final DeviceModel device;
  final VoidCallback onTap;
  final bool showStatusBadge;
  final bool showSaveButton;
  final bool showCompareToggle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final price = l10n.currencyUnit(
      NumberFormat.decimalPattern(l10n.localeName).format(device.price),
    );
    final imageUrl = _primaryImageUrl();
    final isSaved = ref.watch(
      savedDevicesProvider.select((s) => s.contains(device.id)),
    );
    final warranty = device.storeWarrantyMonths > 0
        ? l10n.deviceStoreWarrantyMonths(device.storeWarrantyMonths)
        : null;
    final timeAgo = _formatTimeAgo(l10n, device.createdAt);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AspectRatio(
              aspectRatio: 3 / 3.5,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: imageUrl == null
                        ? Container(
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: const Icon(
                              Icons.photo_album,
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
                    left: 6,
                    top: 6,
                    child: _TimeAgoBadge(label: timeAgo),
                  ),
                  if (device.hasCertificate)
                    Positioned(
                      left: 0,
                      bottom: 0,
                      child: _CertifiedBadge(label: l10n.feedCertifiedBadge),
                    ),
                  if (warranty != null)
                    Positioned(
                      left: 0,
                      bottom: device.hasCertificate ? 18 : 0,
                      child: _WarrantyBadge(
                        label: l10n.feedWarrantyBadge(warranty),
                      ),
                    ),
                  if (showStatusBadge)
                    Positioned(
                      left: 6,
                      bottom: 6,
                      child: _StatusBadge(status: device.status),
                    ),
                  if (trailing != null)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Material(
                        color: theme.colorScheme.surface.withValues(alpha: 0.9),
                        shape: const CircleBorder(),
                        elevation: 1,
                        child: trailing!,
                      ),
                    )
                  else if (showCompareToggle)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: _CompareToggle(device: device),
                    ),
                  if (device.isSold)
                    Positioned.fill(
                      child: _SoldOverlay(label: l10n.deviceSoldOutBadge),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 6, 2, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        device.title,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (trailing == null && showSaveButton)
                      _SaveButton(
                        isSaved: isSaved,
                        tooltip: isSaved
                            ? l10n.feedUnsaveTooltip
                            : l10n.feedSaveTooltip,
                        onPressed: () => _onSavePressed(context, ref),
                      ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  price,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (device.seller != null) ...[
                  const SizedBox(height: 6),
                  _SellerRow(seller: device.seller!),
                ],
              ],
            ),
          ),
        ],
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

  Future<void> _onSavePressed(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final user = ref.read(currentUserProvider);
    if (user == null) {
      final signedIn = await ensureSignedIn(
        context,
        reason: l10n.authPromptToFavorite,
      );
      if (!signedIn) return;
    }
    final result = await ref
        .read(savedDevicesProvider.notifier)
        .toggle(device.id);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(_snackMessage(l10n, result)),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _snackMessage(
    AppLocalizations l10n,
    ({bool nowSaved, String? error}) result,
  ) {
    if (result.error != null) return l10n.savedToggleFailed;
    return result.nowSaved ? l10n.savedToggleAdded : l10n.savedToggleRemoved;
  }

  String _formatTimeAgo(AppLocalizations l10n, DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return l10n.feedTimeJustNow;
    if (diff.inHours < 1) return l10n.feedTimeMinutesAgo(diff.inMinutes);
    if (diff.inDays < 1) return l10n.feedTimeHoursAgo(diff.inHours);
    if (diff.inDays < 7) return l10n.feedTimeDaysAgo(diff.inDays);
    if (diff.inDays < 30) return l10n.feedTimeWeeksAgo(diff.inDays ~/ 7);
    if (diff.inDays < 365) return l10n.feedTimeMonthsAgo(diff.inDays ~/ 30);
    return l10n.feedTimeYearsAgo(diff.inDays ~/ 365);
  }
}

class _TimeAgoBadge extends StatelessWidget {
  const _TimeAgoBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule, size: 11, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CertifiedBadge extends StatelessWidget {
  const _CertifiedBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.green.shade700,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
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
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompareToggle extends ConsumerWidget {
  const _CompareToggle({required this.device});

  final DeviceModel device;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(
      compareProvider.select((d) => d.any((x) => x.id == device.id)),
    );
    return Material(
      color: selected
          ? theme.colorScheme.primary
          : theme.colorScheme.surface.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      elevation: 1,
      child: IconButton(
        tooltip: selected ? l10n.compareRemoveTooltip : l10n.compareAddTooltip,
        iconSize: 16,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints.tightFor(width: 28, height: 28),
        onPressed: () => _onPressed(context, ref),
        icon: Icon(
          selected ? Icons.check : Icons.compare_arrows,
          color: selected
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurface,
        ),
      ),
    );
  }

  void _onPressed(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final result = ref.read(compareProvider.notifier).toggle(device);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final message = switch (result) {
      CompareToggleResult.added => l10n.compareSnackAdded,
      CompareToggleResult.removed => l10n.compareSnackRemoved,
      CompareToggleResult.full => l10n.compareSnackFull,
    };
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({
    required this.isSaved,
    required this.tooltip,
    required this.onPressed,
  });

  final bool isSaved;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onPressed,
      child: Icon(
        isSaved ? Icons.favorite : Icons.favorite_border,
        size: 18,
        color: isSaved ? Colors.redAccent : theme.colorScheme.onSurface,
      ),
    );
  }
}

class _SellerRow extends StatelessWidget {
  const _SellerRow({required this.seller});

  final SellerInfo seller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = seller.name?.trim().isNotEmpty == true ? seller.name! : '—';
    final initial = name == '—' ? '?' : name[0].toUpperCase();
    final hasAvatar = seller.avatarUrl != null && seller.avatarUrl!.isNotEmpty;
    return Row(
      children: [
        SizedBox(
          width: 18,
          height: 18,
          child: hasAvatar
              ? ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: seller.avatarUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, _) =>
                        const ColoredBox(color: Colors.black12),
                    errorWidget: (_, _, _) => _AvatarFallback(initial: initial),
                  ),
                )
              : _AvatarFallback(initial: initial),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (seller.isVerified) ...[
          const SizedBox(width: 4),
          Icon(Icons.verified, size: 12, color: theme.colorScheme.primary),
        ],
      ],
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: theme.colorScheme.onSecondaryContainer,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SoldOverlay extends StatelessWidget {
  const _SoldOverlay({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        color: Colors.black.withValues(alpha: 0.45),
        alignment: Alignment.center,
        child: Transform.rotate(
          angle: -0.20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.red.shade700,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
