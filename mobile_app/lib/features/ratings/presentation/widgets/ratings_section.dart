import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/models/rating_model.dart';
import '../../domain/providers/ratings_provider.dart';
import 'rating_stars.dart';

class RatingsSection extends ConsumerWidget {
  const RatingsSection({
    super.key,
    required this.userId,
    this.maxDisplayed = 3,
  });

  final String userId;
  final int maxDisplayed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(userRatingsProvider(userId));
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (err, _) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          err.toString(),
          style: theme.textTheme.bodySmall,
        ),
      ),
      data: (ratings) {
        final summary = RatingSummary.fromRatings(ratings);
        if (summary.count == 0) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l10n.ratingsEmpty,
              style: theme.textTheme.bodyMedium,
            ),
          );
        }
        final displayed = ratings.take(maxDisplayed).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Summary(summary: summary, l10n: l10n),
            const Divider(height: 24),
            ...displayed.map((r) => _RatingTile(rating: r)),
            if (ratings.length > maxDisplayed)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.ratingsMoreCount(ratings.length - maxDisplayed),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.summary, required this.l10n});

  final RatingSummary summary;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          summary.average.toStringAsFixed(1),
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RatingStars(score: summary.average, size: 18),
            const SizedBox(height: 2),
            Text(
              l10n.ratingsCount(summary.count),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RatingTile extends StatelessWidget {
  const _RatingTile({required this.rating});

  final RatingModel rating;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = rating.rater?.name ?? '—';
    final date = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(rating.createdAt);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Avatar(url: rating.rater?.avatarUrl, name: name),
          const SizedBox(width: 12),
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
                    Text(
                      date,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                RatingStars(score: rating.score.toDouble(), size: 14),
                if (rating.comment != null && rating.comment!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(rating.comment!, style: theme.textTheme.bodyMedium),
                ],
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
  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const size = 36.0;
    final initial =
        name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    if (url == null || url!.isEmpty) {
      return CircleAvatar(
        radius: size / 2,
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
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, _) => const ColoredBox(color: Colors.black12),
        errorWidget: (_, _, _) => CircleAvatar(
          radius: size / 2,
          child: Text(initial),
        ),
      ),
    );
  }
}
