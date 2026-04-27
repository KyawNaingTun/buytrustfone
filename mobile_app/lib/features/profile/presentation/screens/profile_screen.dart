import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_prompt_sheet.dart';
import '../../../devices/domain/providers/device_provider.dart';
import '../../../ratings/domain/models/rating_model.dart';
import '../../../ratings/domain/providers/ratings_provider.dart';
import '../../../ratings/presentation/widgets/rating_stars.dart';
import '../../../notifications/domain/providers/notifications_provider.dart';
import '../../../saved/domain/providers/saved_devices_provider.dart';
import '../../domain/providers/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileMyAccount),
        actions: [
          if (user != null) const _NotificationsBellAction(),
          if (user != null)
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: l10n.profileSettings,
              onPressed: () => context.push('/profile/settings'),
            ),
        ],
      ),
      body: user == null
          ? const _GuestView()
          : RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(currentUserProfileProvider);
                ref.invalidate(devicesBySellerProvider(user.id));
                ref.invalidate(userRatingsProvider(user.id));
              },
              child: _SignedInView(userId: user.id),
            ),
    );
  }
}

class _GuestView extends StatelessWidget {
  const _GuestView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.person_outline,
                size: 40,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.profileGuestTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.profileGuestSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => showAuthPromptSheet(
                context,
                reason: l10n.profileGuestSubtitle,
              ),
              child: Text(l10n.authSignIn),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignedInView extends ConsumerStatefulWidget {
  const _SignedInView({required this.userId});

  final String userId;

  @override
  ConsumerState<_SignedInView> createState() => _SignedInViewState();
}

class _SignedInViewState extends ConsumerState<_SignedInView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _AccountHeader(userId: widget.userId),
        const SizedBox(height: 8),
        TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.profileSelling),
            Tab(text: l10n.profileBuying),
          ],
        ),
        SizedBox(
          height: 220,
          child: TabBarView(
            controller: _tabController,
            children: [
              _SellingTab(userId: widget.userId),
              const _BuyingTab(),
            ],
          ),
        ),
        const Divider(height: 1),
        _RatingsPreview(userId: widget.userId),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _AccountHeader extends ConsumerWidget {
  const _AccountHeader({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final profileAsync = ref.watch(currentUserProfileProvider);
    final ratingsAsync = ref.watch(userRatingsProvider(userId));

    final summary = ratingsAsync.maybeWhen(
      data: RatingSummary.fromRatings,
      orElse: () => const RatingSummary.empty(),
    );

    return profileAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(err.toString(), style: theme.textTheme.bodySmall),
      ),
      data: (profile) {
        final phoneVerified =
            profile.phone != null && profile.phone!.trim().isNotEmpty;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => context.push('/profile/edit'),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: _Avatar(
                        url: profile.avatarUrl,
                        name: profile.name,
                      ),
                    ),
                    Positioned(
                      bottom: -6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          l10n.profileViewProfile,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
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
                            profile.name?.trim().isNotEmpty == true
                                ? profile.name!
                                : l10n.authName,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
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
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _VerificationChip extends StatelessWidget {
  const _VerificationChip({required this.verified});

  final bool verified;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = verified ? Colors.green : theme.colorScheme.outline;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        verified ? l10n.profileVerified : l10n.profileNotVerified,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SellingTab extends ConsumerWidget {
  const _SellingTab({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(devicesBySellerProvider(userId));
    final count = async.maybeWhen(
      data: (devices) => devices.length,
      orElse: () => 0,
    );
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 4),
      children: [
        _SectionRow(
          icon: Icons.storefront_outlined,
          iconColor: Colors.deepPurple,
          title: l10n.profileMyListings,
          subtitle: l10n.profileListingsCount(count),
          onTap: () => context.push('/my-devices'),
        ),
      ],
    );
  }
}

class _BuyingTab extends ConsumerWidget {
  const _BuyingTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saved = ref.watch(savedDevicesProvider);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 4),
      children: [
        _SectionRow(
          icon: Icons.favorite_outline,
          iconColor: Colors.pink,
          title: l10n.profileMyLikes,
          subtitle: l10n.profileLikesCount(saved.length),
          onTap: () => context.go('/saved'),
        ),
      ],
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      leading: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, size: 20),
    );
  }
}

class _RatingsPreview extends ConsumerWidget {
  const _RatingsPreview({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(userRatingsProvider(userId));

    return async.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (ratings) {
        if (ratings.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.ratingsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              for (final rating in ratings.take(3))
                _MiniRatingTile(rating: rating),
            ],
          ),
        );
      },
    );
  }
}

class _MiniRatingTile extends StatelessWidget {
  const _MiniRatingTile({required this.rating});

  final RatingModel rating;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = rating.rater?.name ?? '—';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: _Avatar(url: rating.rater?.avatarUrl, name: name),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: theme.textTheme.titleSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    RatingStars(score: rating.score.toDouble(), size: 12),
                  ],
                ),
                if (rating.comment != null && rating.comment!.isNotEmpty)
                  Text(
                    rating.comment!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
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
    final initial = (name == null || name!.trim().isEmpty)
        ? '?'
        : name!.trim()[0].toUpperCase();
    if (url == null || url!.isEmpty) {
      return CircleAvatar(
        backgroundColor: theme.colorScheme.secondaryContainer,
        child: Text(
          initial,
          style: TextStyle(
            color: theme.colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.bold,
          ),
        ),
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

class _NotificationsBellAction extends ConsumerWidget {
  const _NotificationsBellAction();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadNotificationCountProvider).value ?? 0;
    return IconButton(
      tooltip: 'Notifications',
      onPressed: () => context.push('/notifications'),
      icon: unread > 0
          ? Badge(
              label: Text(unread > 99 ? '99+' : '$unread'),
              child: const Icon(Icons.notifications_outlined),
            )
          : const Icon(Icons.notifications_outlined),
    );
  }
}
