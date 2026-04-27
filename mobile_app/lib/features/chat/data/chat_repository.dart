import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/failure.dart';
import '../../../core/utils/contact_info_guard.dart';
import '../domain/models/conversation_model.dart';
import '../domain/models/conversation_participant_model.dart';
import '../domain/models/conversation_summary_model.dart';
import '../domain/models/message_model.dart';

class ChatRepository {
  ChatRepository(this._dio, this._client);

  final Dio _dio;
  final SupabaseClient _client;

  static const _sendMessagePath = '/api/chat/message';
  static const _markReadPathPrefix = '/api/chat/conversations';

  Future<Either<Failure, MessageModel>> sendMessage({
    required String conversationId,
    required String content,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure('Message cannot be empty.'));
    }
    if (ContactInfoGuard.hasContactInfo(trimmed)) {
      return const Left(
        ValidationFailure(
          'Sharing contact information is not allowed in chat.',
        ),
      );
    }
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _sendMessagePath,
        data: {
          'conversation_id': conversationId,
          'content': trimmed,
        },
      );
      final body = response.data;
      final payload = body?['data'];
      if (payload is! Map<String, dynamic>) {
        return const Left(NetworkFailure('Empty response from server.'));
      }
      return Right(MessageModel.fromJson(payload));
    } on DioException catch (e) {
      return Left(NetworkFailure(_dioErrorMessage(e)));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<MessageModel>>> fetchMessages(
    String conversationId, {
    int limit = 50,
  }) async {
    try {
      final rows = await _client
          .from(SupabaseTables.messages)
          .select()
          .eq('conversation_id', conversationId)
          .order('created_at')
          .limit(limit);
      return Right(rows.map(MessageModel.fromJson).toList());
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, ConversationModel>> getConversation(
    String conversationId,
  ) async {
    try {
      final row = await _client
          .from(SupabaseTables.conversations)
          .select()
          .eq('id', conversationId)
          .single();
      return Right(ConversationModel.fromJson(row));
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<ConversationSummaryModel>>> listUserConversations(
    String userId,
  ) async {
    try {
      final rows = await _client.rpc(
        'get_user_conversations',
        params: {'p_user_id': userId},
      );
      final list = (rows as List<dynamic>).cast<Map<String, dynamic>>();
      final summaries = list.map(_mapSummary).toList();
      return Right(summaries);
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, void>> markConversationRead(
    String conversationId,
  ) async {
    try {
      await _dio.post<void>('$_markReadPathPrefix/$conversationId/read');
      return const Right(null);
    } on DioException catch (e) {
      return Left(NetworkFailure(_dioErrorMessage(e)));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  ConversationSummaryModel _mapSummary(Map<String, dynamic> row) {
    final lastMessageAt = row['last_message_at'] is String
        ? DateTime.tryParse(row['last_message_at'] as String)
        : null;
    final lastReadAt = row['last_read_at'] is String
        ? DateTime.tryParse(row['last_read_at'] as String)
        : null;
    return ConversationSummaryModel(
      id: row['id'] as String,
      buyerId: row['buyer_id'] as String,
      sellerId: row['seller_id'] as String,
      deviceId: row['device_id'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
      deviceTitle: row['device_title'] as String?,
      deviceImageUrl: row['device_image_url'] as String?,
      otherUserName: row['other_user_name'] as String?,
      otherUserAvatarUrl: row['other_user_avatar_url'] as String?,
      lastMessage: row['last_message'] as String?,
      lastMessageAt: lastMessageAt,
      isGroupChat: row['is_group_chat'] == true,
      unreadCount: (row['unread_count'] as num?)?.toInt() ?? 0,
      lastReadAt: lastReadAt,
    );
  }

  Future<Either<Failure, List<ConversationParticipantModel>>> getParticipants(
    String conversationId,
  ) async {
    try {
      final rows = await _client
          .from(SupabaseTables.conversationParticipants)
          .select('*, user:users(name, avatar_url)')
          .eq('conversation_id', conversationId)
          .order('joined_at');
      return Right(
        rows.map(ConversationParticipantModel.fromJson).toList(),
      );
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  String _dioErrorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    if (data is Map && data['error'] is String) {
      return data['error'] as String;
    }
    return e.message ?? 'Network error';
  }
}
