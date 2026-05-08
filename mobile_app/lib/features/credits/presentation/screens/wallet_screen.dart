import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/credits_repository.dart';
import '../../domain/models/credit_earning_rule_model.dart';
import '../../domain/models/credit_spend_rate_model.dart';
import '../../domain/models/credit_transaction_model.dart';
import '../../domain/providers/credits_provider.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final wallet = ref.watch(creditWalletProvider);
    final txs = ref.watch(creditTransactionsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.creditsWalletTitle)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(creditWalletProvider);
          ref.invalidate(creditTransactionsProvider);
          ref.invalidate(creditSpendRatesProvider);
          ref.invalidate(creditEarningRulesProvider);
          ref.invalidate(myEarnedRuleKeysProvider);
          ref.invalidate(myEarningsProvider);
          await Future<void>.delayed(const Duration(milliseconds: 200));
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _BalanceCard(
                balance: wallet.maybeWhen(
                  data: (w) => w.balance,
                  orElse: () => null,
                ),
                onBuyCredits: () => context.push('/wallet/buy'),
              ),
            ),
            const SliverToBoxAdapter(child: _EarningSection()),
            const SliverToBoxAdapter(child: _PricingSection()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  l10n.creditsTransactionHistory,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            txs.when(
              data: (rows) => rows.isEmpty
                  ? const SliverToBoxAdapter(child: _EmptyState())
                  : SliverList.builder(
                      itemCount: rows.length,
                      itemBuilder: (_, i) =>
                          _TransactionTile(tx: rows[i]),
                    ),
              loading: () => const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    l10n.creditsLoadTransactionsError(e.toString()),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance, required this.onBuyCredits});

  final int? balance;
  final VoidCallback onBuyCredits;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primary.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.creditsBalanceLabel,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onPrimary.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                balance == null
                    ? '—'
                    : NumberFormat.decimalPattern().format(balance),
                style: TextStyle(
                  color: theme.colorScheme.onPrimary,
                  fontSize: 44,
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  l10n.creditsUnit,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onPrimary
                        .withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: onBuyCredits,
              icon: const Icon(Icons.add),
              label: Text(l10n.creditsBuyCredits),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.tx});

  final CreditTransactionModel tx;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isCredit = tx.isCredit;
    final color = isCredit ? Colors.green : theme.colorScheme.error;
    final sign = isCredit ? '+' : '';
    final amount = NumberFormat.decimalPattern().format(tx.amount);

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(
          isCredit ? Icons.arrow_downward : Icons.arrow_upward,
          color: color,
          size: 18,
        ),
      ),
      title: Text(
        tx.description,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        DateFormat.yMMMd().add_jm().format(tx.createdAt),
        style: theme.textTheme.bodySmall,
      ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$sign$amount',
            style: theme.textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            l10n.creditsBalanceAfter(tx.balanceAfter),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Icon(Icons.receipt_long_outlined, size: 56),
          const SizedBox(height: 12),
          Text(
            l10n.creditsNoTransactions,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

/// "What can I spend credits on?" — a compact list of the admin-managed
/// spend rates, so users can budget their top-ups before tapping into a
/// feature that would charge them.
class _PricingSection extends ConsumerWidget {
  const _PricingSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final ratesAsync = ref.watch(creditSpendRatesProvider);

    final rates = ratesAsync.maybeWhen(
      data: (r) => r,
      orElse: () => const <CreditSpendRateModel>[],
    );

    if (ratesAsync.isLoading && rates.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: SizedBox(
          height: 60,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }

    if (rates.isEmpty) {
      // Soft fail — don't show anything if the API is unreachable.
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.creditsRatesSectionTitle,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLowest,
              border: Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                for (var i = 0; i < rates.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      color: theme.colorScheme.outlineVariant,
                      indent: 16,
                      endIndent: 16,
                    ),
                  _PricingRow(rate: rates[i]),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PricingRow extends StatelessWidget {
  const _PricingRow({required this.rate});

  final CreditSpendRateModel rate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _localizedRateLabel(l10n, rate),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            l10n.creditsRateAmount(rate.amount),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Maps a backend rate `key` to the localized label, falling back to the
/// API-provided English label for keys this app build doesn't know about
/// (e.g. an admin added a new feature after the last release).
String _localizedRateLabel(AppLocalizations l10n, CreditSpendRateModel rate) {
  return switch (rate.key) {
    CreditRateKey.safeTradingBuyer => l10n.creditsRateLabelSafeTradingBuyer,
    CreditRateKey.safeTradingSeller => l10n.creditsRateLabelSafeTradingSeller,
    CreditRateKey.featuredListing => l10n.creditsRateLabelFeaturedListing,
    CreditRateKey.listingRenewal => l10n.creditsRateLabelListingRenewal,
    CreditRateKey.verifiedSellerBadge =>
      l10n.creditsRateLabelVerifiedSellerBadge,
    CreditRateKey.urgentBadge => l10n.creditsRateLabelUrgentBadge,
    _ => rate.label,
  };
}

/// "Earn free credits" — lists every active earning rule with its reward
/// amount and an "Earned ✓" badge if the current user has already
/// claimed it. The daily-login row gets an in-line "Claim today's bonus"
/// button; all other rules are awarded automatically by DB triggers.
class _EarningSection extends ConsumerStatefulWidget {
  const _EarningSection();

  @override
  ConsumerState<_EarningSection> createState() => _EarningSectionState();
}

class _EarningSectionState extends ConsumerState<_EarningSection> {
  bool _claimingDaily = false;

  Future<void> _claimDailyLogin() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _claimingDaily = true);
    final result =
        await ref.read(creditsRepositoryProvider).claimDailyLogin();
    if (!mounted) return;
    setState(() => _claimingDaily = false);

    result.fold(
      (failure) => messenger.showSnackBar(
        SnackBar(content: Text(l10n.creditsDailyLoginFailed)),
      ),
      (claim) {
        if (claim.awarded) {
          ref.invalidate(creditWalletProvider);
          ref.invalidate(creditTransactionsProvider);
          ref.invalidate(myEarningsProvider);
          ref.invalidate(myEarnedRuleKeysProvider);
          messenger.showSnackBar(
            SnackBar(
              content: Text(l10n.creditsDailyLoginAwarded(claim.amount)),
            ),
          );
        } else {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.creditsDailyLoginAlreadyClaimed)),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final rulesAsync = ref.watch(creditEarningRulesProvider);
    final earnedAsync = ref.watch(myEarnedRuleKeysProvider);
    final claimedToday = ref.watch(dailyLoginClaimedTodayProvider);

    final rules = rulesAsync.maybeWhen(
      data: (r) => r,
      orElse: () => const <CreditEarningRuleModel>[],
    );
    final earned = earnedAsync.maybeWhen(
      data: (s) => s,
      orElse: () => const <String>{},
    );

    if (rulesAsync.isLoading && rules.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: SizedBox(
          height: 60,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }

    if (rules.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.creditsEarningSectionTitle,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLowest,
              border: Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                for (var i = 0; i < rules.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      color: theme.colorScheme.outlineVariant,
                      indent: 16,
                      endIndent: 16,
                    ),
                  _EarningRow(
                    rule: rules[i],
                    isEarned: rules[i].key == EarningRuleKey.dailyLogin
                        ? claimedToday
                        : earned.contains(rules[i].key),
                    isClaimableToday:
                        rules[i].key == EarningRuleKey.dailyLogin &&
                            !claimedToday,
                    onClaim:
                        rules[i].key == EarningRuleKey.dailyLogin && !claimedToday
                            ? (_claimingDaily ? null : _claimDailyLogin)
                            : null,
                    isClaiming: rules[i].key == EarningRuleKey.dailyLogin &&
                        _claimingDaily,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EarningRow extends StatelessWidget {
  const _EarningRow({
    required this.rule,
    required this.isEarned,
    this.isClaimableToday = false,
    this.onClaim,
    this.isClaiming = false,
  });

  final CreditEarningRuleModel rule;
  final bool isEarned;
  final bool isClaimableToday;
  final VoidCallback? onClaim;
  final bool isClaiming;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final labels = _localizedEarningLabels(l10n, rule);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isEarned
                  ? Colors.green.withValues(alpha: 0.15)
                  : theme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              isEarned
                  ? Icons.check_circle_rounded
                  : _iconForRule(rule.key),
              size: 20,
              color: isEarned
                  ? Colors.green.shade700
                  : theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        labels.title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (isEarned) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l10n.creditsEarningEarnedBadge,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (labels.description != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    labels.description!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                l10n.creditsEarningRewardAmount(rule.amount),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isEarned
                      ? Colors.green.shade700
                      : theme.colorScheme.primary,
                ),
              ),
              if (isClaimableToday) ...[
                const SizedBox(height: 6),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: onClaim,
                  child: isClaiming
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.creditsDailyLoginButton),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Bag-of-strings for an earning rule. Falls back to the API's English
/// label/description when the app build doesn't know the rule key.
class _EarningLabels {
  const _EarningLabels(this.title, this.description);
  final String title;
  final String? description;
}

_EarningLabels _localizedEarningLabels(
  AppLocalizations l10n,
  CreditEarningRuleModel rule,
) {
  return switch (rule.key) {
    EarningRuleKey.signupBonus => _EarningLabels(
        l10n.creditsEarningRuleSignupBonus,
        l10n.creditsEarningRuleSignupBonusDesc,
      ),
    EarningRuleKey.phoneVerified => _EarningLabels(
        l10n.creditsEarningRulePhoneVerified,
        l10n.creditsEarningRulePhoneVerifiedDesc,
      ),
    EarningRuleKey.profileCompleted => _EarningLabels(
        l10n.creditsEarningRuleProfileCompleted,
        l10n.creditsEarningRuleProfileCompletedDesc,
      ),
    EarningRuleKey.firstListing => _EarningLabels(
        l10n.creditsEarningRuleFirstListing,
        l10n.creditsEarningRuleFirstListingDesc,
      ),
    EarningRuleKey.referral => _EarningLabels(
        l10n.creditsEarningRuleReferral,
        l10n.creditsEarningRuleReferralDesc,
      ),
    EarningRuleKey.dailyLogin => _EarningLabels(
        l10n.creditsEarningRuleDailyLogin,
        l10n.creditsEarningRuleDailyLoginDesc,
      ),
    _ => _EarningLabels(rule.label, rule.description),
  };
}

IconData _iconForRule(String key) {
  return switch (key) {
    EarningRuleKey.signupBonus => Icons.celebration_outlined,
    EarningRuleKey.phoneVerified => Icons.phone_iphone,
    EarningRuleKey.profileCompleted => Icons.account_circle_outlined,
    EarningRuleKey.firstListing => Icons.storefront_outlined,
    EarningRuleKey.referral => Icons.group_add_outlined,
    EarningRuleKey.dailyLogin => Icons.calendar_today_outlined,
    _ => Icons.card_giftcard_outlined,
  };
}
