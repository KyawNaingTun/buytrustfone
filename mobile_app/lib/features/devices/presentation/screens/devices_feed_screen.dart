import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/locale/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/brand_chips_row.dart';
import '../../../../shared/widgets/device_card.dart';
import '../../../../shared/widgets/featured_devices_row.dart';
import '../../../../shared/widgets/language_switcher.dart';
import '../../../auth/domain/providers/auth_provider.dart';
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

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Trustfone"),
        actions: [
          IconButton(icon: const Icon(Icons.storefront_outlined), tooltip: l10n.feedMyListingsTooltip, onPressed: user == null ? null : () => context.push('/my-devices')),
          const LanguageSwitcher(),
        ],
      ),
      body: _buildBody(l10n),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => context.push('/devices/create'), icon: const Icon(Icons.add), label: Text(l10n.feedSell)),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_devices.isEmpty && _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_devices.isEmpty && _error != null) {
      return _ErrorView(error: _error.toString(), onRetry: _loadFirstPage);
    }

    final headerCount = 2; // BrandChipsRow, FeaturedDevicesRow
    final emptyState = _devices.isEmpty;
    final itemCount = headerCount + (emptyState ? 1 : _devices.length + (_hasMore ? 1 : 0));

    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      child: ListView.builder(
        controller: _scrollController,
        itemCount: itemCount,
        itemBuilder: (context, index) {
          if (index == 0) {
            return BrandChipsRow(height: 120, onBrandTap: (brand) => context.push('/browse?brand_id=${brand.id}'));
          }

          if (index == 1) {
            return FeaturedDevicesRow(onTapDevice: (device) => context.push('/devices/${device.id}'));
          }
          if (emptyState) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.smartphone, size: 64),
                  const SizedBox(height: 12),
                  Text(l10n.feedEmpty),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _loadFirstPage, child: Text(l10n.refresh)),
                ],
              ),
            );
          }
          final dataIndex = index - headerCount;
          if (dataIndex >= _devices.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
        },
      ),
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
