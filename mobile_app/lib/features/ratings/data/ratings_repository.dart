import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/failure.dart';
import '../domain/models/rating_model.dart';

class RatingsRepository {
  RatingsRepository(this._client);

  final SupabaseClient _client;

  static const _select = '*, rater:users!rater_id(name, avatar_url)';

  Future<Either<Failure, List<RatingModel>>> getRatingsForUser(
    String userId, {
    int limit = 100,
  }) async {
    try {
      final rows = await _client
          .from(SupabaseTables.ratings)
          .select(_select)
          .eq('ratee_id', userId)
          .order('created_at', ascending: false)
          .limit(limit);
      return Right(rows.map(RatingModel.fromJson).toList());
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, RatingModel>> submitRating({
    required String raterId,
    required String rateeId,
    required int score,
    String? deviceId,
    String? comment,
  }) async {
    if (score < 1 || score > 5) {
      return const Left(
        ValidationFailure('Rating must be between 1 and 5.'),
      );
    }
    if (raterId == rateeId) {
      return const Left(ValidationFailure('You cannot rate yourself.'));
    }
    try {
      final row = await _client
          .from(SupabaseTables.ratings)
          .insert({
            'rater_id': raterId,
            'ratee_id': rateeId,
            'score': score,
            'device_id': ?deviceId,
            'comment': ?comment,
          })
          .select(_select)
          .single();
      return Right(RatingModel.fromJson(row));
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}
