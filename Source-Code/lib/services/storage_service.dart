import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/safety_models.dart';

class StorageService {
  static const _checklistsKey = 'checksafe_checklists_v1';
  static const _logsKey = 'checksafe_logs_v1';
  static const _themeModeKey = 'checksafe_theme_mode_v1';
  static const _hasSeenWelcomeKey = 'checksafe_has_seen_welcome_v1';
  static const _userEmailKey = 'checksafe_user_email_v1';
  static const _userNameKey = 'checksafe_user_name_v1';
  static const _userPhoneKey = 'checksafe_user_phone_v1';

  Future<List<SafetyChecklist>?> loadChecklists() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_checklistsKey);
    if (raw == null || raw.isEmpty) return null;

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((entry) => SafetyChecklist.fromJson(Map<String, dynamic>.from(entry as Map)))
        .toList();
  }

  Future<void> saveChecklists(List<SafetyChecklist> checklists) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(checklists.map((item) => item.toJson()).toList());
    await prefs.setString(_checklistsKey, encoded);
  }

  Future<List<CheckLogEntry>?> loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_logsKey);
    if (raw == null || raw.isEmpty) return null;

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((entry) => CheckLogEntry.fromJson(Map<String, dynamic>.from(entry as Map)))
        .toList();
  }

  Future<void> saveLogs(List<CheckLogEntry> logs) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(logs.map((entry) => entry.toJson()).toList());
    await prefs.setString(_logsKey, encoded);
  }

  Future<ThemeMode?> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_themeModeKey);
    if (raw == null) return null;

    return ThemeMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  Future<bool?> loadHasSeenWelcome() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_hasSeenWelcomeKey);
  }

  Future<void> saveHasSeenWelcome(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hasSeenWelcomeKey, value);
  }

  Future<String?> loadUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey);
  }

  Future<void> saveUserEmail(String? email) async {
    final prefs = await SharedPreferences.getInstance();
    if (email == null || email.isEmpty) {
      await prefs.remove(_userEmailKey);
    } else {
      await prefs.setString(_userEmailKey, email);
    }
  }

  Future<String?> loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  Future<String?> loadUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userPhoneKey);
  }

  Future<void> saveUserProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name);
    await prefs.setString(_userEmailKey, email);
    await prefs.setString(_userPhoneKey, phone);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_checklistsKey);
    await prefs.remove(_logsKey);
    await prefs.remove(_themeModeKey);
    await prefs.remove(_hasSeenWelcomeKey);
    await prefs.remove(_userEmailKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userPhoneKey);
  }
}
