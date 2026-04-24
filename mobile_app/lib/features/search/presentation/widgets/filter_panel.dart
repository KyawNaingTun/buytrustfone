import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../devices/domain/models/device_model.dart';
import '../../../devices/domain/providers/device_provider.dart';
import '../../domain/models/device_filter_model.dart';

Future<DeviceFilterModel?> showFilterPanel(
  BuildContext context,
  DeviceFilterModel current,
) {
  return showModalBottomSheet<DeviceFilterModel>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => FilterPanel(initial: current),
  );
}

class FilterPanel extends ConsumerStatefulWidget {
  const FilterPanel({super.key, required this.initial});

  final DeviceFilterModel initial;

  @override
  ConsumerState<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends ConsumerState<FilterPanel> {
  late final TextEditingController _minPriceController;
  late final TextEditingController _maxPriceController;
  late final TextEditingController _ramController;
  late final TextEditingController _storageController;
  late final TextEditingController _processorController;

  String? _brandId;
  String? _categoryId;
  String? _conditionId;
  SortBy _sortBy = SortBy.newest;
  String? _priceError;

  @override
  void initState() {
    super.initState();
    final f = widget.initial;
    _brandId = f.brandId;
    _categoryId = f.categoryId;
    _conditionId = f.conditionId;
    _sortBy = f.sortBy;
    _minPriceController =
        TextEditingController(text: f.minPrice?.toString() ?? '');
    _maxPriceController =
        TextEditingController(text: f.maxPrice?.toString() ?? '');
    _ramController = TextEditingController(text: f.ram ?? '');
    _storageController = TextEditingController(text: f.storage ?? '');
    _processorController = TextEditingController(text: f.processor ?? '');
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _ramController.dispose();
    _storageController.dispose();
    _processorController.dispose();
    super.dispose();
  }

  void _clear() {
    setState(() {
      _brandId = null;
      _categoryId = null;
      _conditionId = null;
      _sortBy = SortBy.newest;
      _minPriceController.clear();
      _maxPriceController.clear();
      _ramController.clear();
      _storageController.clear();
      _processorController.clear();
      _priceError = null;
    });
  }

  void _apply() {
    final min = double.tryParse(_minPriceController.text.trim());
    final max = double.tryParse(_maxPriceController.text.trim());
    if (min != null && max != null && min > max) {
      setState(() {
        _priceError = AppLocalizations.of(context).searchFilterPriceInvalid;
      });
      return;
    }
    final applied = DeviceFilterModel(
      query: widget.initial.query,
      brandId: _brandId,
      categoryId: _categoryId,
      conditionId: _conditionId,
      minPrice: min,
      maxPrice: max,
      ram: _ramController.text.trim().isEmpty
          ? null
          : _ramController.text.trim(),
      storage: _storageController.text.trim().isEmpty
          ? null
          : _storageController.text.trim(),
      processor: _processorController.text.trim().isEmpty
          ? null
          : _processorController.text.trim(),
      sortBy: _sortBy,
      pageSize: widget.initial.pageSize,
    );
    Navigator.of(context).pop(applied);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brandsAsync = ref.watch(brandsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final conditionsAsync = ref.watch(conditionsProvider);
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.searchFilters,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _AsyncDropdown<BrandModel>(
              label: l10n.createFieldBrand,
              async: brandsAsync,
              value: _brandId,
              itemLabel: (b) => b.name,
              itemValue: (b) => b.id,
              onChanged: (v) => setState(() => _brandId = v),
            ),
            const SizedBox(height: 12),
            _AsyncDropdown<CategoryModel>(
              label: l10n.createFieldCategory,
              async: categoriesAsync,
              value: _categoryId,
              itemLabel: (c) => c.name,
              itemValue: (c) => c.id,
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            const SizedBox(height: 12),
            _AsyncDropdown<ConditionModel>(
              label: l10n.createFieldCondition,
              async: conditionsAsync,
              value: _conditionId,
              itemLabel: (c) => c.name,
              itemValue: (c) => c.id,
              onChanged: (v) => setState(() => _conditionId = v),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minPriceController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: l10n.searchFilterMinPrice,
                      prefixText: '\$ ',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _maxPriceController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: l10n.searchFilterMaxPrice,
                      prefixText: '\$ ',
                    ),
                  ),
                ),
              ],
            ),
            if (_priceError != null) ...[
              const SizedBox(height: 6),
              Text(
                _priceError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _ramController,
              decoration: InputDecoration(
                labelText: l10n.specRam,
                hintText: l10n.specRamHint,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _storageController,
              decoration: InputDecoration(
                labelText: l10n.specStorage,
                hintText: l10n.specStorageHint,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _processorController,
              decoration: InputDecoration(
                labelText: l10n.specProcessor,
                hintText: l10n.specProcessorHint,
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.searchSortLabel,
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _sortChip(SortBy.newest, l10n.searchSortNewest),
                _sortChip(SortBy.priceAsc, l10n.searchSortPriceAsc),
                _sortChip(SortBy.priceDesc, l10n.searchSortPriceDesc),
                _sortChip(SortBy.relevance, l10n.searchSortRelevance),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _clear,
                    child: Text(l10n.searchClear),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _apply,
                    child: Text(l10n.searchApply),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sortChip(SortBy value, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _sortBy == value,
      onSelected: (_) => setState(() => _sortBy = value),
    );
  }
}

class _AsyncDropdown<T> extends StatelessWidget {
  const _AsyncDropdown({
    required this.label,
    required this.async,
    required this.value,
    required this.itemLabel,
    required this.itemValue,
    required this.onChanged,
  });

  final String label;
  final AsyncValue<List<T>> async;
  final String? value;
  final String Function(T) itemLabel;
  final String Function(T) itemValue;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return async.when(
      loading: () => InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (err, _) => InputDecorator(
        decoration: InputDecoration(labelText: label, errorText: '$err'),
        child: const SizedBox.shrink(),
      ),
      data: (items) => DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        items: [
          const DropdownMenuItem<String>(value: null, child: Text('—')),
          ...items.map(
            (item) => DropdownMenuItem(
              value: itemValue(item),
              child: Text(itemLabel(item)),
            ),
          ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
