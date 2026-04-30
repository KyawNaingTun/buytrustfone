import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/device_card.dart';
import '../../../devices/domain/models/device_model.dart';
import '../../domain/models/device_filter_model.dart';
import '../../domain/providers/search_provider.dart';
import '../widgets/filter_panel.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialBrandId});

  final String? initialBrandId;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _queryController = TextEditingController();
  final _scrollController = ScrollController();
  final _results = <DeviceModel>[];

  late DeviceFilterModel _filter;
  bool _loading = false;
  bool _hasMore = true;
  bool _hasSearched = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _filter = DeviceFilterModel(brandId: widget.initialBrandId);
    _scrollController.addListener(_onScroll);
    _queryController.addListener(_onQueryChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _runSearch());
  }

  @override
  void dispose() {
    _queryController.removeListener(_onQueryChanged);
    _queryController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    setState(() {});
  }

  Future<void> _clearQuery() async {
    if (_queryController.text.isEmpty) return;
    _queryController.clear();
    await _runSearch();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  Future<void> _runSearch() async {
    setState(() {
      _filter = DeviceFilterModel(query: _queryController.text.trim().isEmpty ? null : _queryController.text.trim(), brandId: _filter.brandId, categoryId: _filter.categoryId, conditionId: _filter.conditionId, status: _filter.status, minPrice: _filter.minPrice, maxPrice: _filter.maxPrice, ram: _filter.ram, storage: _filter.storage, processor: _filter.processor, sortBy: _filter.sortBy, page: 1, limit: _filter.limit);
      _results.clear();
      _hasMore = true;
      _error = null;
      _hasSearched = true;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    final repo = ref.read(searchRepositoryProvider);
    final result = await repo.search(_filter);
    if (!mounted) return;
    result.fold(
      (failure) => setState(() {
        _error = failure.message;
        _loading = false;
      }),
      (page) {
        setState(() {
          _results.addAll(page.items);
          _loading = false;
          _hasMore = page.hasMore && page.items.isNotEmpty;
          _filter = _filter.copyWith(page: _filter.page + 1);
        });
      },
    );
  }

  Future<void> _openFilters() async {
    final updated = await showFilterPanel(context, _filter);
    if (updated == null) return;
    setState(() {
      _filter = updated;
    });
    await _runSearch();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filterCount = _filter.activeFilterCount;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _queryController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _runSearch(),
                      decoration: InputDecoration(
                        hintText: l10n.searchHint,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _queryController.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close),
                                tooltip: l10n.searchClear,
                                onPressed: _clearQuery,
                              ),
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton.filledTonal(icon: const Icon(Icons.tune), tooltip: l10n.searchFilters, onPressed: _openFilters),
                      if (filterCount > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, shape: BoxShape.circle),
                            constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                            child: Text(
                              '$filterCount',
                              style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 10, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (filterCount > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(l10n.searchActiveFilters(filterCount), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.outline)),
                ),
              ),
            const SizedBox(height: 4),
            Expanded(child: _buildResults(l10n)),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(AppLocalizations l10n) {
    if (!_hasSearched && _results.isEmpty) {
      return _CenterInfo(icon: Icons.search, message: l10n.searchPrompt);
    }
    if (_results.isEmpty && _loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_results.isEmpty && _error != null) {
      return _CenterInfo(icon: Icons.error_outline, message: _error.toString(), actionLabel: l10n.retry, onAction: _runSearch);
    }
    if (_results.isEmpty) {
      return _CenterInfo(icon: Icons.inbox_outlined, message: l10n.searchEmpty);
    }
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          sliver: SliverMasonryGrid.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childCount: _results.length,
            itemBuilder: (context, index) {
              final device = _results[index];
              return DeviceCard(device: device, onTap: () => context.push('/devices/${device.id}'));
            },
          ),
        ),
        if (_hasMore)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}

class _CenterInfo extends StatelessWidget {
  const _CenterInfo({required this.icon, required this.message, this.actionLabel, this.onAction});

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[const SizedBox(height: 16), FilledButton(onPressed: onAction, child: Text(actionLabel!))],
          ],
        ),
      ),
    );
  }
}
