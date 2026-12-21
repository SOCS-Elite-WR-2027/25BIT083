import "dart:convert";
import "package:shared_preferences/shared_preferences.dart";

/// SharedPreferences-backed JSON storage with safe fallback/reset on bad data.
class StorageService {
  final Future<SharedPreferences> Function() _prefsFactory;

  StorageService({Future<SharedPreferences> Function()? prefsFactory})
      : _prefsFactory = prefsFactory ?? SharedPreferences.getInstance;

  Future<SharedPreferences> get _prefs async => _prefsFactory();

  Future<String?> readRaw(String key) async => (await _prefs).getString(key);

  Future<void> writeRaw(String key, String value) async {
    await (await _prefs).setString(key, value);
  }

  Future<void> remove(String key) async {
    await (await _prefs).remove(key);
  }

  /// Reads a JSON list. Returns [] and resets the key when missing, empty,
  /// malformed, or the wrong type.
  Future<List<Map<String, dynamic>>> readJsonList(String key) async {
    final raw = await readRaw(key);
    if (raw == null || raw.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        await remove(key);
        return [];
      }
      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      await remove(key);
      return [];
    }
  }

  Future<void> writeJsonList(String key, List<Map<String, dynamic>> items) async {
    await writeRaw(key, jsonEncode(items));
  }

  /// Reads a JSON map. Returns {} and resets the key when missing, empty,
  /// malformed, or the wrong type.
  Future<Map<String, dynamic>> readJsonMap(String key) async {
    final raw = await readRaw(key);
    if (raw == null || raw.trim().isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        await remove(key);
        return {};
      }
      return Map<String, dynamic>.from(decoded);
    } catch (_) {
      await remove(key);
      return {};
    }
  }

  Future<void> writeJsonMap(String key, Map<String, dynamic> value) async {
    await writeRaw(key, jsonEncode(value));
  }
}
