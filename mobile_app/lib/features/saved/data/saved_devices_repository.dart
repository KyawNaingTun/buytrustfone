import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/failure.dart';
import '../../../shared/providers/supabase_provider.dart';
import '../../devices/data/device_repository.dart';
import '../../devices/domain/models/device_model.dart';
import '../../devices/domain/providers/device_provider.dart';

class SavedDevicesRepository {
  SavedDevicesRepository(this._client, this._deviceRepository);

  final SupabaseClient _client;
  final DeviceRepository _deviceRepository;

  /// Live set of device-ids the [userId] has saved.
  Stream<Set<String>> watchSavedIds(String userId) {
    return _client
        .from(SupabaseTables.savedDevices)
        .stream(primaryKey: ['user_id', 'device_id'])
        .eq('user_id', userId)
        .map((rows) => {
              for (final r in rows)
                if (r['device_id'] is String) r['device_id'] as String,
            });
  }

  /// One-shot fetch of full device data for a user's saved list, newest first.
  Future<Either<Failure, List<DeviceModel>>> getSavedDevices({
    required String userId,
    required String lang,
  }) async {
    try {
      final rows = await _client
          .from(SupabaseTables.savedDevices)
          .select('device_id, created_at')
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      final ids = [
        for (final r in rows)
          if (r['device_id'] is String) r['device_id'] as String,
      ];
      if (ids.isEmpty) return const Right([]);
      final devices = <DeviceModel>[];
      for (final id in ids) {
        final result = await _deviceRepository.getDeviceById(id, lang: lang);
        result.match((_) {}, devices.add);
      }
      return Right(devices);
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, Unit>> save({
    required String userId,
    required String deviceId,
  }) async {
    try {
      await _client.from(SupabaseTables.savedDevices).upsert(
        {'user_id': userId, 'device_id': deviceId},
        onConflict: 'user_id,device_id',
      );
      return const Right(unit);
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, Unit>> unsave({
    required String userId,
    required String deviceId,
  }) async {
    try {
      await _client
          .from(SupabaseTables.savedDevices)
          .delete()
          .eq('user_id', userId)
          .eq('device_id', deviceId);
      return const Right(unit);
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}

final savedDevicesRepositoryProvider =
    Provider<SavedDevicesRepository>((ref) {
  return SavedDevicesRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(deviceRepositoryProvider),
  );
});
