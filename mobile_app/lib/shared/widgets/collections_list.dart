import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/devices/domain/models/device_model.dart';
import '../../features/devices/domain/providers/device_provider.dart';
import 'device_card.dart';

const int _maxPreviewDevices = 6;

class CollectionsList extends ConsumerWidget {
  const CollectionsList({super.key, required this.onTapDevice});

  final void Function(DeviceModel device) onTapDevice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCollections = ref.watch(collectionsProvider);
    return asyncCollections.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (collections) {
        if (collections.isEmpty) return const SizedBox.shrink();
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final collection in collections)
              _CollectionSection(
                collection: collection,
                onTapDevice: onTapDevice,
              ),
          ],
        );
      },
    );
  }
}

class _CollectionSection extends StatelessWidget {
  const _CollectionSection({
    required this.collection,
    required this.onTapDevice,
  });

  final CollectionModel collection;
  final void Function(DeviceModel device) onTapDevice;

  @override
  Widget build(BuildContext context) {
    switch (collection.style) {
      case CollectionStyle.mediaCard:
        return _MediaCardCollection(
          collection: collection,
          onTapDevice: onTapDevice,
        );
      case CollectionStyle.horizontalListing:
        return _HorizontalListingCollection(
          collection: collection,
          onTapDevice: onTapDevice,
        );
    }
  }
}

class _HorizontalListingCollection extends StatelessWidget {
  const _HorizontalListingCollection({
    required this.collection,
    required this.onTapDevice,
  });

  final CollectionModel collection;
  final void Function(DeviceModel device) onTapDevice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = collection.devices
        .take(_maxPreviewDevices)
        .toList(growable: false);
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 8, 0, 4),
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 0),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CollectionHeader(collection: collection),
          const SizedBox(height: 12),
          SizedBox(
            height: 280,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: preview.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemBuilder: (_, i) {
                final device = preview[i];
                return SizedBox(
                  width: 150,
                  child: DeviceCard(
                    device: device,
                    onTap: () => onTapDevice(device),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaCardCollection extends StatelessWidget {
  const _MediaCardCollection({
    required this.collection,
    required this.onTapDevice,
  });

  final CollectionModel collection;
  final void Function(DeviceModel device) onTapDevice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = collection.devices
        .take(_maxPreviewDevices)
        .toList(growable: false);
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 0, 0, 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.push('/collections/${collection.id}'),
            child: _MediaBanner(collection: collection),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 280,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: preview.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemBuilder: (_, i) {
                final device = preview[i];
                return SizedBox(
                  width: 150,
                  child: DeviceCard(
                    device: device,
                    onTap: () => onTapDevice(device),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CollectionHeader extends StatelessWidget {
  const _CollectionHeader({required this.collection});

  final CollectionModel collection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final description = collection.description;
    return InkWell(
      onTap: () => context.push('/collections/${collection.id}'),
      child: Padding(
        padding: const EdgeInsets.only(left: 12, right: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    collection.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (description != null && description.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, size: 18),
              onPressed: () => context.push('/collections/${collection.id}'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaBanner extends StatelessWidget {
  const _MediaBanner({required this.collection});

  final CollectionModel collection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final description = collection.description;
    return ClipRRect(
      borderRadius: BorderRadius.circular(0),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (collection.imageUrl != null && collection.imageUrl!.isNotEmpty)
              CachedNetworkImage(
                imageUrl: collection.imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, _) => ColoredBox(
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
                errorWidget: (_, _, _) => ColoredBox(
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
              )
            else
              ColoredBox(color: theme.colorScheme.primaryContainer),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black54],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        collection.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          shadows: const [
                            Shadow(blurRadius: 4, color: Colors.black54),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_forward_ios,
                          size: 18,
                          color: Colors.white,
                        ),
                        onPressed: () =>
                            context.push('/collections/${collection.id}'),
                      ),
                    ],
                  ),
                  if (description != null && description.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                        shadows: const [
                          Shadow(blurRadius: 3, color: Colors.black45),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
