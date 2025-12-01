import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  AppPrefs._();
  static final instance = AppPrefs._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  bool? getBool(String key) => _prefs?.getBool(key);
  Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  String? getString(String key) => _prefs?.getString(key);
  Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  int? getInt(String key) => _prefs?.getInt(key);
  Future<void> setInt(String key, int value) async {
    await _prefs?.setInt(key, value);
  }
}
