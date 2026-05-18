import 'package:flutter/material.dart';

import '../services/firebase_service.dart';

class SettingsProvider extends ChangeNotifier {
  final FirebaseService _store;
  Locale _locale;
  ThemeMode _themeMode;

  SettingsProvider(this._store)
      : _locale = Locale(_store.savedLocale ?? 'ar'),
        _themeMode = _parse(_store.savedThemeMode);

  static ThemeMode _parse(String? s) {
    switch (s) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    await _store.setLocale(locale.languageCode);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final code = mode == ThemeMode.dark
        ? 'dark'
        : mode == ThemeMode.light
            ? 'light'
            : 'system';
    await _store.setThemeMode(code);
    notifyListeners();
  }
}
