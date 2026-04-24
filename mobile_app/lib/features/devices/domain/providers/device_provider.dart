import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../shared/providers/supabase_provider.dart';
import '../../data/device_repository.dart';
import '../models/device_model.dart';

part 'device_provider.g.dart';

@riverpod
DeviceRepository deviceRepository(Ref ref) {
  return DeviceRepository(ref.watch(supabaseClientProvider));
}

@riverpod
Future<List<DeviceModel>> activeDevices(Ref ref) async {
  final result = await ref.watch(deviceRepositoryProvider).getActiveDevices();
  return result.getOrElse((failure) => throw AppException(failure.message));
}

@riverpod
Future<DeviceModel> deviceDetail(Ref ref, String id) async {
  final result = await ref.watch(deviceRepositoryProvider).getDeviceById(id);
  return result.getOrElse((failure) => throw AppException(failure.message));
}

@riverpod
Future<List<DeviceModel>> devicesBySeller(Ref ref, String sellerId) async {
  final result = await ref
      .watch(deviceRepositoryProvider)
      .getDevicesBySeller(sellerId);
  return result.getOrElse((failure) => throw AppException(failure.message));
}

final brandsProvider = FutureProvider.autoDispose<List<BrandModel>>((ref) async {
  final result = await ref.watch(deviceRepositoryProvider).getBrands();
  return result.getOrElse((failure) => throw AppException(failure.message));
});

final categoriesProvider =
    FutureProvider.autoDispose<List<CategoryModel>>((ref) async {
  final result = await ref.watch(deviceRepositoryProvider).getCategories();
  return result.getOrElse((failure) => throw AppException(failure.message));
});

final conditionsProvider =
    FutureProvider.autoDispose<List<ConditionModel>>((ref) async {
  final result = await ref.watch(deviceRepositoryProvider).getConditions();
  return result.getOrElse((failure) => throw AppException(failure.message));
});
