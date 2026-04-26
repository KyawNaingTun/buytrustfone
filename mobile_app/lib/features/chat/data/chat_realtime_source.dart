import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../domain/models/message_model.dart';

class ChatRealtimeSource {
  ChatRealtimeSource(this._client);

  final SupabaseClient _client;

  Stream<List<MessageModel>> messagesStream(String conversationId) {
    return _client
        .from(SupabaseTables.messages)
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true)
        .map((rows) => rows.map(MessageModel.fromJson).toList());
  }
}
