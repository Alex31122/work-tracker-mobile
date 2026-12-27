import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static const String productionUrl = 'https://hectorhv.com';
  static const String _keyBaseUrl = 'app_base_url';
  static const String _keyOrigin = 'app_origin';

  /// Por defecto conecta directo al servidor de producción (https://hectorhv.com).
  /// Puede cambiarse en cualquier momento desde el diálogo de Configuración.
  static String get defaultBaseUrl => productionUrl;

  static String get defaultOrigin => productionUrl;

  static String normalizeUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_keyBaseUrl);
    return (saved != null && saved.trim().isNotEmpty)
        ? normalizeUrl(saved)
        : defaultBaseUrl;
  }

  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl, normalizeUrl(url));
  }

  static Future<String> getOrigin() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_keyOrigin);
    return (saved != null && saved.trim().isNotEmpty)
        ? normalizeUrl(saved)
        : defaultOrigin;
  }

  static Future<void> setOrigin(String origin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyOrigin, normalizeUrl(origin));
  }
}
