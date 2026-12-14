import 'package:shared_preferences/shared_preferences.dart';

/// Persists backend connection URL, watch device ID, and pairing state.
class ServerConfig {
  static const String defaultBaseUrl = 'http://10.0.2.2:4000';
  static const String defaultWatchDeviceId = 'ALADA-WATCH-001';

  static const String _keyBaseUrl = 'alada_watch_base_url';
  static const String _keyDeviceId = 'alada_watch_device_id';
  static const String _keyIsPaired = 'alada_watch_is_paired';

  String baseUrl = defaultBaseUrl;
  String watchDeviceId = defaultWatchDeviceId;
  bool isPaired = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final storedUrl = prefs.getString(_keyBaseUrl);
    if (storedUrl != null && storedUrl.trim().isNotEmpty) {
      baseUrl = normalizeUrl(storedUrl);
    }
    final storedId = prefs.getString(_keyDeviceId);
    if (storedId != null && storedId.trim().isNotEmpty) {
      watchDeviceId = storedId.trim();
    }
    isPaired = prefs.getBool(_keyIsPaired) ?? false;
  }

  Future<void> saveUrl(String rawUrl) async {
    final normalized = normalizeUrl(rawUrl);
    baseUrl = normalized;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl, normalized);
  }

  Future<void> setPaired(bool paired) async {
    isPaired = paired;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsPaired, paired);
  }

  Future<void> resetPairing() async {
    isPaired = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsPaired, false);
  }

  static String normalizeUrl(String input) {
    var trimmed = input.trim();
    if (trimmed.isEmpty) return defaultBaseUrl;
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'http://$trimmed';
    }
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }
}
