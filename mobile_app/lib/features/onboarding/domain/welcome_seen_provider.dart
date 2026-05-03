import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _prefsKey = 'welcome_seen';

/// Tracks whether the user has dismissed the welcome screen on this device.
/// Reset to false on sign-out so the welcome screen shows again next launch.
class WelcomeSeenNotifier extends Notifier<bool> {
  SharedPreferences? _prefs;

  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    _prefs = await SharedPreferences.getInstance();
    state = _prefs!.getBool(_prefsKey) ?? false;
  }

  Future<void> markSeen() async {
    state = true;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool(_prefsKey, true);
  }

  Future<void> reset() async {
    state = false;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.remove(_prefsKey);
  }
}

final welcomeSeenProvider =
    NotifierProvider<WelcomeSeenNotifier, bool>(WelcomeSeenNotifier.new);
