import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/device_card.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../devices/domain/providers/device_provider.dart';
import '../../../ratings/domain/models/rating_model.dart';
import '../../../ratings/domain/providers/ratings_provider.dart';
import '../../../ratings/presentation/widgets/rating_stars.dart';
import '../../data/profile_repository.dart';
import '../../domain/providers/profile_provider.dart';

/// Loads any user's profile by id. Used by the seller profile screen so a
/// buyer can view the seller's avatar, name, and basic info.
final sellerProfileProvider =
    FutureProvider.family.autoDispose<UserModel, String>((ref, userId) async {
  final ProfileRepository repo = ref.watch(profileRepositoryProvider);
  final result = await repo.getProfile(userId);
  return result.match((failure) => throw failure, (user) => user);
});

class SellerProfileScreen extends ConsumerWidget {
  const SellerProfileScreen({super.key, required this.sellerId});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profileAsync = ref.watch(sellerProfileProvider(sellerId));
    final devicesAsync = ref.watch(devicesBySellerProvider(sellerId));
    final ratingsAsync = ref.watch(userRatingsProvider(sellerId));

    return Scaffold(
      appBar: AppBar(
        title: profileAsync.maybeWhen(
          data: (user) => Text(user.name?.trim().isNotEmpty == true ? user.name! : l10n.sellerProfileTitle),
          orElse: () => Text(l10n.sellerProfileTitle),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(sellerProfileProvider(sellerId));
          ref.invalidate(devicesBySellerProvider(sellerId));
          ref.invalidate(userRatingsProvider(sellerId));
        },
        child: profileAsync.when(
          loading: () => const _LoadingView(),
          error: (err, _) => _ErrorView(
            message: err.toString(),
            onRetry: () => ref.invalidate(sellerProfileProvider(sellerId)),
          ),
          data: (user) {
            final displayDevices = devicesAsync.maybeWhen(
              data: (d) => d
                  .where((dev) =>
                      dev.status == 'active' || dev.status == 'sold')
                  .toList(),
              orElse: () => const <dynamic>[],
            );
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _SellerHeader(user: user, ratingsAsync: ratingsAsync)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      l10n.sellerProfileListings,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                devicesAsync.when(
                  loading: () => const SliverToBoxAdapter(
                    child: Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator())),
                  ),
                  error: (err, _) => SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(child: Text(err.toString())),
                    ),
                  ),
                  data: (_) {
                    if (displayDevices.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                          child: Center(
                            child: Text(
                              l10n.sellerProfileNoListings,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.outline,
                                  ),
                            ),
                          ),
                        ),
                      );
                    }
                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                      sliver: SliverMasonryGrid.count(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childCount: displayDevices.length,
                        itemBuilder: (context, i) {
                          final device = displayDevices[i];
                          return DeviceCard(
                            device: device,
                            onTap: () => context.push('/devices/${device.id}'),
                          );
                        },
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SellerHeader extends StatelessWidget {
  const _SellerHeader({required this.user, required this.ratingsAsync});

  final UserModel user;
  final AsyncValue<List<RatingModel>> ratingsAsync;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final phoneVerified = user.isVerified;
    final summary = ratingsAsync.maybeWhen(
      data: RatingSummary.fromRatings,
      orElse: () => const RatingSummary.empty(),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: _Avatar(url: user.avatarUrl, name: user.name),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.name?.trim().isNotEmpty == true ? user.name! : l10n.authName,
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _VerificationChip(verified: phoneVerified),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    RatingStars(score: summary.average, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      summary.count == 0
                          ? l10n.profileNoRatingsShort
                          : '${summary.average.toStringAsFixed(1)} '
                              '(${l10n.ratingsCount(summary.count)})',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationChip extends StatelessWidget {
  const _VerificationChip({required this.verified});

  final bool verified;

  @override
  Widget build(BuildContext context) {
    if (!verified) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: l10n.profileVerified,
      child: Icon(Icons.verified, size: 20, color: theme.colorScheme.primary),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.name});

  final String? url;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = (name == null || name!.trim().isEmpty) ? '?' : name!.trim()[0].toUpperCase();
    if (url == null || url!.isEmpty) {
      return CircleAvatar(
        backgroundColor: theme.colorScheme.secondaryContainer,
        child: Text(initial, style: TextStyle(color: theme.colorScheme.onSecondaryContainer, fontWeight: FontWeight.bold)),
      );
    }
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url!,
        fit: BoxFit.cover,
        placeholder: (_, _) => const ColoredBox(color: Colors.black12),
        errorWidget: (_, _, _) => CircleAvatar(child: Text(initial)),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: const [SizedBox(height: 120), Center(child: CircularProgressIndicator())],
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
