import 'dart:async';
import 'dart:io' show Platform;

import 'package:app_links/app_links.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/models/user_model.dart';

class AuthRepository {
  AuthRepository(
    this._client, {
    required String googleWebClientId,
    required String googleIosClientId,
    required String authRedirectUrl,
  })  : _googleWebClientId = googleWebClientId,
        _googleIosClientId = googleIosClientId,
        _authRedirectUrl = authRedirectUrl;

  final SupabaseClient _client;
  final String _googleWebClientId;
  final String _googleIosClientId;
  final String _authRedirectUrl;

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _deepLinkSubscription;
  bool _googleInitialized = false;

  Session? get currentSession => _client.auth.currentSession;

  User? get currentAuthUser => _client.auth.currentUser;

  Stream<AuthState> authStateChanges() => _client.auth.onAuthStateChange;

  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }

  Future<AuthResponse> signUpWithPassword({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: name == null ? null : {'name': name},
      );
      final userId = response.user?.id;
      if (userId != null) {
        await _client.from(SupabaseTables.users).upsert({
          'id': userId,
          'name': ?name,
        });
      }
      return response;
    } on AuthException catch (e) {
      throw AppException(e.message);
    } on PostgrestException catch (e) {
      throw AppException(e.message);
    }
  }

  Future<AuthResponse> signInWithGoogle() async {
    try {
      await _ensureGoogleInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AppException('Google sign-in returned no ID token.');
      }
      final authorization = await account.authorizationClient
          .authorizationForScopes(const ['email', 'profile']);
      return await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: authorization?.accessToken,
      );
    } on GoogleSignInException catch (e) {
      throw AppException(e.toString());
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }

  Future<bool> signInWithFacebook() async {
    try {
      return await _client.auth.signInWithOAuth(
        OAuthProvider.facebook,
        redirectTo: _authRedirectUrl,
      );
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }

  Future<void> sendPhoneOtp(String phone, {String? name}) async {
    try {
      await _client.auth.signInWithOtp(
        phone: phone,
        data: (name != null && name.isNotEmpty) ? {'name': name} : null,
      );
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }

  Future<AuthResponse> verifyPhoneOtp({
    required String phone,
    required String token,
    String? name,
  }) async {
    try {
      final response = await _client.auth.verifyOTP(
        phone: phone,
        token: token,
        type: OtpType.sms,
      );
      final userId = response.user?.id;
      if (userId != null) {
        final profile = <String, dynamic>{'id': userId, 'phone': phone};
        if (name != null && name.isNotEmpty) {
          profile['name'] = name;
        }
        await _client.from(SupabaseTables.users).upsert(profile);
      }
      return response;
    } on AuthException catch (e) {
      throw AppException(e.message);
    } on PostgrestException catch (e) {
      throw AppException(e.message);
    }
  }

  /// Request an OTP to attach (or change) the phone number for the currently
  /// signed-in user. Use [verifyPhoneChangeOtp] to confirm.
  Future<void> requestPhoneChangeOtp(String phone) async {
    try {
      await _client.auth.updateUser(UserAttributes(phone: phone));
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }

  /// Verify the OTP for a phone change. On success, [auth.currentUser.phone]
  /// is updated and the public `users.phone` row is mirrored.
  Future<void> verifyPhoneChangeOtp({
    required String phone,
    required String token,
  }) async {
    try {
      final response = await _client.auth.verifyOTP(
        phone: phone,
        token: token,
        type: OtpType.phoneChange,
      );
      final userId = response.user?.id;
      if (userId != null) {
        await _client
            .from(SupabaseTables.users)
            .upsert({'id': userId, 'phone': phone});
      }
    } on AuthException catch (e) {
      throw AppException(e.message);
    } on PostgrestException catch (e) {
      throw AppException(e.message);
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: _authRedirectUrl,
      );
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }

  Future<void> signOut() async {
    try {
      if (_googleInitialized) {
        try {
          await GoogleSignIn.instance.signOut();
        } on GoogleSignInException {
          // ignore — we still want to sign out of Supabase
        }
      }
      await _client.auth.signOut();
    } on AuthException catch (e) {
      throw AppException(e.message);
    }
  }

  Future<UserModel?> fetchProfile(String userId) async {
    try {
      final data = await _client
          .from(SupabaseTables.users)
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (data == null) return null;
      return UserModel.fromJson(data);
    } on PostgrestException catch (e) {
      throw AppException(e.message);
    }
  }

  Future<void> initDeepLinks() async {
    if (_deepLinkSubscription != null) return;
    final initial = await _appLinks.getInitialLink();
    if (initial != null) {
      await _handleAuthCallback(initial);
    }
    _deepLinkSubscription = _appLinks.uriLinkStream.listen(_handleAuthCallback);
  }

  Future<void> disposeDeepLinks() async {
    await _deepLinkSubscription?.cancel();
    _deepLinkSubscription = null;
  }

  Future<void> _handleAuthCallback(Uri uri) async {
    if (!_isAuthCallback(uri)) return;
    try {
      await _client.auth.getSessionFromUrl(uri);
    } on AuthException {
      // Supabase's own listener may have already consumed the callback.
    }
  }

  bool _isAuthCallback(Uri uri) {
    final params = uri.queryParameters;
    final fragmentParams = Uri.splitQueryString(uri.fragment);
    return params.containsKey('code') ||
        params.containsKey('error') ||
        fragmentParams.containsKey('access_token') ||
        fragmentParams.containsKey('error');
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      clientId: Platform.isIOS && _googleIosClientId.isNotEmpty
          ? _googleIosClientId
          : null,
      serverClientId:
          _googleWebClientId.isEmpty ? null : _googleWebClientId,
    );
    _googleInitialized = true;
  }
}
