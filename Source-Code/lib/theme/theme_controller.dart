import "package:material_ui/material_ui.dart";
import "../../data/storage_service.dart";

class ThemeController extends ChangeNotifier {
  static const _key = "theme_mode_v1";
  final StorageService _storage;
  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;

  ThemeController(this._storage);

  Future<void> load() async {
    final raw = await _storage.readRaw(_key);
    switch (raw) {
      case "light":
        _mode = ThemeMode.light;
        break;
      case "dark":
        _mode = ThemeMode.dark;
        break;
      default:
        _mode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    final value = switch (mode) {
      ThemeMode.light => "light",
      ThemeMode.dark => "dark",
      ThemeMode.system => "system",
    };
    await _storage.writeRaw(_key, value);
  }
}
