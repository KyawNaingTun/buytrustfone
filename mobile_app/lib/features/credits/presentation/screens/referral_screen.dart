import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../profile/domain/providers/profile_provider.dart';
import '../../data/credits_repository.dart';
import '../../domain/providers/credits_provider.dart';

/// Standalone screen for everything referral — share-your-code, view your
/// referral count, and apply a friend's code if you haven't already.
/// Routed from the profile screen via `/profile/referrals`.
class ReferralScreen extends ConsumerWidget {
  const ReferralScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profileAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.creditsReferralSectionTitle)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(currentUserProfileProvider);
          ref.invalidate(myEarningsProvider);
          await Future<void>.delayed(const Duration(milliseconds: 200));
        },
        child: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [Text(err.toString())],
          ),
          data: (profile) {
            final code = profile.referralCode;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                if (code != null && code.isNotEmpty)
                  _ReferralCodeCard(code: code),
                if (profile.referredBy == null) ...[
                  const SizedBox(height: 12),
                  _ApplyReferralCard(profile: profile),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ReferralCodeCard extends ConsumerWidget {
  const _ReferralCodeCard({required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final referralCount = ref.watch(myReferralCountProvider);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.group_add_outlined,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.creditsReferralSectionTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.creditsReferralReferredCount(referralCount),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.creditsReferralYourCode,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                code,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.copy, size: 16),
                  label: Text(l10n.creditsReferralCopyCode),
                  onPressed: () => _copy(context, code),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _copy(BuildContext context, String code) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: code));
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.creditsReferralCopied)),
    );
  }
}

class _ApplyReferralCard extends ConsumerStatefulWidget {
  const _ApplyReferralCard({required this.profile});

  final UserModel profile;

  @override
  ConsumerState<_ApplyReferralCard> createState() => _ApplyReferralCardState();
}

class _ApplyReferralCardState extends ConsumerState<_ApplyReferralCard> {
  final _controller = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final code = _controller.text.trim();
    if (code.isEmpty) return;

    setState(() => _submitting = true);
    final result = await ref
        .read(creditsRepositoryProvider)
        .attributeReferral(code);
    if (!mounted) return;
    setState(() => _submitting = false);

    result.fold(
      (failure) {
        final msg = failure.message.toLowerCase();
        final localized = msg.contains('already')
            ? l10n.creditsReferralAlreadyApplied
            : msg.contains('invalid') || msg.contains('not found')
                ? l10n.creditsReferralInvalidCode
                : l10n.creditsReferralFailed;
        messenger.showSnackBar(SnackBar(content: Text(localized)));
      },
      (_) {
        _controller.clear();
        ref.invalidate(currentUserProfileProvider);
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.creditsReferralApplied)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.creditsReferralEnterCodeTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.creditsReferralEnterCodeSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  enabled: !_submitting,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(20),
                    FilteringTextInputFormatter.allow(
                      RegExp(r'[A-Za-z0-9]'),
                    ),
                    TextInputFormatter.withFunction((oldVal, newVal) {
                      return newVal.copyWith(
                        text: newVal.text.toUpperCase(),
                      );
                    }),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.creditsReferralCodeFieldLabel,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.creditsReferralApply),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
