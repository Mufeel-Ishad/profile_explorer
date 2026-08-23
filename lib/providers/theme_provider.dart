import 'package:flutter/material.dart';
import 'package:profile_explorer/data/local/cache_store.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._cache) {
    final dark = _cache.readDarkMode();
    _mode = dark == true ? ThemeMode.dark : ThemeMode.light;
  }

  final CacheStore _cache;
  ThemeMode _mode = ThemeMode.light;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> toggle() async {
    _mode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await _cache.saveDarkMode(isDark);
  }
}
