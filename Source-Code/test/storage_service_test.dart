import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:needora/data/storage_service.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group("StorageService", () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test("readJsonList returns empty when missing", () async {
      final svc = StorageService();
      expect(await svc.readJsonList("missing"), isEmpty);
    });

    test("readJsonList resets malformed json", () async {
      SharedPreferences.setMockInitialValues({"k": "{not-json"});
      final svc = StorageService();
      expect(await svc.readJsonList("k"), isEmpty);
      expect((await SharedPreferences.getInstance()).getString("k"), isNull);
    });

    test("readJsonList resets wrong type", () async {
      SharedPreferences.setMockInitialValues({"k": "{\"a\":1}"});
      final svc = StorageService();
      expect(await svc.readJsonList("k"), isEmpty);
      expect((await SharedPreferences.getInstance()).getString("k"), isNull);
    });

    test("write/read list round-trip", () async {
      final svc = StorageService();
      await svc.writeJsonList("k", [
        {"id": "1", "name": "A"}
      ]);
      final out = await svc.readJsonList("k");
      expect(out, hasLength(1));
      expect(out.first["id"], "1");
    });

    test("readJsonMap resets malformed json", () async {
      SharedPreferences.setMockInitialValues({"m": "["});
      final svc = StorageService();
      expect(await svc.readJsonMap("m"), isEmpty);
      expect((await SharedPreferences.getInstance()).getString("m"), isNull);
    });

    test("map round-trip", () async {
      final svc = StorageService();
      await svc.writeJsonMap("m", {"g1": ["a", "b"]});
      final out = await svc.readJsonMap("m");
      expect(out["g1"], ["a", "b"]);
    });
  });
}
