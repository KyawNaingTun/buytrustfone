import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/providers/auth_provider.dart';
import '../../data/credits_repository.dart';
import '../models/credit_earning_rule_model.dart';
import '../models/credit_package_model.dart';
import '../models/credit_spend_rate_model.dart';
import '../models/credit_transaction_model.dart';
import '../models/credit_wallet_model.dart';
import '../models/topup_request_model.dart';

/// Live wallet stream — used by the wallet screen and the nav-bar balance
/// indicator. Returns an empty wallet for users who haven't purchased credits.
final creditWalletProvider = StreamProvider<CreditWalletModel>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return const Stream<CreditWalletModel>.empty();
  }
  return ref.watch(creditsRepositoryProvider).watchWallet(user.id);
});

final creditTransactionsProvider =
    FutureProvider<List<CreditTransactionModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const <CreditTransactionModel>[];
  final result = await ref
      .watch(creditsRepositoryProvider)
      .fetchTransactions(userId: user.id);
  return result.fold((_) => const <CreditTransactionModel>[], (rows) => rows);
});

final creditPackagesProvider =
    FutureProvider<List<CreditPackageModel>>((ref) async {
  final result = await ref.watch(creditsRepositoryProvider).fetchPackages();
  return result.fold((_) => const <CreditPackageModel>[], (rows) => rows);
});

final myTopupRequestsProvider =
    FutureProvider<List<TopupRequestModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const <TopupRequestModel>[];
  final result =
      await ref.watch(creditsRepositoryProvider).fetchMyTopupRequests();
  return result.fold((_) => const <TopupRequestModel>[], (rows) => rows);
});

/// Public spend rates ("how many credits each feature costs"). Public
/// endpoint, so no auth requirement; the API caches them server-side for
/// ~60s so calling this from multiple screens is cheap.
final creditSpendRatesProvider =
    FutureProvider<List<CreditSpendRateModel>>((ref) async {
  final result = await ref.watch(creditsRepositoryProvider).fetchSpendRates();
  return result.fold(
    (_) => const <CreditSpendRateModel>[],
    (rows) => rows,
  );
});

/// Convenience selector — returns the rate for [key] or `null` if it
/// hasn't loaded yet (or the backend doesn't know about it).
final creditSpendRateProvider =
    Provider.family<CreditSpendRateModel?, String>((ref, key) {
  return ref
      .watch(creditSpendRatesProvider)
      .maybeWhen(
        data: (rates) =>
            rates.where((r) => r.key == key).cast<CreditSpendRateModel?>().firstWhere(
                  (r) => true,
                  orElse: () => null,
                ),
        orElse: () => null,
      );
});

/// Public free-credit earning rules ("how to earn credits"). Filters out
/// inactive rules so admin-disabled options never appear in the UI.
final creditEarningRulesProvider =
    FutureProvider<List<CreditEarningRuleModel>>((ref) async {
  final result =
      await ref.watch(creditsRepositoryProvider).fetchEarningRules();
  return result.fold(
    (_) => const <CreditEarningRuleModel>[],
    (rules) => rules.where((r) => r.isActive).toList(),
  );
});

/// Set of rule keys the current user has already earned. Empty when
/// signed out — UI then renders all rules as "not yet" without a marker.
final myEarnedRuleKeysProvider = FutureProvider<Set<String>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const <String>{};
  final result = await ref.watch(creditsRepositoryProvider).fetchMyEarnings();
  return result.fold(
    (_) => const <String>{},
    (earnings) => earnings.map((e) => e.ruleKey).toSet(),
  );
});

/// Full earnings rows for the current user — used to derive per-rule data
/// (counts, last-claimed dates) that needs the underlying ledger rows.
final myEarningsProvider =
    FutureProvider<List<UserCreditEarningModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const <UserCreditEarningModel>[];
  final result = await ref.watch(creditsRepositoryProvider).fetchMyEarnings();
  return result.fold((_) => const <UserCreditEarningModel>[], (rows) => rows);
});

/// Count of distinct referees who have earned the current user a referral
/// payout. Reads from [myEarningsProvider] so the wallet refresh covers it.
final myReferralCountProvider = Provider<int>((ref) {
  return ref.watch(myEarningsProvider).maybeWhen(
        data: (rows) =>
            rows.where((e) => e.ruleKey == EarningRuleKey.referral).length,
        orElse: () => 0,
      );
});

/// True when the daily-login bonus has already been claimed for today's
/// UTC date. Lets the UI show "already claimed" without firing the API.
final dailyLoginClaimedTodayProvider = Provider<bool>((ref) {
  final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
  return ref.watch(myEarningsProvider).maybeWhen(
        data: (rows) => rows.any(
          (e) =>
              e.ruleKey == EarningRuleKey.dailyLogin &&
              e.referenceId == today,
        ),
        orElse: () => false,
      );
});
