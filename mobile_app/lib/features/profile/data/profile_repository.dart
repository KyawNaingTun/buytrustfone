import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/failure.dart';
import '../../auth/domain/models/user_model.dart';

class ProfileRepository {
  ProfileRepository(this._client);

  final SupabaseClient _client;

  Future<Either<Failure, UserModel>> getProfile(String userId) async {
    try {
      final row = await _client
          .from(SupabaseTables.users)
          .select()
          .eq('id', userId)
          .single();
      return Right(UserModel.fromJson(row));
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, UserModel>> updateProfile({
    required String userId,
    String? name,
    String? city,
    String? state,
    String? country,
    String? phone,
  }) async {
    try {
      final updated = await _client
          .from(SupabaseTables.users)
          .update({
            'name': ?name,
            'city': ?city,
            'state': ?state,
            'country': ?country,
            'phone': ?phone,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId)
          .select()
          .single();
      return Right(UserModel.fromJson(updated));
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, String>> uploadAvatar({
    required String userId,
    required String localPath,
  }) async {
    try {
      final compressed = await FlutterImageCompress.compressWithFile(
        localPath,
        quality: 85,
        minWidth: 512,
        minHeight: 512,
      );
      if (compressed == null) {
        return const Left(StorageFailure('Image compression failed.'));
      }
      final storagePath =
          '$userId/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _client.storage
          .from(SupabaseBuckets.avatars)
          .uploadBinary(
            storagePath,
            Uint8List.fromList(compressed),
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: true,
            ),
          );
      final url = _client.storage
          .from(SupabaseBuckets.avatars)
          .getPublicUrl(storagePath);
      await _client
          .from(SupabaseTables.users)
          .update({
            'avatar_url': url,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);
      return Right(url);
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } on StorageException catch (e) {
      return Left(StorageFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
