import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../domain/models/notification_model.dart';

class NotificationsRepository {
  NotificationsRepository(this._client);

  final SupabaseClient _client;

  Future<List<NotificationModel>> list({
    required String userId,
    int limit = 50,
  }) async {
    final response = await _client
        .from(SupabaseTables.notifications)
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List)
        .map((row) => NotificationModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<int> unreadCount(String userId) async {
    final response = await _client
        .from(SupabaseTables.notifications)
        .select('id')
        .eq('user_id', userId)
        .eq('is_read', false);
    return (response as List).length;
  }

  Future<void> markAsRead(String notificationId) async {
    await _client
        .from(SupabaseTables.notifications)
        .update({'is_read': true}).eq('id', notificationId);
  }

  Future<void> markAllAsRead(String userId) async {
    await _client
        .from(SupabaseTables.notifications)
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('is_read', false);
  }
}
