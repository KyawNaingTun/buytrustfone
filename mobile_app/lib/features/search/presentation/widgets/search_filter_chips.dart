import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/locale/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../devices/data/location_repository.dart';
import '../../../devices/domain/models/device_model.dart';
import '../../../devices/domain/models/location_models.dart';
import '../../../devices/domain/providers/device_provider.dart';
import '../../domain/models/device_filter_model.dart';

/// Result wrapper for picker sheets so we can distinguish "user cancelled"
/// (null) from "user picked / cleared a value" (instance whose [value] may
/// itself be null).
class _Picked<T> {
  const _Picked(this.value);
  final T? value;
}

/// Horizontally scrolling row of filter chips that sits under the search bar.
/// Tapping a chip opens a small picker; the active chip exposes a clear (×).
class SearchFilterChips extends ConsumerWidget {
  const SearchFilterChips({
    super.key,
    required this.filter,
    required this.onChanged,
  });

  final DeviceFilterModel filter;
  final ValueChanged<DeviceFilterModel> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final brandsAsync = ref.watch(brandsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final conditionsAsync = ref.watch(conditionsProvider);

    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _FilterChip(
            label: l10n.createFieldBrand,
            value: _labelFor(
              brandsAsync,
              filter.brandId,
              (b) => b.id,
              (b) => b.name,
            ),
            onTap: () async {
              final picked = await _pickFromAsync<BrandModel>(
                context: context,
                title: l10n.createFieldBrand,
                async: brandsAsync,
                current: filter.brandId,
                idOf: (b) => b.id,
                labelOf: (b) => b.name,
              );
              if (picked == null) return;
              onChanged(filter.copyWith(brandId: picked.value));
            },
            onClear: filter.brandId == null
                ? null
                : () => onChanged(filter.copyWith(brandId: null)),
          ),
          _FilterChip(
            label: l10n.createFieldCategory,
            value: _labelFor(
              categoriesAsync,
              filter.categoryId,
              (c) => c.id,
              (c) => c.name,
            ),
            onTap: () async {
              final picked = await _pickFromAsync<CategoryModel>(
                context: context,
                title: l10n.createFieldCategory,
                async: categoriesAsync,
                current: filter.categoryId,
                idOf: (c) => c.id,
                labelOf: (c) => c.name,
              );
              if (picked == null) return;
              onChanged(filter.copyWith(categoryId: picked.value));
            },
            onClear: filter.categoryId == null
                ? null
                : () => onChanged(filter.copyWith(categoryId: null)),
          ),
          _FilterChip(
            label: l10n.createFieldCondition,
            value: _labelFor(
              conditionsAsync,
              filter.conditionId,
              (c) => c.id,
              (c) => c.name,
            ),
            onTap: () async {
              final picked = await _pickFromAsync<ConditionModel>(
                context: context,
                title: l10n.createFieldCondition,
                async: conditionsAsync,
                current: filter.conditionId,
                idOf: (c) => c.id,
                labelOf: (c) => c.name,
              );
              if (picked == null) return;
              onChanged(filter.copyWith(conditionId: picked.value));
            },
            onClear: filter.conditionId == null
                ? null
                : () => onChanged(filter.copyWith(conditionId: null)),
          ),
          _FilterChip(
            label: l10n.searchFilterLocation,
            value: _locationLabel(ref, filter),
            onTap: () async {
              final picked = await _pickLocation(
                context: context,
                ref: ref,
                current: (
                  countryId: filter.countryId,
                  stateId: filter.stateId,
                  cityId: filter.cityId,
                ),
              );
              if (picked == null) return;
              onChanged(filter.copyWith(
                countryId: picked.countryId,
                stateId: picked.stateId,
                cityId: picked.cityId,
              ));
            },
            onClear: (filter.countryId == null &&
                    filter.stateId == null &&
                    filter.cityId == null)
                ? null
                : () => onChanged(filter.copyWith(
                      countryId: null,
                      stateId: null,
                      cityId: null,
                    )),
          ),
          _FilterChip(
            label: l10n.searchFilterPrice,
            value: _priceLabel(filter.minPrice, filter.maxPrice),
            onTap: () async {
              final picked = await _pickPriceRange(
                context,
                filter.minPrice,
                filter.maxPrice,
              );
              if (picked == null) return;
              onChanged(
                filter.copyWith(minPrice: picked.min, maxPrice: picked.max),
              );
            },
            onClear: (filter.minPrice == null && filter.maxPrice == null)
                ? null
                : () => onChanged(
                    filter.copyWith(minPrice: null, maxPrice: null),
                  ),
          ),
          _FilterChip(
            label: l10n.specRam,
            value: filter.ram,
            onTap: () async {
              final picked = await _pickSpec(
                context,
                title: l10n.specRam,
                hint: l10n.specRamHint,
                current: filter.ram,
              );
              if (picked == null) return;
              onChanged(filter.copyWith(ram: picked.value));
            },
            onClear: (filter.ram == null || filter.ram!.isEmpty)
                ? null
                : () => onChanged(filter.copyWith(ram: null)),
          ),
          _FilterChip(
            label: l10n.specStorage,
            value: filter.storage,
            onTap: () async {
              final picked = await _pickSpec(
                context,
                title: l10n.specStorage,
                hint: l10n.specStorageHint,
                current: filter.storage,
              );
              if (picked == null) return;
              onChanged(filter.copyWith(storage: picked.value));
            },
            onClear: (filter.storage == null || filter.storage!.isEmpty)
                ? null
                : () => onChanged(filter.copyWith(storage: null)),
          ),
          _FilterChip(
            label: l10n.specProcessor,
            value: filter.processor,
            onTap: () async {
              final picked = await _pickSpec(
                context,
                title: l10n.specProcessor,
                hint: l10n.specProcessorHint,
                current: filter.processor,
              );
              if (picked == null) return;
              onChanged(filter.copyWith(processor: picked.value));
            },
            onClear: (filter.processor == null || filter.processor!.isEmpty)
                ? null
                : () => onChanged(filter.copyWith(processor: null)),
          ),
        ],
      ),
    );
  }

  String? _labelFor<T>(
    AsyncValue<List<T>> async,
    String? selectedId,
    String Function(T) idOf,
    String Function(T) labelOf,
  ) {
    if (selectedId == null) return null;
    final list = async.asData?.value;
    if (list == null) return null;
    for (final item in list) {
      if (idOf(item) == selectedId) return labelOf(item);
    }
    return null;
  }

  String? _priceLabel(double? min, double? max) {
    String fmt(double v) => v % 1 == 0 ? v.toInt().toString() : v.toString();
    if (min != null && max != null) return '${fmt(min)} – ${fmt(max)}';
    if (min != null) return '≥ ${fmt(min)}';
    if (max != null) return '≤ ${fmt(max)}';
    return null;
  }

  /// Best-effort summary of the picked location. Falls back to just the IDs
  /// when the lookup providers haven't loaded the matching name yet (the
  /// label re-renders automatically once they do).
  String? _locationLabel(WidgetRef ref, DeviceFilterModel f) {
    if (f.cityId == null && f.stateId == null && f.countryId == null) {
      return null;
    }
    final lang = ref.watch(langProvider);
    if (f.cityId != null && f.stateId != null) {
      final cities = ref.watch(citiesForStateProvider(f.stateId!)).asData?.value;
      final city = cities?.where((c) => c.id == f.cityId!).cast<CityModel?>()
          .firstWhere((c) => true, orElse: () => null);
      if (city != null) return city.displayName(lang);
    }
    if (f.stateId != null && f.countryId != null) {
      final states =
          ref.watch(statesForCountryProvider(f.countryId!)).asData?.value;
      final state = states?.where((s) => s.id == f.stateId!).cast<StateModel?>()
          .firstWhere((s) => true, orElse: () => null);
      if (state != null) return state.displayName(lang);
    }
    if (f.countryId != null) {
      final countries = ref.watch(enabledCountriesProvider).asData?.value;
      final c = countries?.where((c) => c.id == f.countryId!).cast<CountryModel?>()
          .firstWhere((c) => true, orElse: () => null);
      if (c != null) return c.name;
    }
    return null;
  }
}

typedef _LocationTuple = ({int? countryId, int? stateId, int? cityId});

/// Bottom-sheet cascading picker for the location filter. Different from the
/// create/edit `LocationPickers` because here we don't auto-select the only
/// enabled country (filter semantics: "no choice" must mean "any country"),
/// and the user explicitly Apply/Clear at the end.
Future<_LocationTuple?> _pickLocation({
  required BuildContext context,
  required WidgetRef ref,
  required _LocationTuple current,
}) {
  return showModalBottomSheet<_LocationTuple>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return _LocationFilterSheet(initial: current);
    },
  );
}

class _LocationFilterSheet extends ConsumerStatefulWidget {
  const _LocationFilterSheet({required this.initial});

  final _LocationTuple initial;

  @override
  ConsumerState<_LocationFilterSheet> createState() =>
      _LocationFilterSheetState();
}

class _LocationFilterSheetState extends ConsumerState<_LocationFilterSheet> {
  late int? _countryId = widget.initial.countryId;
  late int? _stateId = widget.initial.stateId;
  late int? _cityId = widget.initial.cityId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = ref.watch(langProvider);
    final countriesAsync = ref.watch(enabledCountriesProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 4,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.searchFilterLocation,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 16),
          countriesAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            error: (err, _) => Text('$err'),
            data: (countries) {
              // Skip the country dropdown entirely when only one country is
              // enabled — pre-select it and move straight to state.
              if (countries.length == 1) {
                _countryId ??= countries.first.id;
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<int>(
                  initialValue: _countryId,
                  decoration:
                      InputDecoration(labelText: l10n.createFieldCountry),
                  items: countries
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.emoji != null
                              ? '${c.emoji} ${c.name}'
                              : c.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() {
                    _countryId = v;
                    _stateId = null;
                    _cityId = null;
                  }),
                ),
              );
            },
          ),
          if (_countryId != null) ...[
            Consumer(
              builder: (context, ref, _) {
                final statesAsync =
                    ref.watch(statesForCountryProvider(_countryId!));
                return statesAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child:
                        Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                  error: (err, _) => Text('$err'),
                  data: (states) => DropdownButtonFormField<int>(
                    initialValue: states.any((s) => s.id == _stateId)
                        ? _stateId
                        : null,
                    decoration:
                        InputDecoration(labelText: l10n.createFieldState),
                    items: states
                        .map(
                          (s) => DropdownMenuItem(
                            value: s.id,
                            child: Text(s.displayName(lang)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() {
                      _stateId = v;
                      _cityId = null;
                    }),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
          if (_stateId != null)
            Consumer(
              builder: (context, ref, _) {
                final citiesAsync =
                    ref.watch(citiesForStateProvider(_stateId!));
                return citiesAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child:
                        Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                  error: (err, _) => Text('$err'),
                  data: (cities) => DropdownButtonFormField<int>(
                    initialValue: cities.any((c) => c.id == _cityId)
                        ? _cityId
                        : null,
                    decoration:
                        InputDecoration(labelText: l10n.createFieldCity),
                    items: cities
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.displayName(lang)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _cityId = v),
                  ),
                );
              },
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop((
                    countryId: null,
                    stateId: null,
                    cityId: null,
                  )),
                  child: Text(l10n.searchClear),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop((
                    countryId: _countryId,
                    stateId: _stateId,
                    cityId: _cityId,
                  )),
                  child: Text(l10n.searchApply),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.value,
    required this.onTap,
    required this.onClear,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  bool get _isActive => value != null && value!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InputChip(
        label: Text(_isActive ? '$label: ${value!}' : label),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        // Use visualDensity for a more compact UI
        visualDensity: const VisualDensity(horizontal: -4, vertical: -1),
        // Custom padding for fine-grained control
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        avatar: _isActive
            ? null
            : Icon(
                Icons.arrow_drop_down,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
        onPressed: onTap,
        onDeleted: onClear,
        selected: _isActive,
        showCheckmark: false,
      ),
    );
  }
}

Future<_Picked<String>?> _pickFromAsync<T>({
  required BuildContext context,
  required String title,
  required AsyncValue<List<T>> async,
  required String? current,
  required String Function(T) idOf,
  required String Function(T) labelOf,
}) async {
  final items = async.asData?.value;
  if (items == null) return null;

  return showModalBottomSheet<_Picked<String>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (current != null)
                    TextButton(
                      onPressed: () =>
                          Navigator.of(ctx).pop(const _Picked<String>(null)),
                      child: Text(AppLocalizations.of(ctx).searchClear),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final item = items[i];
                  final id = idOf(item);
                  final selected = id == current;
                  return ListTile(
                    title: Text(labelOf(item)),
                    trailing: selected
                        ? Icon(
                            Icons.check,
                            color: Theme.of(ctx).colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(ctx).pop(_Picked<String>(id)),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<({double? min, double? max})?> _pickPriceRange(
  BuildContext context,
  double? currentMin,
  double? currentMax,
) {
  final minCtl = TextEditingController(text: currentMin?.toString() ?? '');
  final maxCtl = TextEditingController(text: currentMax?.toString() ?? '');
  String? error;

  return showModalBottomSheet<({double? min, double? max})>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx);
      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 4,
              bottom: 16 + MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.searchFilterPrice,
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: minCtl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.searchFilterMinPrice,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: maxCtl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: l10n.searchFilterMaxPrice,
                        ),
                      ),
                    ),
                  ],
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(ctx).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.of(ctx).pop((min: null, max: null)),
                        child: Text(l10n.searchClear),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          final min = double.tryParse(minCtl.text.trim());
                          final max = double.tryParse(maxCtl.text.trim());
                          if (min != null && max != null && min > max) {
                            setSheetState(
                              () => error = l10n.searchFilterPriceInvalid,
                            );
                            return;
                          }
                          Navigator.of(ctx).pop((min: min, max: max));
                        },
                        child: Text(l10n.searchApply),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

Future<_Picked<String>?> _pickSpec(
  BuildContext context, {
  required String title,
  required String hint,
  required String? current,
}) {
  final controller = TextEditingController(text: current ?? '');
  return showModalBottomSheet<_Picked<String>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx);
      String? trimmedOrNull(String s) {
        final t = s.trim();
        return t.isEmpty ? null : t;
      }

      return Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 4,
          bottom: 16 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(
                ctx,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'\n')),
              ],
              decoration: InputDecoration(hintText: hint),
              onSubmitted: (v) =>
                  Navigator.of(ctx).pop(_Picked<String>(trimmedOrNull(v))),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        Navigator.of(ctx).pop(const _Picked<String>(null)),
                    child: Text(l10n.searchClear),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(
                      ctx,
                    ).pop(_Picked<String>(trimmedOrNull(controller.text))),
                    child: Text(l10n.searchApply),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
