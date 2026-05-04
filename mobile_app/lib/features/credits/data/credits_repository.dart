import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/failure.dart';
import '../../../shared/providers/dio_provider.dart';
import '../../../shared/providers/supabase_provider.dart';
import '../domain/models/credit_package_model.dart';
import '../domain/models/credit_transaction_model.dart';
import '../domain/models/credit_wallet_model.dart';
import '../domain/models/topup_request_model.dart';

class CreditsRepository {
  CreditsRepository({
    required Dio dio,
    required SupabaseClient client,
  })  : _dio = dio,
        _client = client;

  final Dio _dio;
  final SupabaseClient _client;

  /// Reads from `credit_wallets` directly. RLS allows users to read their own
  /// wallet only.
  Future<Either<Failure, CreditWalletModel>> fetchWallet(String userId) async {
    try {
      final row = await _client
          .from(SupabaseTables.creditWallets)
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      if (row == null) {
        return Right(CreditWalletModel.empty(userId));
      }
      return Right(CreditWalletModel.fromJson(row));
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  /// Live wallet balance via Supabase Realtime — used to keep the nav-bar
  /// indicator in sync after spends/top-ups.
  Stream<CreditWalletModel> watchWallet(String userId) {
    return _client
        .from(SupabaseTables.creditWallets)
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map((rows) {
          if (rows.isEmpty) return CreditWalletModel.empty(userId);
          return CreditWalletModel.fromJson(rows.first);
        });
  }

  Future<Either<Failure, List<CreditTransactionModel>>> fetchTransactions({
    required String userId,
    int limit = 50,
  }) async {
    try {
      final rows = await _client
          .from(SupabaseTables.creditTransactions)
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(limit);
      return Right(
        rows.map((e) => CreditTransactionModel.fromJson(e)).toList(),
      );
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  /// Active credit packages — readable by anyone (RLS allows SELECT where
  /// `is_active = true`).
  Future<Either<Failure, List<CreditPackageModel>>> fetchPackages() async {
    try {
      final rows = await _client
          .from(SupabaseTables.creditPackages)
          .select()
          .eq('is_active', true)
          .order('sort_order', ascending: true);
      return Right(
        rows.map((e) => CreditPackageModel.fromJson(e)).toList(),
      );
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  /// Submits a top-up request. The backend awards credits only after an admin
  /// approves the request.
  Future<Either<Failure, TopupRequestModel>> createTopupRequest({
    required String packageId,
    required PaymentMethod paymentMethod,
    String? paymentRef,
    String? screenshotUrl,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/credits/topup',
        data: {
          'package_id': packageId,
          'payment_method': paymentMethod.value,
          if (paymentRef != null && paymentRef.isNotEmpty)
            'payment_ref': paymentRef,
          if (screenshotUrl != null && screenshotUrl.isNotEmpty)
            'screenshot_url': screenshotUrl,
        },
      );
      final data = response.data?['data'];
      if (data is! Map<String, dynamic>) {
        return const Left(
          NetworkFailure('Unexpected response from credits service.'),
        );
      }
      return Right(TopupRequestModel.fromJson(data));
    } on DioException catch (e) {
      return Left(NetworkFailure(_extractDioMessage(e)));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<TopupRequestModel>>>
      fetchMyTopupRequests() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/credits/topup',
      );
      final list = response.data?['data'];
      if (list is! List) {
        return const Right([]);
      }
      return Right(
        list
            .whereType<Map<String, dynamic>>()
            .map(TopupRequestModel.fromJson)
            .toList(),
      );
    } on DioException catch (e) {
      return Left(NetworkFailure(_extractDioMessage(e)));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  String _extractDioMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final error = data['error'];
      if (error is String && error.isNotEmpty) return error;
    }
    return e.message ?? 'Network error while contacting credits service.';
  }
}

final creditsRepositoryProvider = Provider<CreditsRepository>((ref) {
  return CreditsRepository(
    dio: ref.watch(dioProvider),
    client: ref.watch(supabaseClientProvider),
  );
});
