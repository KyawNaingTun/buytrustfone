// Shared geography models for the country / state / city lookup tables.
// All three carry both an English `name` and an optional `nameMy` (Burmese)
// so the picker UI can show either language without an extra fetch.

class CountryModel {
  const CountryModel({
    required this.id,
    required this.name,
    this.iso2,
    this.emoji,
    this.nativeName,
  });

  final int id;
  final String name;
  final String? iso2;
  final String? emoji;
  final String? nativeName;

  /// Use [nativeName] when the user's locale matches the country's language;
  /// for now we just expose both fields and let the screen decide.
  factory CountryModel.fromRow(Map<String, dynamic> row) {
    return CountryModel(
      id: (row['id'] as num).toInt(),
      name: row['name'] as String,
      iso2: row['iso2'] as String?,
      emoji: row['emoji'] as String?,
      nativeName: row['native_name'] as String?,
    );
  }
}

class StateModel {
  const StateModel({
    required this.id,
    required this.countryId,
    required this.name,
    this.nameMy,
  });

  final int id;
  final int countryId;
  final String name;
  final String? nameMy;

  factory StateModel.fromRow(Map<String, dynamic> row) {
    return StateModel(
      id: (row['id'] as num).toInt(),
      countryId: (row['country_id'] as num).toInt(),
      name: row['name'] as String,
      nameMy: row['name_my'] as String?,
    );
  }

  /// Locale-aware name — falls back to English if the Burmese label is empty.
  String displayName(String lang) {
    if (lang == 'my' && (nameMy?.isNotEmpty ?? false)) return nameMy!;
    return name;
  }
}

class CityModel {
  const CityModel({
    required this.id,
    required this.stateId,
    required this.name,
    this.nameMy,
  });

  final int id;
  final int stateId;
  final String name;
  final String? nameMy;

  factory CityModel.fromRow(Map<String, dynamic> row) {
    return CityModel(
      id: (row['id'] as num).toInt(),
      stateId: (row['state_id'] as num).toInt(),
      name: row['name'] as String,
      nameMy: row['name_my'] as String?,
    );
  }

  String displayName(String lang) {
    if (lang == 'my' && (nameMy?.isNotEmpty ?? false)) return nameMy!;
    return name;
  }
}

/// Compact, denormalised location info attached to a device — sourced from
/// the country/state/city joins on the devices select. All three names are
/// pre-resolved so the UI can render "Yangon, Yangon, Myanmar" without
/// firing extra queries.
class DeviceLocation {
  const DeviceLocation({
    required this.countryId,
    required this.stateId,
    required this.cityId,
    required this.countryName,
    required this.stateName,
    required this.cityName,
    this.countryEmoji,
    this.stateNameMy,
    this.cityNameMy,
  });

  final int countryId;
  final int stateId;
  final int cityId;
  final String countryName;
  final String stateName;
  final String cityName;
  final String? countryEmoji;
  final String? stateNameMy;
  final String? cityNameMy;

  String stateLabel(String lang) =>
      lang == 'my' && (stateNameMy?.isNotEmpty ?? false)
          ? stateNameMy!
          : stateName;

  String cityLabel(String lang) =>
      lang == 'my' && (cityNameMy?.isNotEmpty ?? false)
          ? cityNameMy!
          : cityName;

  /// Two-line display: city, state — country line is implicit when only one
  /// country is enabled.
  String shortLabel(String lang) => '${cityLabel(lang)}, ${stateLabel(lang)}';
}
