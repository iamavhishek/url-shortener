import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the chosen theme on this device.
class ThemeStore {
  static const _key = 'theme';

  Future<ThemeMode> read() async {
    final name = (await SharedPreferences.getInstance()).getString(_key);
    return ThemeMode.values.asNameMap()[name] ?? ThemeMode.system;
  }

  Future<void> save(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }
}
