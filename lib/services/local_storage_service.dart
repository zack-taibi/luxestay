import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_constants.dart';

/// LocalStorageService — Manages session state with SharedPreferences
class LocalStorageService {
  LocalStorageService._internal();
  static final LocalStorageService instance = LocalStorageService._internal();

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _preferences async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // ─── Session Management ───────────────────────────────────────────────────

  Future<bool> isLoggedIn() async {
    final prefs = await _preferences;
    return prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;
  }

  Future<void> setLoggedIn(bool value) async {
    final prefs = await _preferences;
    await prefs.setBool(AppConstants.keyIsLoggedIn, value);
  }

  Future<int?> getCurrentUserId() async {
    final prefs = await _preferences;
    return prefs.getInt(AppConstants.keyCurrentUser);
  }

  Future<void> setCurrentUserId(int userId) async {
    final prefs = await _preferences;
    await prefs.setInt(AppConstants.keyCurrentUser, userId);
  }

  Future<void> clearSession() async {
    final prefs = await _preferences;
    await prefs.remove(AppConstants.keyIsLoggedIn);
    await prefs.remove(AppConstants.keyCurrentUser);
  }

  // ─── First Launch ─────────────────────────────────────────────────────────

  Future<bool> isFirstLaunch() async {
    final prefs = await _preferences;
    return prefs.getBool(AppConstants.keyIsFirstLaunch) ?? true;
  }

  Future<void> setFirstLaunchDone() async {
    final prefs = await _preferences;
    await prefs.setBool(AppConstants.keyIsFirstLaunch, false);
  }

  // ─── Generic Getters/Setters ──────────────────────────────────────────────

  Future<String?> getString(String key) async {
    final prefs = await _preferences;
    return prefs.getString(key);
  }

  Future<void> setString(String key, String value) async {
    final prefs = await _preferences;
    await prefs.setString(key, value);
  }

  Future<bool?> getBool(String key) async {
    final prefs = await _preferences;
    return prefs.getBool(key);
  }

  Future<void> setBool(String key, bool value) async {
    final prefs = await _preferences;
    await prefs.setBool(key, value);
  }

  Future<void> remove(String key) async {
    final prefs = await _preferences;
    await prefs.remove(key);
  }

  Future<void> clearAll() async {
    final prefs = await _preferences;
    await prefs.clear();
  }
}

