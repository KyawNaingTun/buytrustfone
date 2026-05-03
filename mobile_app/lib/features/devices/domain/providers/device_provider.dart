import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/locale/locale_provider.dart';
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
  final lang = ref.watch(langProvider);
  final result = await ref
      .watch(deviceRepositoryProvider)
      .getActiveDevices(lang: lang);
  return result.getOrElse((failure) => throw AppException(failure.message));
}

@riverpod
Future<DeviceModel> deviceDetail(Ref ref, String id) async {
  final lang = ref.watch(langProvider);
  final result = await ref
      .watch(deviceRepositoryProvider)
      .getDeviceById(id, lang: lang);
  return result.getOrElse((failure) => throw AppException(failure.message));
}

@riverpod
Future<List<DeviceModel>> devicesBySeller(Ref ref, String sellerId) async {
  final lang = ref.watch(langProvider);
  final result = await ref
      .watch(deviceRepositoryProvider)
      .getDevicesBySeller(sellerId, lang: lang);
  return result.getOrElse((failure) => throw AppException(failure.message));
}

final brandsProvider = FutureProvider.autoDispose<List<BrandModel>>((
  ref,
) async {
  final lang = ref.watch(langProvider);
  final result = await ref
      .watch(deviceRepositoryProvider)
      .getBrands(lang: lang);
  return result.getOrElse((failure) => throw AppException(failure.message));
});

final categoriesProvider = FutureProvider.autoDispose<List<CategoryModel>>((
  ref,
) async {
  final lang = ref.watch(langProvider);
  final result = await ref
      .watch(deviceRepositoryProvider)
      .getCategories(lang: lang);
  return result.getOrElse((failure) => throw AppException(failure.message));
});

final conditionsProvider = FutureProvider.autoDispose<List<ConditionModel>>((
  ref,
) async {
  final lang = ref.watch(langProvider);
  final result = await ref
      .watch(deviceRepositoryProvider)
      .getConditions(lang: lang);
  return result.getOrElse((failure) => throw AppException(failure.message));
});

final collectionsProvider = FutureProvider.autoDispose<List<CollectionModel>>((
  ref,
) async {
  final lang = ref.watch(langProvider);
  final result = await ref
      .watch(deviceRepositoryProvider)
      .getCollections(lang: lang);
  return result.getOrElse((failure) => throw AppException(failure.message));
});

final collectionByIdProvider = FutureProvider.autoDispose
    .family<CollectionModel, String>((ref, id) async {
  final lang = ref.watch(langProvider);
  final result = await ref
      .watch(deviceRepositoryProvider)
      .getCollectionById(id, lang: lang);
  return result.getOrElse((failure) => throw AppException(failure.message));
});
