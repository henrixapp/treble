import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  final SharedPreferences _prefs;
  static const _themeKey = 'is_dark_mode';
  static const _boardIPKey = "board_key";
  static const _boardPortKey = "board_port_key";
  static const _boardNameKey = "board_name_key";
  SettingsRepository(this._prefs);

  bool isDarkMode() => _prefs.getBool(_themeKey) ?? false;
  String BoardIP() => _prefs.getString(_boardIPKey) ?? "";
  int BoardPort() => _prefs.getInt(_boardPortKey) ?? 50051;
  String BoardName() => _prefs.getString(_boardNameKey) ?? "";

  Future<void> toggleTheme(bool value) async {
    await _prefs.setBool(_themeKey, value);
  }

  Future<void> setBoardIP(String value) async {
    await _prefs.setString(_boardIPKey, value);
  }

  Future<void> setBoardPort(int value) async {
    await _prefs.setInt(_boardPortKey, value);
  }

  Future<void> setBoardName(String value) async {
    await _prefs.setString(_boardNameKey, value);
  }
}
