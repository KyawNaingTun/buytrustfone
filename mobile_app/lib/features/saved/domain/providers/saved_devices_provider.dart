import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/providers/auth_provider.dart';
import '../../data/saved_devices_repository.dart';

/// Set of saved device-ids for the currently signed-in user. Empty when no
/// session. Updates live via Supabase Realtime + optimistic local toggle.
class SavedDevicesNotifier extends Notifier<Set<String>> {
  StreamSubscription<Set<String>>? _sub;

  @override
  Set<String> build() {
    ref.onDispose(() => _sub?.cancel());

    // Re-bind the realtime subscription whenever the auth state flips.
    final user = ref.watch(currentUserProvider);
    _sub?.cancel();
    if (user == null) {
      _sub = null;
      return <String>{};
    }
    final repo = ref.watch(savedDevicesRepositoryProvider);
    _sub = repo.watchSavedIds(user.id).listen(
          (ids) => state = ids,
          onError: (_) {},
        );
    // Start empty — the realtime listener replaces this with the real set as
    // soon as Supabase emits. Returning `state` here would crash because the
    // notifier hasn't finished building yet ("Tried to read the state of an
    // uninitialized provider").
    return <String>{};
  }

  bool isSaved(String deviceId) => state.contains(deviceId);

  /// Toggle save status for the given device. No-op when signed out — UI
  /// gates this with a sign-in prompt before calling.
  ///
  /// Returns a record describing the outcome so the caller can show a toast:
  /// - `nowSaved` — the new saved state (`true` after a successful save,
  ///   `false` after a successful unsave). On failure it equals what the
  ///   state was BEFORE the call (i.e. the rollback target).
  /// - `error` — failure message, or `null` on success.
  Future<({bool nowSaved, String? error})> toggle(String deviceId) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      return (nowSaved: state.contains(deviceId), error: null);
    }
    final repo = ref.read(savedDevicesRepositoryProvider);
    final wasSaved = state.contains(deviceId);

    // Optimistic local update so the heart icon flips instantly.
    state = wasSaved ? (state.toSet()..remove(deviceId)) : (state.toSet()..add(deviceId));

    final result = wasSaved
        ? await repo.unsave(userId: user.id, deviceId: deviceId)
        : await repo.save(userId: user.id, deviceId: deviceId);

    // Roll back on failure. Realtime will reconcile in the success path.
    return result.match<({bool nowSaved, String? error})>(
      (failure) {
        state = wasSaved ? (state.toSet()..add(deviceId)) : (state.toSet()..remove(deviceId));
        return (nowSaved: wasSaved, error: failure.message);
      },
      (_) => (nowSaved: !wasSaved, error: null),
    );
  }
}

final savedDevicesProvider =
    NotifierProvider<SavedDevicesNotifier, Set<String>>(
  SavedDevicesNotifier.new,
);
