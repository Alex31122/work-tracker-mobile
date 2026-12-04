import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static const String _keyBaseUrl = 'app_base_url';
  static const String _keyOrigin = 'app_origin';

  static String get defaultBaseUrl {
    if (kIsWeb) return 'http://localhost:3000';
    if (Platform.isAndroid) {
      // 10.0.2.2 es el localhost del host en emulador Android
      return 'http://10.0.2.2:3000';
    }
    // Linux / macOS / Windows desktop
    return 'http://localhost:3000';
  }

  static String get defaultOrigin {
    return 'http://localhost';
  }

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyBaseUrl) ?? defaultBaseUrl;
  }

  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl, url.trim());
  }

  static Future<String> getOrigin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyOrigin) ?? defaultOrigin;
  }

  static Future<void> setOrigin(String origin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyOrigin, origin.trim());
  }
}
