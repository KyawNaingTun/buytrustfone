import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../shared/providers/dio_provider.dart';
import '../../../../shared/providers/supabase_provider.dart';
import '../../data/chat_realtime_source.dart';
import '../../data/chat_repository.dart';
import '../models/conversation_model.dart';
import '../models/conversation_participant_model.dart';
import '../models/conversation_summary_model.dart';
import '../models/message_model.dart';

part 'chat_provider.g.dart';

@riverpod
ChatRealtimeSource chatRealtimeSource(Ref ref) {
  return ChatRealtimeSource(ref.watch(supabaseClientProvider));
}

@riverpod
ChatRepository chatRepository(Ref ref) {
  return ChatRepository(
    ref.watch(dioProvider),
    ref.watch(supabaseClientProvider),
  );
}

@riverpod
Stream<List<MessageModel>> messagesStream(Ref ref, String conversationId) {
  return ref
      .watch(chatRealtimeSourceProvider)
      .messagesStream(conversationId);
}

@riverpod
Future<List<MessageModel>> initialMessages(
  Ref ref,
  String conversationId,
) async {
  final result = await ref
      .watch(chatRepositoryProvider)
      .fetchMessages(conversationId);
  return result.getOrElse((failure) => throw AppException(failure.message));
}

@riverpod
Future<ConversationModel> conversation(
  Ref ref,
  String conversationId,
) async {
  final result = await ref
      .watch(chatRepositoryProvider)
      .getConversation(conversationId);
  return result.getOrElse((failure) => throw AppException(failure.message));
}

@riverpod
Future<List<ConversationSummaryModel>> userConversations(
  Ref ref,
  String userId,
) async {
  final result = await ref
      .watch(chatRepositoryProvider)
      .listUserConversations(userId);
  return result.getOrElse((failure) => throw AppException(failure.message));
}

@riverpod
Future<List<ConversationParticipantModel>> conversationParticipants(
  Ref ref,
  String conversationId,
) async {
  final result = await ref
      .watch(chatRepositoryProvider)
      .getParticipants(conversationId);
  return result.getOrElse((failure) => throw AppException(failure.message));
}
