import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/locale/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/brand_chips_row.dart';
import '../../../../shared/widgets/collections_list.dart';
import '../../../../shared/widgets/device_card.dart';
import '../../../../shared/widgets/featured_devices_row.dart';
import '../../../../shared/widgets/language_switcher.dart';
import '../../../../shared/widgets/web_view_sheet.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../../auth/presentation/widgets/auth_prompt_sheet.dart';
import '../../../auth/presentation/widgets/phone_verify_sheet.dart';
import '../../../credits/presentation/widgets/credit_balance_indicator.dart';
import '../../../notifications/domain/providers/notifications_provider.dart';
import '../../domain/models/device_model.dart';
import '../../domain/providers/device_provider.dart';

class DevicesFeedScreen extends ConsumerStatefulWidget {
  const DevicesFeedScreen({super.key});

  @override
  ConsumerState<DevicesFeedScreen> createState() => _DevicesFeedScreenState();
}

class _DevicesFeedScreenState extends ConsumerState<DevicesFeedScreen> {
  static const _pageSize = 20;

  final _scrollController = ScrollController();
  final _devices = <DeviceModel>[];
  int _page = 0;
  bool _loading = false;
  bool _hasMore = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadFirstPage());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadFirstPage() async {
    setState(() {
      _devices.clear();
      _page = 0;
      _hasMore = true;
      _error = null;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    final repo = ref.read(deviceRepositoryProvider);
    final lang = ref.read(langProvider);
    final result = await repo.getActiveDevices(
      lang: lang,
      page: _page,
      pageSize: _pageSize,
    );
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _error = AppException(failure.message);
        _loading = false;
      }),
      (list) => setState(() {
        _devices.addAll(list);
        _page += 1;
        _hasMore = list.length == _pageSize;
        _loading = false;
      }),
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  Future<void> _openMyListings() async {
    final l10n = AppLocalizations.of(context);
    final signedIn = await ensureSignedIn(
      context,
      reason: l10n.authPromptToMyListings,
    );
    if (!signedIn || !mounted) return;
    context.push('/my-devices');
  }

  Future<void> _openSell() async {
    final l10n = AppLocalizations.of(context);
    final signedIn = await ensureSignedIn(
      context,
      reason: l10n.authPromptToSell,
    );
    if (!signedIn || !mounted) return;
    final verified = await ensurePhoneVerified(
      context,
      reason: l10n.phoneVerifyReasonSell,
    );
    if (!verified || !mounted) return;
    context.push('/devices/create');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final user = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text("Trustfone"),
        actions: [
          if (user != null) const CreditBalanceIndicator(),
          if (user != null) const _NotificationsBellAction(),
          IconButton(
            icon: const Icon(Icons.storefront_outlined),
            tooltip: l10n.feedMyListingsTooltip,
            onPressed: _openMyListings,
          ),
          const LanguageSwitcher(),
        ],
      ),
      body: _buildBody(l10n),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openSell,
        icon: const Icon(Icons.add),
        label: Text(l10n.feedSell),
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_devices.isEmpty && _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_devices.isEmpty && _error != null) {
      return _ErrorView(error: _error.toString(), onRetry: _loadFirstPage);
    }

    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverToBoxAdapter(
            child: BrandChipsRow(
              height: 120,
              onBrandTap: (brand) =>
                  context.push('/browse?brand_id=${brand.id}'),
            ),
          ),
          SliverToBoxAdapter(
            child: _SafeTradingBanner(
              onTap: () => showWebViewSheet(
                context,
                url: AppConstants.safeTradingLearnMoreUrl,
                title: l10n.chatSafeTradingLearnMoreTitle,
              ),
            ),
          ),
          if (ref.watch(currentUserProvider) == null)
            SliverToBoxAdapter(
              child: _SignInBanner(
                onTap: () => showAuthPromptSheet(
                  context,
                  reason: l10n.feedSignInBannerSubtitle,
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: CollectionsList(
              onTapDevice: (device) => context.push('/devices/${device.id}'),
            ),
          ),
          if (_devices.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 48,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.smartphone, size: 64),
                    const SizedBox(height: 12),
                    Text(l10n.feedEmpty),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _loadFirstPage,
                      child: Text(l10n.refresh),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            if (_hasMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SignInBanner extends StatelessWidget {
  const _SignInBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final accent = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Material(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: accent.withValues(alpha: 0.15),
                  child: Icon(Icons.lock_outline, color: accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.feedSignInBannerTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.feedSignInBannerSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SafeTradingBanner extends StatelessWidget {
  const _SafeTradingBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primary,
                Color.lerp(
                      theme.colorScheme.primary,
                      Colors.black,
                      0.25,
                    ) ??
                    theme.colorScheme.primary,
              ],
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white.withValues(alpha: 0.18),
                    child: const Icon(
                      Icons.verified_user_outlined,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.feedSafeTradingBannerTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.feedSafeTradingBannerSubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            height: 1.3,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.feedSafeTradingBannerCta,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward,
                              size: 16,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationsBellAction extends ConsumerWidget {
  const _NotificationsBellAction();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadNotificationCountProvider).value ?? 0;
    return IconButton(
      tooltip: 'Notifications',
      onPressed: () => context.push('/notifications'),
      icon: unread > 0
          ? Badge(
              label: Text(unread > 99 ? '99+' : '$unread'),
              child: const Icon(Icons.notifications_outlined),
            )
          : const Icon(Icons.notifications_outlined),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(error, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      ),
    );
  }
}
