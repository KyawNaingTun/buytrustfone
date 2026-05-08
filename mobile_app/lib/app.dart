import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/locale/locale_provider.dart';
import 'core/theme/app_text_styles.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'features/auth/domain/providers/auth_provider.dart';
import 'features/auth/presentation/screens/forgot_password_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/chat/domain/providers/chat_sound_provider.dart';
import 'features/chat/presentation/screens/chat_screen.dart';
import 'features/chat/presentation/screens/conversations_list_screen.dart';
import 'features/compare/presentation/screens/compare_screen.dart';
import 'features/credits/presentation/screens/buy_credits_screen.dart';
import 'features/credits/presentation/screens/referral_screen.dart';
import 'features/credits/presentation/screens/topup_request_screen.dart';
import 'features/credits/presentation/screens/wallet_screen.dart';
import 'features/devices/presentation/screens/collection_detail_screen.dart';
import 'features/devices/presentation/screens/create_device_screen.dart';
import 'features/devices/presentation/screens/device_detail_screen.dart';
import 'features/devices/presentation/screens/devices_feed_screen.dart';
import 'features/devices/presentation/screens/edit_device_screen.dart';
import 'features/devices/presentation/screens/my_devices_screen.dart';
import 'features/notifications/domain/providers/push_notification_provider.dart';
import 'features/notifications/presentation/screens/notifications_screen.dart';
import 'features/notifications/presentation/widgets/push_notification_banner.dart';
import 'features/onboarding/domain/welcome_seen_provider.dart';
import 'features/onboarding/presentation/screens/welcome_screen.dart';
import 'features/profile/presentation/screens/edit_profile_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
import 'features/profile/presentation/screens/seller_profile_screen.dart';
import 'features/ratings/presentation/screens/post_trade_rating_screen.dart';
import 'features/saved/presentation/screens/saved_screen.dart';
import 'features/search/presentation/screens/search_screen.dart';
import 'l10n/generated/app_localizations.dart';
import 'shared/providers/supabase_provider.dart';
import 'shared/widgets/home_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final client = ref.watch(supabaseClientProvider);
  // Rebuild the router whenever auth state or welcome flag changes so redirect re-evaluates.
  ref.watch(authStateProvider);
  ref.watch(welcomeSeenProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    redirect: (context, state) {
      final isLoggedIn = client.auth.currentSession != null;
      final welcomeSeen = ref.read(welcomeSeenProvider);
      final path = state.matchedLocation;
      final isAuthRoute = path.startsWith('/auth');
      final isWelcomeRoute = path == '/welcome';

      // Show welcome on first launch and after logout, until the user picks
      // an option (sign in / register / continue as guest).
      if (!isLoggedIn && !welcomeSeen && !isWelcomeRoute && !isAuthRoute) {
        return '/welcome';
      }
      if (welcomeSeen && isWelcomeRoute) return '/home';
      if (isLoggedIn && (isAuthRoute || isWelcomeRoute)) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: '/auth/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/auth/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(path: '/auth/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/home', builder: (context, state) => const DevicesFeedScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/browse',
                builder: (context, state) => SearchScreen(key: ValueKey(state.uri.queryParameters['brand_id'] ?? 'all'), initialBrandId: state.uri.queryParameters['brand_id']),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/messages', builder: (context, state) => const ConversationsListScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/saved', builder: (context, state) => const SavedScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen())],
          ),
        ],
      ),
      GoRoute(path: '/profile/edit', parentNavigatorKey: _rootNavigatorKey, builder: (context, state) => const EditProfileScreen()),
      GoRoute(path: '/profile/referrals', parentNavigatorKey: _rootNavigatorKey, builder: (context, state) => const ReferralScreen()),
      GoRoute(
        path: '/sellers/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => SellerProfileScreen(sellerId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/devices/create', parentNavigatorKey: _rootNavigatorKey, builder: (context, state) => const CreateDeviceScreen()),
      GoRoute(
        path: '/devices/:id/edit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => EditDeviceScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/devices/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => DeviceDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(path: '/devices', redirect: (context, state) => '/home'),
      GoRoute(
        path: '/collections/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            CollectionDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(path: '/my-devices', parentNavigatorKey: _rootNavigatorKey, builder: (context, state) => const MyDevicesScreen()),
      GoRoute(
        path: '/chat/:conversationId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => ChatScreen(conversationId: state.pathParameters['conversationId']!),
      ),
      GoRoute(path: '/safe-trading', parentNavigatorKey: _rootNavigatorKey, builder: (context, state) => const _Placeholder('Safe Trading')),
      GoRoute(path: '/safe-trading/:id', parentNavigatorKey: _rootNavigatorKey, builder: (context, state) => _Placeholder('Safe Trading ${state.pathParameters['id']}')),
      GoRoute(
        path: '/ratings/create/:rateeId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => PostTradeRatingScreen(rateeId: state.pathParameters['rateeId']!, deviceId: state.uri.queryParameters['device_id'], safeTradingId: state.uri.queryParameters['safe_trading_id']),
      ),
      GoRoute(path: '/ai-agent', parentNavigatorKey: _rootNavigatorKey, builder: (context, state) => const _Placeholder('AI Agent')),
      GoRoute(path: '/notifications', parentNavigatorKey: _rootNavigatorKey, builder: (context, state) => const NotificationsScreen()),
      GoRoute(path: '/wallet', parentNavigatorKey: _rootNavigatorKey, builder: (context, state) => const WalletScreen()),
      GoRoute(path: '/wallet/buy', parentNavigatorKey: _rootNavigatorKey, builder: (context, state) => const BuyCreditsScreen()),
      GoRoute(
        path: '/wallet/buy/:packageId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            TopupRequestScreen(packageId: state.pathParameters['packageId']!),
      ),
      GoRoute(path: '/compare', parentNavigatorKey: _rootNavigatorKey, builder: (context, state) => const CompareScreen()),
      GoRoute(path: '/search', redirect: (context, state) => '/browse'),
    ],
  );
});

class TrustfoneApp extends ConsumerStatefulWidget {
  const TrustfoneApp({super.key});

  @override
  ConsumerState<TrustfoneApp> createState() => _TrustfoneAppState();
}

class _TrustfoneAppState extends ConsumerState<TrustfoneApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authRepositoryProvider).initDeepLinks();
      ref.read(pushNotificationServiceProvider).initialize();
      ref.read(chatInboundSoundListenerProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    // Re-sync the FCM token when auth state changes (e.g. after sign-in).
    ref.listen(authStateProvider, (_, _) {
      ref.read(pushNotificationServiceProvider).initialize();
    });
    const appTheme = AppTheme(AppTextStyles.textTheme);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: appTheme.light(),
      darkTheme: appTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      routerConfig: router,
      builder: (context, child) => PushNotificationBanner(child: child ?? const SizedBox.shrink()),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(label)),
      body: Center(child: Text('$label screen')),
    );
  }
}
