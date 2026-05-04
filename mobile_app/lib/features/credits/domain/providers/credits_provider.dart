import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/providers/auth_provider.dart';
import '../../data/credits_repository.dart';
import '../models/credit_package_model.dart';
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
