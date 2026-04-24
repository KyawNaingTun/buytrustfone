import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../domain/providers/ratings_provider.dart';
import '../widgets/rating_stars.dart';

class PostTradeRatingScreen extends ConsumerStatefulWidget {
  const PostTradeRatingScreen({
    super.key,
    required this.rateeId,
    this.deviceId,
    this.safeTradingId,
  });

  final String rateeId;
  final String? deviceId;
  final String? safeTradingId;

  @override
  ConsumerState<PostTradeRatingScreen> createState() =>
      _PostTradeRatingScreenState();
}

class _PostTradeRatingScreenState
    extends ConsumerState<PostTradeRatingScreen> {
  final _commentController = TextEditingController();
  int _score = 0;
  bool _submitting = false;
  String? _scoreError;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_score < 1) {
      setState(() => _scoreError = l10n.ratingsValidationScoreRequired);
      return;
    }
    final user = ref.read(currentUserProvider);
    if (user == null) {
      _snack(l10n.profileNotSignedIn);
      return;
    }
    setState(() => _submitting = true);
    final result = await ref.read(ratingsRepositoryProvider).submitRating(
          raterId: user.id,
          rateeId: widget.rateeId,
          score: _score,
          deviceId: widget.deviceId,
          comment: _commentController.text.trim().isEmpty
              ? null
              : _commentController.text.trim(),
        );
    if (!mounted) return;
    result.fold(
      (failure) => _snack(failure.message),
      (_) {
        ref.invalidate(userRatingsProvider(widget.rateeId));
        _snack(l10n.ratingsSubmitted);
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/devices');
        }
      },
    );
    if (mounted) setState(() => _submitting = false);
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.postTradeRatingTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              l10n.postTradeRatingPrompt,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Center(
              child: RatingStars(
                score: _score.toDouble(),
                size: 44,
                onChanged: (value) => setState(() {
                  _score = value;
                  _scoreError = null;
                }),
              ),
            ),
            if (_scoreError != null) ...[
              const SizedBox(height: 8),
              Center(
                child: Text(
                  _scoreError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            TextField(
              controller: _commentController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: l10n.ratingsCommentLabel,
                hintText: l10n.ratingsCommentHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.ratingsSubmit),
            ),
          ],
        ),
      ),
    );
  }
}
