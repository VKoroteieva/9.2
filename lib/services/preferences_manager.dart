import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesManager {
  static const String _key = 'user_settings';

  // Типові налаштування
  Map<String, dynamic> defaultSettings = {
    'name': '',
    'email': '',
    'age': 18,
    'theme': 'system',
    'fontSize': 16.0,
    'language': 'uk',
    'compactMode': false,
    'pushNotifications': true,
    'emailNotifications': false,
    'categories': ['Tech', 'Books']
  };

  // Авто-збереження при кожній зміні
  Future<void> saveSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(settings));
  }

  // Завантаження при старті
  Future<Map<String, dynamic>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString(_key);
    if (data == null) return defaultSettings;
    return jsonDecode(data);
  }

  // Експорт у JSON (для пункту 3)
  String exportToJson(Map<String, dynamic> settings) {
    return jsonEncode(settings);
  }
}
