import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../shared/providers/supabase_provider.dart';
import '../../data/auth_repository.dart';

part 'auth_provider.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) {
  final repository = AuthRepository(ref.watch(supabaseClientProvider), googleWebClientId: AppConstants.googleWebClientId, googleIosClientId: AppConstants.googleIosClientId, authRedirectUrl: AppConstants.authRedirectUrl);
  ref.onDispose(repository.disposeDeepLinks);
  return repository;
}

@riverpod
Stream<AuthState> authState(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange;
}

@riverpod
User? currentUser(Ref ref) {
  return ref.watch(authStateProvider).value?.session?.user;
}
