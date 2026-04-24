import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../shared/providers/supabase_provider.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../data/profile_repository.dart';

part 'profile_provider.g.dart';

@riverpod
ProfileRepository profileRepository(Ref ref) {
  return ProfileRepository(ref.watch(supabaseClientProvider));
}

@riverpod
Future<UserModel> currentUserProfile(Ref ref) async {
  final userId = ref.watch(currentUserProvider)?.id;
  if (userId == null) {
    throw const AppException('Not signed in.');
  }
  final result = await ref.watch(profileRepositoryProvider).getProfile(userId);
  return result.getOrElse((failure) => throw AppException(failure.message));
}
