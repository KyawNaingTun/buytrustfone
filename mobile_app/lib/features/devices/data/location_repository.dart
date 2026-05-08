import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/supabase_constants.dart';
import '../../../core/errors/failure.dart';
import '../../../shared/providers/supabase_provider.dart';
import '../domain/models/location_models.dart';

class LocationRepository {
  LocationRepository(this._client);

  final SupabaseClient _client;

  /// Enabled countries only — RLS gates this server-side too, so the filter
  /// here is purely advisory and lets us order before the network round-trip.
  Future<Either<Failure, List<CountryModel>>> getEnabledCountries() async {
    try {
      final rows = await _client
          .from(SupabaseTables.countries)
          .select('id, name, iso2, emoji, native_name')
          .eq('is_enabled', true)
          .order('name', ascending: true);
      return Right(rows.map((r) => CountryModel.fromRow(r)).toList());
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<StateModel>>> getStatesForCountry(
    int countryId,
  ) async {
    try {
      final rows = await _client
          .from(SupabaseTables.states)
          .select('id, country_id, name, name_my')
          .eq('country_id', countryId)
          .order('name', ascending: true);
      return Right(rows.map((r) => StateModel.fromRow(r)).toList());
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<CityModel>>> getCitiesForState(
    int stateId,
  ) async {
    try {
      final rows = await _client
          .from(SupabaseTables.cities)
          .select('id, state_id, name, name_my')
          .eq('state_id', stateId)
          .order('name', ascending: true);
      return Right(rows.map((r) => CityModel.fromRow(r)).toList());
    } on PostgrestException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  return LocationRepository(ref.watch(supabaseClientProvider));
});

/// Cached list of enabled countries. The set rarely changes (admin toggles)
/// so a `FutureProvider` without auto-disposal is fine.
final enabledCountriesProvider =
    FutureProvider<List<CountryModel>>((ref) async {
  final result =
      await ref.watch(locationRepositoryProvider).getEnabledCountries();
  return result.fold((_) => const <CountryModel>[], (rows) => rows);
});

/// States for a given country. Family-cached so switching back to the same
/// country in the picker is instant.
final statesForCountryProvider =
    FutureProvider.family<List<StateModel>, int>((ref, countryId) async {
  final result = await ref
      .watch(locationRepositoryProvider)
      .getStatesForCountry(countryId);
  return result.fold((_) => const <StateModel>[], (rows) => rows);
});

final citiesForStateProvider =
    FutureProvider.family<List<CityModel>, int>((ref, stateId) async {
  final result =
      await ref.watch(locationRepositoryProvider).getCitiesForState(stateId);
  return result.fold((_) => const <CityModel>[], (rows) => rows);
});
