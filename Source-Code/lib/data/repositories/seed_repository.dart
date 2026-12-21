import "../storage_service.dart";
import "../seed_data.dart";
import "../../models/relief_request.dart";
import "../../models/readiness_guide.dart";
import "../../models/triage.dart";
import "relief_request_repository.dart";
import "readiness_guide_repository.dart";
import "triage_session_repository.dart";

/// Hydrates local storage on first launch without duplicating entries.
class SeedRepository {
  static const seededKey = "seed_v1_done";
  final StorageService _storage;
  final ReliefRequestRepository _requests;
  final ReadinessGuideRepository _guides;
  final TriageSessionRepository _triage;

  SeedRepository(this._storage, this._requests, this._guides, this._triage);

  Future<void> ensureSeeded() async {
    final done = await _storage.readRaw(seededKey);
    if (done == "1") return;

    final existingRequests = await _requests.list();
    if (existingRequests.isEmpty) {
      await _requests.saveAll(SeedData.reliefRequests());
    } else {
      // merge by id, keep existing
      final byId = {for (final r in existingRequests) r.id: r};
      for (final r in SeedData.reliefRequests()) {
        byId.putIfAbsent(r.id, () => r);
      }
      await _requests.saveAll(byId.values.toList());
    }

    final existingProgress = await _guides.loadCompletions();
    if (existingProgress.isEmpty) {
      // seed empty completion map for known guides (no fake completions)
      final seeded = <String, List<String>>{};
      for (final g in SeedData.readinessGuides()) {
        seeded[g.id] = <String>[];
      }
      await _guides.saveCompletions(seeded);
    }

    final existingSessions = await _triage.list();
    if (existingSessions.isEmpty) {
      await _triage.saveAll(<ActivityResult>[]);
    }

    await _storage.writeRaw(seededKey, "1");
  }

  List<ReadinessGuide> guides() => SeedData.readinessGuides();
  List<TriageScenario> scenarios() => SeedData.triageScenarios();
}
