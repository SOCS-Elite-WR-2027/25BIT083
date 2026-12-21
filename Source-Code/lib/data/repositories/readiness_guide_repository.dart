import "../storage_service.dart";
import "../../models/readiness_guide.dart";

class ReadinessGuideRepository {
  static const key = "readiness_checklist_v1";
  final StorageService _storage;
  ReadinessGuideRepository(this._storage);

  List<ReadinessGuide> seeded() => const [
    ReadinessGuide(
      id: "g-prep-1",
      title: "Household readiness kit",
      kind: GuideKind.readiness,
      summary: "Prepare essentials before an emergency.",
      items: [
        ChecklistItem(id: "water", label: "Water for 3 days"),
        ChecklistItem(id: "food", label: "Non-perishable food"),
        ChecklistItem(id: "meds", label: "Medications and first aid"),
        ChecklistItem(id: "docs", label: "Copies of important documents"),
      ],
    ),
    ReadinessGuide(
      id: "g-prev-1",
      title: "Flood prevention basics",
      kind: GuideKind.prevention,
      summary: "Reduce risk before flooding.",
      items: [
        ChecklistItem(id: "drains", label: "Clear drains and gutters"),
        ChecklistItem(id: "power", label: "Know how to shut off power"),
        ChecklistItem(id: "route", label: "Plan an evacuation route"),
      ],
    ),
    ReadinessGuide(
      id: "g-act-1",
      title: "Appropriate action during hazard",
      kind: GuideKind.appropriateAction,
      summary: "Act safely when a hazard is reported.",
      items: [
        ChecklistItem(id: "safe", label: "Move to a safe location"),
        ChecklistItem(id: "call", label: "Contact local emergency services"),
        ChecklistItem(id: "info", label: "Share accurate headcount and location"),
      ],
    ),
  ];

  Future<Map<String, List<String>>> loadCompletions() async {
    final map = await _storage.readJsonMap(key);
    final out = <String, List<String>>{};
    for (final entry in map.entries) {
      final v = entry.value;
      if (v is List) {
        out[entry.key] = v.whereType<String>().toList();
      }
    }
    return out;
  }

  Future<void> saveCompletions(Map<String, List<String>> completions) async {
    await _storage.writeJsonMap(key, completions);
  }

  Future<void> setItemDone(String guideId, String itemId, bool done) async {
    final all = await loadCompletions();
    final current = all[guideId]?.toSet() ?? <String>{};
    if (done) {
      current.add(itemId);
    } else {
      current.remove(itemId);
    }
    all[guideId] = current.toList();
    await saveCompletions(all);
  }
}
