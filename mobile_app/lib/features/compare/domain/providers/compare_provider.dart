import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../devices/domain/models/device_model.dart';

enum CompareToggleResult { added, removed, full }

/// Holds up to [CompareNotifier.maxDevices] devices selected for side-by-side
/// comparison. Lives for the duration of the app session — not persisted.
class CompareNotifier extends Notifier<List<DeviceModel>> {
  static const int maxDevices = 2;

  @override
  List<DeviceModel> build() => const [];

  bool contains(String deviceId) => state.any((d) => d.id == deviceId);

  CompareToggleResult toggle(DeviceModel device) {
    if (contains(device.id)) {
      state = state.where((d) => d.id != device.id).toList(growable: false);
      return CompareToggleResult.removed;
    }
    if (state.length >= maxDevices) {
      return CompareToggleResult.full;
    }
    state = [...state, device];
    return CompareToggleResult.added;
  }

  void remove(String deviceId) {
    state = state.where((d) => d.id != deviceId).toList(growable: false);
  }

  void clear() {
    if (state.isEmpty) return;
    state = const [];
  }
}

final compareProvider =
    NotifierProvider<CompareNotifier, List<DeviceModel>>(CompareNotifier.new);
