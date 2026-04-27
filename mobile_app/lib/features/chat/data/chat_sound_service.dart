import 'dart:developer' as developer;

import 'package:audioplayers/audioplayers.dart';

/// Plays short UI sounds for chat sent/received events.
///
/// Failures (missing asset, codec error, platform unavailable) are swallowed
/// and logged — the feature is non-essential and must never disrupt chat flow.
class ChatSoundService {
  ChatSoundService();

  static const _sentAsset = 'sounds/message_sent.mp3';
  static const _receivedAsset = 'sounds/message_received.mp3';

  final AudioPlayer _sentPlayer = AudioPlayer(playerId: 'chat_sent')
    ..setReleaseMode(ReleaseMode.stop);
  final AudioPlayer _receivedPlayer = AudioPlayer(playerId: 'chat_received')
    ..setReleaseMode(ReleaseMode.stop);

  Future<void> playSent() => _play(_sentPlayer, _sentAsset);
  Future<void> playReceived() => _play(_receivedPlayer, _receivedAsset);

  Future<void> _play(AudioPlayer player, String asset) async {
    try {
      await player.stop();
      await player.play(AssetSource(asset), volume: 0.6);
    } catch (e, s) {
      developer.log(
        'Failed to play chat sound: $asset',
        name: 'chat.sounds',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> dispose() async {
    await _sentPlayer.dispose();
    await _receivedPlayer.dispose();
  }
}
