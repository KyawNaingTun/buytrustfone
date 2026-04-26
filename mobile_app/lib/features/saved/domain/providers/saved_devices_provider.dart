import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _prefsKey = 'saved_device_ids';

class SavedDevicesNotifier extends Notifier<Set<String>> {
  SharedPreferences? _prefs;

  @override
  Set<String> build() {
    _load();
    return <String>{};
  }

  Future<void> _load() async {
    _prefs = await SharedPreferences.getInstance();
    final ids = _prefs!.getStringList(_prefsKey) ?? const <String>[];
    state = ids.toSet();
  }

  bool isSaved(String deviceId) => state.contains(deviceId);

  Future<void> toggle(String deviceId) async {
    final next = {...state};
    if (!next.add(deviceId)) {
      next.remove(deviceId);
    }
    state = next;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setStringList(_prefsKey, next.toList());
  }
}

final savedDevicesProvider =
    NotifierProvider<SavedDevicesNotifier, Set<String>>(
  SavedDevicesNotifier.new,
);
