import "../storage_service.dart";
import "../../models/triage.dart";

class TriageSessionRepository {
  static const key = "triage_sessions_v1";
  final StorageService _storage;
  TriageSessionRepository(this._storage);

  Future<List<ActivityResult>> list() async {
    final rows = await _storage.readJsonList(key);
    final items = <ActivityResult>[];
    for (final row in rows) {
      try {
        items.add(ActivityResult.fromMap(row));
      } catch (_) {
        // skip malformed row
      }
    }
    items.sort((a, b) => b.at.compareTo(a.at));
    return items;
  }

  Future<void> saveAll(List<ActivityResult> items) async {
    await _storage.writeJsonList(key, items.map((e) => e.toMap()).toList());
  }

  Future<void> add(ActivityResult result) async {
    final items = await list();
    items.add(result);
    await saveAll(items);
  }

  Future<int> totalScore() async {
    final items = await list();
    var sum = 0;
    for (final r in items) {
      sum += r.score;
    }
    return sum;
  }
}
