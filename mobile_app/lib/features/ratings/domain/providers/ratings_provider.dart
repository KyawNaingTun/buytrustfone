import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../shared/providers/supabase_provider.dart';
import '../../data/ratings_repository.dart';
import '../models/rating_model.dart';

part 'ratings_provider.g.dart';

@riverpod
RatingsRepository ratingsRepository(Ref ref) {
  return RatingsRepository(ref.watch(supabaseClientProvider));
}

@riverpod
Future<List<RatingModel>> userRatings(Ref ref, String userId) async {
  final result = await ref
      .watch(ratingsRepositoryProvider)
      .getRatingsForUser(userId);
  return result.getOrElse((failure) => throw AppException(failure.message));
}
