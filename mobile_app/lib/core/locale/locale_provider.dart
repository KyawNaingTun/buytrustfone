import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _prefsKey = 'app_locale';

const supportedAppLocales = <Locale>[Locale('en'), Locale('my')];

const _defaultLocale = Locale('my');

class LocaleNotifier extends Notifier<Locale?> {
  SharedPreferences? _prefs;

  @override
  Locale? build() {
    _load();
    return _defaultLocale;
  }

  Future<void> _load() async {
    _prefs = await SharedPreferences.getInstance();
    final stored = _prefs!.getString(_prefsKey);
    if (stored == null) {
      state = _defaultLocale;
      return;
    }
    state = _decode(stored);
  }

  Future<void> setLocale(Locale? locale) async {
    state = locale;
    _prefs ??= await SharedPreferences.getInstance();
    if (locale == null) {
      await _prefs!.remove(_prefsKey);
    } else {
      await _prefs!.setString(_prefsKey, _encode(locale));
    }
  }

  String _encode(Locale locale) {
    if (locale.countryCode == null || locale.countryCode!.isEmpty) {
      return locale.languageCode;
    }
    return '${locale.languageCode}_${locale.countryCode}';
  }

  Locale? _decode(String raw) {
    final parts = raw.split('_');
    if (parts.length == 1) return Locale(parts.first);
    return Locale(parts.first, parts[1]);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(LocaleNotifier.new);

final langProvider = Provider<String>((ref) {
  return ref.watch(localeProvider)?.languageCode ?? 'my';
});
