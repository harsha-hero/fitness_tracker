import 'package:shared_preferences/shared_preferences.dart';

class AppStorage {
  static Future<SharedPreferences> _prefs() async => await SharedPreferences.getInstance();

  static Future<int?> getInt(String key) async {
    final prefs = await _prefs();
    return prefs.getInt(key);
  }

  static Future<void> setInt(String key, int value) async {
    final prefs = await _prefs();
    await prefs.setInt(key, value);
  }

  static Future<String?> getString(String key) async {
    final prefs = await _prefs();
    return prefs.getString(key);
  }

  static Future<void> setString(String key, String value) async {
    final prefs = await _prefs();
    await prefs.setString(key, value);
  }
}

