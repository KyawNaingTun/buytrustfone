import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/devices/domain/models/device_model.dart';
import '../../features/devices/domain/providers/device_provider.dart';

class BrandChipsRow extends ConsumerWidget {
  const BrandChipsRow({
    super.key,
    required this.onBrandTap,
    this.height = 104,
    this.avatarSize = 64,
  });

  final ValueChanged<BrandModel> onBrandTap;
  final double height;
  final double avatarSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(brandsProvider);
    return SizedBox(
      height: height,
      child: async.when(
        loading: () => _BrandSkeletonRow(
          avatarSize: avatarSize,
        ),
        error: (_, _) => const SizedBox.shrink(),
        data: (brands) {
          if (brands.isEmpty) return const SizedBox.shrink();
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: brands.length,
            separatorBuilder: (_, _) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final brand = brands[index];
              return _BrandChip(
                brand: brand,
                avatarSize: avatarSize,
                onTap: () => onBrandTap(brand),
              );
            },
          );
        },
      ),
    );
  }
}

class _BrandChip extends StatelessWidget {
  const _BrandChip({
    required this.brand,
    required this.avatarSize,
    required this.onTap,
  });

  final BrandModel brand;
  final double avatarSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: avatarSize + 16,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(avatarSize),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _BrandAvatar(
              logoUrl: brand.logoUrl,
              name: brand.name,
              size: avatarSize,
            ),
            const SizedBox(height: 6),
            Text(
              brand.name,
              style: theme.textTheme.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandAvatar extends StatelessWidget {
  const _BrandAvatar({
    required this.logoUrl,
    required this.name,
    required this.size,
  });

  final String? logoUrl;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: logoUrl == null || logoUrl!.isEmpty
          ? Center(
              child: Text(
                name.isEmpty ? '?' : name[0].toUpperCase(),
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: size * 0.4,
                ),
              ),
            )
          : Padding(
              padding: EdgeInsets.all(size * 0.18),
              child: CachedNetworkImage(
                imageUrl: logoUrl!,
                fit: BoxFit.contain,
                placeholder: (_, _) => const SizedBox.shrink(),
                errorWidget: (_, _, _) => Center(
                  child: Text(
                    name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: size * 0.4,
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _BrandSkeletonRow extends StatelessWidget {
  const _BrandSkeletonRow({required this.avatarSize});

  final double avatarSize;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: 6,
      separatorBuilder: (_, _) => const SizedBox(width: 16),
      itemBuilder: (_, _) => SizedBox(
        width: avatarSize + 16,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: avatarSize,
              height: avatarSize,
              decoration: const BoxDecoration(
                color: Colors.black12,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: avatarSize * 0.7,
              height: 10,
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
