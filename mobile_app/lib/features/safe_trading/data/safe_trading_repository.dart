import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/failure.dart';
import '../../../shared/providers/dio_provider.dart';
import '../../../shared/providers/supabase_provider.dart';
import '../domain/models/safe_trading_model.dart';

class SafeTradingRepository {
  SafeTradingRepository({
    required Dio dio,
    required SupabaseClient client,
  })  : _dio = dio,
        _client = client;

  final Dio _dio;
  final SupabaseClient _client;

  /// Buyer initiates a safe-trading request via the backend. The backend
  /// performs authorization and writes to `safe_trading_requests` with the
  /// service-role key (RLS makes writes backend-only).
  Future<Either<Failure, SafeTradingRequestModel>> createRequest({
    required String conversationId,
    required String sellerId,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/safe-trading/request',
        data: {
          'conversation_id': conversationId,
          'seller_id': sellerId,
        },
      );
      final data = response.data?['data'];
      if (data is! Map<String, dynamic>) {
        return const Left(
          NetworkFailure('Unexpected response from safe trading service.'),
        );
      }
      return Right(SafeTradingRequestModel.fromJson(data));
    } on DioException catch (e) {
      return Left(NetworkFailure(_extractDioMessage(e)));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  /// One-shot fetch. Reads are RLS-gated to buyer/seller/admin.
  Future<Either<Failure, SafeTradingRequestModel>> getRequest(String id) async {
    try {
      final row = await _client
          .from(SupabaseTables.safeTradingRequests)
          .select()
          .eq('id', id)
          .single();
      return Right(SafeTradingRequestModel.fromJson(row));
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  /// Live stream of a single safe trading request, used by the detail screen
  /// so the status timeline updates in real time as admins transition state.
  Stream<SafeTradingRequestModel> watchRequest(String id) {
    return _client
        .from(SupabaseTables.safeTradingRequests)
        .stream(primaryKey: ['id'])
        .eq('id', id)
        .map((rows) {
          if (rows.isEmpty) {
            throw StateError('Safe trading request not found: $id');
          }
          return SafeTradingRequestModel.fromJson(rows.first);
        });
  }

  /// Streams the safe-trading request associated with a conversation, or
  /// `null` if none exists yet. Used by chat UI to toggle the "request safe
  /// trading" call-to-action in real time.
  Stream<SafeTradingRequestModel?> watchRequestForConversation(
    String conversationId,
  ) {
    return _client
        .from(SupabaseTables.safeTradingRequests)
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .map((rows) {
          if (rows.isEmpty) return null;
          // A conversation can only have one active request at a time, but
          // defensively pick the newest row if more appear.
          rows.sort((a, b) {
            final aDate = DateTime.tryParse(a['created_at']?.toString() ?? '');
            final bDate = DateTime.tryParse(b['created_at']?.toString() ?? '');
            if (aDate == null || bDate == null) return 0;
            return bDate.compareTo(aDate);
          });
          return SafeTradingRequestModel.fromJson(rows.first);
        });
  }

  /// Buyer or seller raises a dispute. State change happens server-side.
  Future<Either<Failure, Unit>> dispute({
    required String id,
    String? reason,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/api/safe-trading/$id/dispute',
        data: {if (reason != null && reason.isNotEmpty) 'reason': reason},
      );
      return const Right(unit);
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
    return e.message ?? 'Network error while contacting safe trading service.';
  }
}

final safeTradingRepositoryProvider = Provider<SafeTradingRepository>((ref) {
  return SafeTradingRepository(
    dio: ref.watch(dioProvider),
    client: ref.watch(supabaseClientProvider),
  );
});

final safeTradingRequestProvider =
    StreamProvider.family<SafeTradingRequestModel, String>((ref, id) {
  return ref.watch(safeTradingRepositoryProvider).watchRequest(id);
});

final safeTradingRequestForConversationProvider =
    StreamProvider.family<SafeTradingRequestModel?, String>((ref, conversationId) {
  return ref
      .watch(safeTradingRepositoryProvider)
      .watchRequestForConversation(conversationId);
});
