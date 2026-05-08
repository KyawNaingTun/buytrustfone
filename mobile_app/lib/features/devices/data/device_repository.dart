import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/failure.dart';
import '../domain/models/device_model.dart';

class DeviceRepository {
  DeviceRepository(this._client);

  final SupabaseClient _client;

  static const _deviceSelect =
      '*, '
      'brand:brands(*, brand_translations(name, lang_code)), '
      'category:categories(*, category_translations(name, lang_code)), '
      'condition:conditions(*, '
      'condition_translations(name, description, lang_code)), '
      'images:device_images(*), '
      'seller:users!devices_seller_id_fkey(id, name, avatar_url, is_verified), '
      'country:countries!devices_country_id_fkey(id, name, emoji), '
      'state:states!devices_state_id_fkey(id, name, name_my), '
      'city:cities!devices_city_id_fkey(id, name, name_my)';

  Future<Either<Failure, List<DeviceModel>>> getActiveDevices({required String lang, int page = 0, int pageSize = 20}) async {
    try {
      final from = page * pageSize;
      final to = from + pageSize - 1;
      final rows = await _client.from(SupabaseTables.devices).select(_deviceSelect).eq('status', 'active').order('created_at', ascending: false).range(from, to);
      return Right(rows.map((r) => DeviceModel.fromRow(r, lang)).toList());
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, DeviceModel>> getDeviceById(String id, {required String lang}) async {
    try {
      final row = await _client.from(SupabaseTables.devices).select(_deviceSelect).eq('id', id).single();
      return Right(DeviceModel.fromRow(row, lang));
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<DeviceModel>>> getDevicesBySeller(String sellerId, {required String lang}) async {
    try {
      final rows = await _client.from(SupabaseTables.devices).select(_deviceSelect).eq('seller_id', sellerId).order('created_at', ascending: false);
      return Right(rows.map((r) => DeviceModel.fromRow(r, lang)).toList());
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, DeviceModel>> createDevice({
    required String sellerId,
    required String title,
    required double price,
    required String lang,
    required int countryId,
    required int stateId,
    required int cityId,
    String? brandId,
    String? model,
    int? year,
    String? description,
    String? categoryId,
    String? conditionId,
    DeviceSpecsModel? specifications,
    List<String> features = const [],
    String warranty = 'none',
    int storeWarrantyMonths = 0,
    bool hasCertificate = false,
    String? certificateUrl,
  }) async {
    try {
      final inserted = await _client
          .from(SupabaseTables.devices)
          .insert({
            'seller_id': sellerId,
            'title': title,
            'price': price,
            'country_id': countryId,
            'state_id': stateId,
            'city_id': cityId,
            'brand_id': ?brandId,
            'model': ?model,
            'year': ?year,
            'description': ?description,
            'category_id': ?categoryId,
            'condition_id': ?conditionId,
            'specifications': ?specifications?.toJson(),
            'features': features,
            'warranty': warranty,
            'store_warranty_months': storeWarrantyMonths,
            'has_certificate': hasCertificate,
            'certificate_url': ?certificateUrl,
          })
          .select(_deviceSelect)
          .single();
      return Right(DeviceModel.fromRow(inserted, lang));
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, DeviceModel>> updateDevice({
    required String id,
    required String title,
    required double price,
    required String lang,
    required int countryId,
    required int stateId,
    required int cityId,
    String? brandId,
    String? model,
    int? year,
    String? description,
    String? categoryId,
    String? conditionId,
    DeviceSpecsModel? specifications,
    String warranty = 'none',
    int storeWarrantyMonths = 0,
    bool hasCertificate = false,
  }) async {
    try {
      final updated = await _client
          .from(SupabaseTables.devices)
          .update({
            'title': title,
            'price': price,
            'country_id': countryId,
            'state_id': stateId,
            'city_id': cityId,
            'brand_id': brandId,
            'model': model,
            'year': year,
            'description': description,
            'category_id': categoryId,
            'condition_id': conditionId,
            'specifications': specifications?.toJson(),
            'warranty': warranty,
            'store_warranty_months': storeWarrantyMonths,
            'has_certificate': hasCertificate,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .select(_deviceSelect)
          .single();
      return Right(DeviceModel.fromRow(updated, lang));
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, Unit>> deleteDeviceImage({required String imageId, String? storagePath}) async {
    try {
      if (storagePath != null && storagePath.isNotEmpty) {
        try {
          await _client.storage.from(SupabaseBuckets.deviceImages).remove([storagePath]);
        } on StorageException {
          // Continue: row deletion is the source of truth for the listing.
        }
      }
      await _client.from(SupabaseTables.deviceImages).delete().eq('id', imageId);
      return const Right(unit);
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, DeviceModel>> updateDeviceStatus({required String id, required String status, required String lang}) async {
    try {
      final updated = await _client.from(SupabaseTables.devices).update({'status': status}).eq('id', id).select(_deviceSelect).single();
      return Right(DeviceModel.fromRow(updated, lang));
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, Unit>> deleteDevice(String id) async {
    try {
      await _client.from(SupabaseTables.devices).delete().eq('id', id);
      return const Right(unit);
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<BrandModel>>> getBrands({required String lang}) async {
    try {
      final rows = await _client.from(SupabaseTables.brands).select('*, brand_translations(name, lang_code)').order('sort', ascending: true);
      return Right(rows.map((r) => BrandModel.fromRow(r, lang)).toList());
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<CategoryModel>>> getCategories({required String lang}) async {
    try {
      final rows = await _client.from(SupabaseTables.categories).select('*, category_translations(name, lang_code)').order('slug', ascending: true);
      return Right(rows.map((r) => CategoryModel.fromRow(r, lang)).toList());
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<ConditionModel>>> getConditions({required String lang}) async {
    try {
      final rows = await _client.from(SupabaseTables.conditions).select('*, condition_translations(name, description, lang_code)').order('sort', ascending: true);
      return Right(rows.map((r) => ConditionModel.fromRow(r, lang)).toList());
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<CollectionModel>>> getCollections({required String lang}) async {
    try {
      final rows = await _client
          .from(SupabaseTables.collections)
          .select(
            'id, slug, style, image_url, sort, '
            'collection_translations(name, description, lang_code), '
            'collection_devices(sort, device:devices!inner($_deviceSelect))',
          )
          .order('sort', ascending: true)
          .order('slug', ascending: true);
      final collections = rows
          .map((r) => CollectionModel.fromRow(r, lang))
          .where((c) => c.devices.isNotEmpty)
          .toList();
      return Right(collections);
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, CollectionModel>> getCollectionById(String id, {required String lang}) async {
    try {
      final row = await _client
          .from(SupabaseTables.collections)
          .select(
            'id, slug, style, image_url, sort, '
            'collection_translations(name, description, lang_code), '
            'collection_devices(sort, device:devices!inner($_deviceSelect))',
          )
          .eq('id', id)
          .single();
      return Right(CollectionModel.fromRow(row, lang));
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<DeviceImageModel>>> uploadDeviceImages({required String deviceId, required List<String> localPaths}) async {
    try {
      final uploaded = <DeviceImageModel>[];
      for (var i = 0; i < localPaths.length; i++) {
        final path = localPaths[i];
        final compressed = await FlutterImageCompress.compressWithFile(path, quality: 80, minWidth: 1080, minHeight: 1080);
        if (compressed == null) {
          return const Left(StorageFailure('Image compression failed.'));
        }
        final storagePath = '$deviceId/${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
        await _client.storage.from(SupabaseBuckets.deviceImages).uploadBinary(storagePath, Uint8List.fromList(compressed), fileOptions: const FileOptions(contentType: 'image/jpeg'));
        final publicUrl = _client.storage.from(SupabaseBuckets.deviceImages).getPublicUrl(storagePath);
        final row = await _client.from(SupabaseTables.deviceImages).insert({'device_id': deviceId, 'url': publicUrl, 'is_primary': i == 0, 'sort_order': i}).select().single();
        uploaded.add(DeviceImageModel.fromJson(row));
      }
      return Right(uploaded);
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } on StorageException catch (e) {
      return Left(StorageFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
