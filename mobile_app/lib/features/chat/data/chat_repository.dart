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
      final rows = await _client
          .from(SupabaseTables.conversations)
          .select(
            '*, '
            'buyer:users!conversations_buyer_id_fkey(id, name, avatar_url), '
            'seller:users!conversations_seller_id_fkey(id, name, avatar_url), '
            'device:devices(id, title, device_images(url, is_primary)), '
            'messages(content, created_at)',
          )
          .or('buyer_id.eq.$userId,seller_id.eq.$userId')
          .order('created_at', ascending: false);
      final summaries = rows
          .map((row) => _mapSummary(row, userId))
          .toList()
        ..sort((a, b) {
          final aTs = a.lastMessageAt ?? a.createdAt;
          final bTs = b.lastMessageAt ?? b.createdAt;
          return bTs.compareTo(aTs);
        });
      return Right(summaries);
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  ConversationSummaryModel _mapSummary(
    Map<String, dynamic> row,
    String currentUserId,
  ) {
    final buyerId = row['buyer_id'] as String;
    final sellerId = row['seller_id'] as String;
    final buyer = row['buyer'] as Map<String, dynamic>?;
    final seller = row['seller'] as Map<String, dynamic>?;
    final other = currentUserId == buyerId ? seller : buyer;

    final device = row['device'] as Map<String, dynamic>?;
    String? deviceImageUrl;
    if (device != null) {
      final images = (device['device_images'] as List<dynamic>?) ?? const [];
      if (images.isNotEmpty) {
        final primary = images.cast<Map<String, dynamic>>().firstWhere(
              (i) => i['is_primary'] == true,
              orElse: () => images.first as Map<String, dynamic>,
            );
        deviceImageUrl = primary['url'] as String?;
      }
    }

    final messages = (row['messages'] as List<dynamic>?) ?? const [];
    String? lastMessage;
    DateTime? lastMessageAt;
    for (final raw in messages) {
      final m = raw as Map<String, dynamic>;
      final created = DateTime.tryParse(m['created_at'] as String? ?? '');
      if (created == null) continue;
      if (lastMessageAt == null || created.isAfter(lastMessageAt)) {
        lastMessageAt = created;
        lastMessage = m['content'] as String?;
      }
    }

    return ConversationSummaryModel(
      id: row['id'] as String,
      buyerId: buyerId,
      sellerId: sellerId,
      deviceId: row['device_id'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
      deviceTitle: device?['title'] as String?,
      deviceImageUrl: deviceImageUrl,
      otherUserName: other?['name'] as String?,
      otherUserAvatarUrl: other?['avatar_url'] as String?,
      lastMessage: lastMessage,
      lastMessageAt: lastMessageAt,
      isGroupChat: row['is_group_chat'] == true,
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
