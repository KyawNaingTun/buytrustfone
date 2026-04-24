import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/brand_chips_row.dart';
import '../../../../shared/widgets/device_card.dart';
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
    final result = await repo.getActiveDevices(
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
        title: Text(l10n.feedTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.storefront_outlined),
            tooltip: l10n.feedMyListingsTooltip,
            onPressed: user == null ? null : () => context.push('/my-devices'),
          ),
          const LanguageSwitcher(),
        ],
      ),
      body: Column(
        children: [
          BrandChipsRow(
            onBrandTap: (brand) =>
                context.push('/browse?brand_id=${brand.id}'),
          ),
          Expanded(child: _buildBody(l10n)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/devices/create'),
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
      return _ErrorView(
        error: _error.toString(),
        onRetry: _loadFirstPage,
      );
    }
    if (_devices.isEmpty) {
      return Center(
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
      );
    }
    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      child: ListView.builder(
        controller: _scrollController,
        itemCount: _devices.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _devices.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final device = _devices[index];
          return DeviceCard(
            device: device,
            onTap: () => context.push('/devices/${device.id}'),
          );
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
