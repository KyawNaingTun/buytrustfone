import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'core/flavor.dart';
import 'firebase_options_prod.dart';
import 'firebase_options_uat.dart';

/// Shared startup pipeline used by every flavor entry point. The flavor
/// itself is picked by `lib/main_<flavor>.dart`; environment values are
/// supplied via `--dart-define-from-file=env.<flavor>.json` and read here
/// via [AppConstants].
Future<void> bootstrap(Flavor flavor) async {
  WidgetsFlutterBinding.ensureInitialized();
  FlavorConfig.initialize(flavor);

  await Firebase.initializeApp(
    options: switch (flavor) {
      Flavor.prod => ProdFirebaseOptions.currentPlatform,
      Flavor.uat => UatFirebaseOptions.currentPlatform,
    },
  );
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );

  // Keep the Realtime socket's access token in sync with the auth session.
  // Without this, channels reuse the token captured at connect time and start
  // failing with `InvalidJWTToken: Token has expired ...`. We must NEVER push
  // an already-expired token (e.g. the stored session emitted via
  // `initialSession` after the app was killed for hours) — doing so poisons
  // realtime until the next refresh. When the loaded session is stale, leave
  // realtime on the anon key and trigger an immediate refresh.
  final client = Supabase.instance.client;

  void applySession(Session? session) {
    if (session == null || _isSessionExpired(session)) {
      client.realtime.setAuth(AppConstants.supabaseAnonKey);
      return;
    }
    client.realtime.setAuth(session.accessToken);
  }

  applySession(client.auth.currentSession);
  if (client.auth.currentSession != null &&
      _isSessionExpired(client.auth.currentSession!)) {
    // Don't await — refresh fires `tokenRefreshed` which we handle below.
    client.auth.refreshSession().catchError((_) => AuthResponse());
  }

  client.auth.onAuthStateChange.listen((data) {
    switch (data.event) {
      case AuthChangeEvent.signedIn:
      case AuthChangeEvent.tokenRefreshed:
      case AuthChangeEvent.initialSession:
      case AuthChangeEvent.userUpdated:
        applySession(data.session);
      case AuthChangeEvent.signedOut:
        client.realtime.setAuth(AppConstants.supabaseAnonKey);
      default:
        break;
    }
  });

  runApp(const ProviderScope(child: TrustfoneApp()));
}

bool _isSessionExpired(Session session) {
  final exp = session.expiresAt;
  if (exp == null) return false;
  // 60s of slack so we don't push tokens that are about to die mid-flight.
  final expiry = DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true);
  return expiry.isBefore(DateTime.now().toUtc().add(const Duration(seconds: 60)));
}
