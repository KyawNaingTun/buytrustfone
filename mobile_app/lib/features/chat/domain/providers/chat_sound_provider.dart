import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/supabase_constants.dart';
import '../../../../shared/providers/supabase_provider.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../data/chat_sound_service.dart';

const _prefsKey = 'chat_sounds_enabled';

class ChatSoundsEnabledNotifier extends Notifier<bool> {
  SharedPreferences? _prefs;

  @override
  bool build() {
    _load();
    return true;
  }

  Future<void> _load() async {
    _prefs = await SharedPreferences.getInstance();
    state = _prefs!.getBool(_prefsKey) ?? true;
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool(_prefsKey, value);
  }
}

final chatSoundsEnabledProvider =
    NotifierProvider<ChatSoundsEnabledNotifier, bool>(
  ChatSoundsEnabledNotifier.new,
);

/// Holds the conversation id the user is currently viewing (i.e. ChatScreen is
/// the foreground route). Null when no chat is open. Inbound sounds are
/// suppressed for this conversation.
class CurrentlyViewingConversationNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? conversationId) => state = conversationId;
}

final currentlyViewingConversationProvider =
    NotifierProvider<CurrentlyViewingConversationNotifier, String?>(
  CurrentlyViewingConversationNotifier.new,
);

final chatSoundServiceProvider = Provider<ChatSoundService>((ref) {
  final service = ChatSoundService();
  ref.onDispose(service.dispose);
  return service;
});

/// Subscribes to the messages realtime stream and plays an inbound sound for
/// each new message that:
///   - was sent by someone other than the current user
///   - belongs to a conversation the user is not currently viewing
///   - arrives while the app is foregrounded
///
/// Skips the initial snapshot so historical messages don't fire on app boot.
/// Read once at app startup to begin listening; the provider stays alive for
/// the lifetime of the ProviderContainer.
final chatInboundSoundListenerProvider = Provider<void>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final subscriptionStart = DateTime.now().toUtc();
  final processedIds = <String>{};
  var sawInitialSnapshot = false;

  final stream = client
      .from(SupabaseTables.messages)
      .stream(primaryKey: ['id']);

  final sub = stream.listen((rows) {
    if (!sawInitialSnapshot) {
      sawInitialSnapshot = true;
      for (final row in rows) {
        final id = row['id'] as String?;
        if (id != null) processedIds.add(id);
      }
      return;
    }

    final currentUserId = ref.read(currentUserProvider)?.id;
    final viewingId = ref.read(currentlyViewingConversationProvider);
    final enabled = ref.read(chatSoundsEnabledProvider);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final isForeground = lifecycle == AppLifecycleState.resumed;

    if (!enabled || !isForeground || currentUserId == null) {
      for (final row in rows) {
        final id = row['id'] as String?;
        if (id != null) processedIds.add(id);
      }
      return;
    }

    final newest = _findNewestUnprocessedInbound(
      rows: rows,
      processedIds: processedIds,
      currentUserId: currentUserId,
      viewingConversationId: viewingId,
      subscriptionStart: subscriptionStart,
    );

    if (newest != null) {
      ref.read(chatSoundServiceProvider).playReceived();
    }
  });

  ref.onDispose(sub.cancel);
});

Map<String, dynamic>? _findNewestUnprocessedInbound({
  required List<Map<String, dynamic>> rows,
  required Set<String> processedIds,
  required String currentUserId,
  required String? viewingConversationId,
  required DateTime subscriptionStart,
}) {
  Map<String, dynamic>? newest;
  DateTime? newestAt;
  for (final row in rows) {
    final id = row['id'] as String?;
    if (id == null) continue;
    if (!processedIds.add(id)) continue;
    final senderId = row['sender_id'] as String?;
    if (senderId == currentUserId) continue;
    final conversationId = row['conversation_id'] as String?;
    if (conversationId != null && conversationId == viewingConversationId) {
      continue;
    }
    final created = DateTime.tryParse(row['created_at'] as String? ?? '');
    if (created == null || !created.isAfter(subscriptionStart)) continue;
    if (newestAt == null || created.isAfter(newestAt)) {
      newestAt = created;
      newest = row;
    }
  }
  return newest;
}
