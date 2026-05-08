import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/locale/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/location_repository.dart';
import '../../domain/models/location_models.dart';

/// Cascading Country → State → City picker. When exactly one country is
/// enabled (e.g. Myanmar at launch) the country dropdown is hidden and
/// auto-selected, so sellers only ever see two pickers. Used by both the
/// create and edit device screens.
class LocationPickers extends ConsumerWidget {
  const LocationPickers({
    super.key,
    required this.countryId,
    required this.stateId,
    required this.cityId,
    required this.onChanged,
  });

  final int? countryId;
  final int? stateId;
  final int? cityId;

  /// Fired with the full (country, state, city) tuple — `null` for any leg
  /// the user hasn't picked yet.
  final void Function(int? country, int? state, int? city) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = ref.watch(langProvider);
    final countriesAsync = ref.watch(enabledCountriesProvider);

    // Auto-select the only enabled country once it loads, so sellers don't
    // see a redundant 1-option dropdown.
    ref.listen<AsyncValue<List<CountryModel>>>(enabledCountriesProvider,
        (previous, next) {
      next.whenData((countries) {
        if (countries.length == 1 && countryId == null) {
          onChanged(countries.first.id, null, null);
        }
      });
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        countriesAsync.when(
          loading: () => InputDecorator(
            decoration: InputDecoration(labelText: l10n.createFieldCountry),
            child: const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          error: (err, _) => InputDecorator(
            decoration: InputDecoration(
              labelText: l10n.createFieldCountry,
              errorText: '$err',
            ),
            child: const SizedBox.shrink(),
          ),
          data: (countries) {
            if (countries.length <= 1) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DropdownButtonFormField<int>(
                initialValue: countryId,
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
                onChanged: (v) => onChanged(v, null, null),
              ),
            );
          },
        ),
        if (countryId != null) ...[
          Consumer(
            builder: (context, ref, _) {
              final statesAsync =
                  ref.watch(statesForCountryProvider(countryId!));
              return statesAsync.when(
                loading: () => InputDecorator(
                  decoration:
                      InputDecoration(labelText: l10n.createFieldState),
                  child: const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                error: (err, _) => InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.createFieldState,
                    errorText: '$err',
                  ),
                  child: const SizedBox.shrink(),
                ),
                data: (states) => DropdownButtonFormField<int>(
                  initialValue: states.any((s) => s.id == stateId)
                      ? stateId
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
                  onChanged: (v) => onChanged(countryId, v, null),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
        if (stateId != null)
          Consumer(
            builder: (context, ref, _) {
              final citiesAsync = ref.watch(citiesForStateProvider(stateId!));
              return citiesAsync.when(
                loading: () => InputDecorator(
                  decoration:
                      InputDecoration(labelText: l10n.createFieldCity),
                  child: const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                error: (err, _) => InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.createFieldCity,
                    errorText: '$err',
                  ),
                  child: const SizedBox.shrink(),
                ),
                data: (cities) => DropdownButtonFormField<int>(
                  initialValue: cities.any((c) => c.id == cityId)
                      ? cityId
                      : null,
                  decoration: InputDecoration(labelText: l10n.createFieldCity),
                  items: cities
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.displayName(lang)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => onChanged(countryId, stateId, v),
                ),
              );
            },
          ),
      ],
    );
  }
}
