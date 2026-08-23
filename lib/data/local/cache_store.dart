import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:profile_explorer/data/models/user_profile.dart';

class CacheStore {
  CacheStore(this._prefs);

  static const _meKey = 'pe.cache.me';
  static const _usersKey = 'pe.cache.users';
  static const _themeKey = 'pe.theme.dark';

  final SharedPreferences _prefs;

  Future<void> saveMe(UserProfile profile) async {
    await _prefs.setString(_meKey, jsonEncode(profile.toJson()));
  }

  UserProfile? readMe() {
    final raw = _prefs.getString(_meKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveUsers(UsersPage page) async {
    await _prefs.setString(_usersKey, jsonEncode(page.toJson()));
  }

  UsersPage? readUsers() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return UsersPage.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> clearSessionCache() async {
    await _prefs.remove(_meKey);
    await _prefs.remove(_usersKey);
  }

  bool? readDarkMode() => _prefs.getBool(_themeKey);

  Future<void> saveDarkMode(bool isDark) => _prefs.setBool(_themeKey, isDark);
}
