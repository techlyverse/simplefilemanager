import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/enums.dart';

class Preferences {
  const Preferences._();

  static late final SharedPreferences _prefs;
  static const _keyViewType = 'viewType';
  static const _keyAndroidSdk = 'androidSdk';
  static const _keyLanguage = 'language';
  static const _keySortField = 'sortField';
  static const _keySortAscending = 'sortAscending';
  static const _keyShowHidden = 'showHidden';
  static const _keyThemeMode = 'themeMode';

  static Future<void> initPreferences() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> setViewType(bool showGridView) async =>
      await _prefs.setBool(_keyViewType, showGridView);
  static bool getViewType() => _prefs.getBool(_keyViewType) ?? true;

  static Future<void> setAndroidVersion(int sdk) async =>
      await _prefs.setInt(_keyAndroidSdk, sdk);
  static int? getAndroidVersion() => _prefs.getInt(_keyAndroidSdk);

  static Future<void> setLanguage(String languageCode) async =>
      await _prefs.setString(_keyLanguage, languageCode);
  static String? getLanguage() => _prefs.getString(_keyLanguage);
  static Future<void> clearLanguage() async => await _prefs.remove(_keyLanguage);

  static Future<void> setSortField(SortField field) async =>
      await _prefs.setInt(_keySortField, field.index);
  static SortField getSortField() {
    final idx = _prefs.getInt(_keySortField) ?? 0;
    return (idx >= 0 && idx < SortField.values.length)
        ? SortField.values[idx]
        : SortField.name;
  }

  static Future<void> setSortAscending(bool ascending) async =>
      await _prefs.setBool(_keySortAscending, ascending);
  static bool getSortAscending() => _prefs.getBool(_keySortAscending) ?? true;

  static Future<void> setShowHidden(bool showHidden) async =>
      await _prefs.setBool(_keyShowHidden, showHidden);
  static bool getShowHidden() => _prefs.getBool(_keyShowHidden) ?? false;

  static Future<void> setThemeMode(ThemeMode mode) async =>
      await _prefs.setInt(_keyThemeMode, mode.index);
  static ThemeMode getThemeMode() {
    final idx = _prefs.getInt(_keyThemeMode) ?? ThemeMode.system.index;
    return (idx >= 0 && idx < ThemeMode.values.length)
        ? ThemeMode.values[idx]
        : ThemeMode.system;
  }
}
