import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/failure.dart';
import '../../../shared/providers/dio_provider.dart';
import '../../../shared/providers/supabase_provider.dart';
import '../domain/models/credit_earning_rule_model.dart';
import '../domain/models/credit_package_model.dart';
import '../domain/models/credit_spend_rate_model.dart';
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

  /// Public list of admin-managed spend rates. Cached server-side for ~60s
  /// so calling this on every screen view is cheap.
  Future<Either<Failure, List<CreditSpendRateModel>>> fetchSpendRates() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/credits/rates',
      );
      final list = response.data?['data'];
      if (list is! List) {
        return const Right([]);
      }
      return Right(
        list
            .whereType<Map<String, dynamic>>()
            .map(CreditSpendRateModel.fromJson)
            .toList(),
      );
    } on DioException catch (e) {
      return Left(NetworkFailure(_extractDioMessage(e)));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  /// Public list of free-credit earning rules.
  Future<Either<Failure, List<CreditEarningRuleModel>>>
      fetchEarningRules() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/credits/earning-rules',
      );
      final list = response.data?['data'];
      if (list is! List) {
        return const Right([]);
      }
      return Right(
        list
            .whereType<Map<String, dynamic>>()
            .map(CreditEarningRuleModel.fromJson)
            .toList(),
      );
    } on DioException catch (e) {
      return Left(NetworkFailure(_extractDioMessage(e)));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  /// Earnings already credited to the current user. Pair with
  /// [fetchEarningRules] to render per-rule "earned ✓" status.
  Future<Either<Failure, List<UserCreditEarningModel>>>
      fetchMyEarnings() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/credits/earnings',
      );
      final list = response.data?['data'];
      if (list is! List) {
        return const Right([]);
      }
      return Right(
        list
            .whereType<Map<String, dynamic>>()
            .map(UserCreditEarningModel.fromJson)
            .toList(),
      );
    } on DioException catch (e) {
      return Left(NetworkFailure(_extractDioMessage(e)));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  /// Uploads a payment-proof screenshot to Supabase Storage and returns its
  /// public URL. The path is `topup-screenshots/<userId>/<uuid>.jpg`, which
  /// matches the bucket's RLS policy.
  Future<Either<Failure, String>> uploadScreenshot({
    required String userId,
    required String localPath,
  }) async {
    try {
      final compressed = await FlutterImageCompress.compressWithFile(
        localPath,
        quality: 80,
        minWidth: 1080,
        minHeight: 1080,
      );
      if (compressed == null) {
        return const Left(StorageFailure('Image compression failed.'));
      }
      final storagePath = '$userId/${const Uuid().v4()}.jpg';
      await _client.storage
          .from(SupabaseBuckets.topupScreenshots)
          .uploadBinary(
            storagePath,
            Uint8List.fromList(compressed),
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: false,
            ),
          );
      final url = _client.storage
          .from(SupabaseBuckets.topupScreenshots)
          .getPublicUrl(storagePath);
      return Right(url);
    } on StorageException catch (e) {
      return Left(StorageFailure(e.message));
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

  /// Links the current user to a referrer by their share code. Server-side
  /// the actual payout is deferred until the referee verifies their phone.
  Future<Either<Failure, void>> attributeReferral(String referralCode) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/api/credits/referral/attribute',
        data: {'referral_code': referralCode.trim()},
      );
      return const Right(null);
    } on DioException catch (e) {
      return Left(NetworkFailure(_extractDioMessage(e)));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  /// Claims today's daily-login bonus. Server returns `awarded: false` if
  /// the user already claimed today.
  Future<Either<Failure, DailyLoginClaimResult>> claimDailyLogin() async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/credits/award/daily-login',
      );
      final data = response.data?['data'];
      if (data is! Map<String, dynamic>) {
        return const Left(
          NetworkFailure('Unexpected response from credits service.'),
        );
      }
      return Right(DailyLoginClaimResult.fromJson(data));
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
