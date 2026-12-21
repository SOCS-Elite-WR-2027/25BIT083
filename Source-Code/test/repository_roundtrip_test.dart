import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:needora/data/storage_service.dart";
import "package:needora/data/repositories/relief_request_repository.dart";
import "package:needora/data/repositories/readiness_guide_repository.dart";
import "package:needora/data/repositories/triage_session_repository.dart";
import "package:needora/models/relief_request.dart";
import "package:needora/models/triage.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group("Repository persistence round-trips", () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test("ReliefRequestRepository saves and loads requests", () async {
      final repo = ReliefRequestRepository(StorageService());
      final r = ReliefRequest(
        id: "r1",
        title: "Flood",
        category: "Flood",
        locationLabel: "Ward 1",
        severity: 4,
        urgencyScore: 60,
        missingInfoFields: const ["medicalNeed"],
        verifiedInfoFields: const ["accessStatus"],
        status: RequestStatus.newReport,
        recommendedAction: "Collect info",
        createdAt: DateTime(2026, 1, 2),
      );
      await repo.upsert(r);
      final list = await repo.list();
      expect(list, hasLength(1));
      expect(list.first.id, "r1");
      expect(list.first.title, "Flood");
      expect(list.first.missingInfoFields, ["medicalNeed"]);
      expect(list.first.status, RequestStatus.newReport);
    });

    test("ReliefRequestRepository updates status/priority edits", () async {
      final repo = ReliefRequestRepository(StorageService());
      final r = ReliefRequest(
        id: "r2",
        title: "Fire",
        category: "Fire",
        locationLabel: "Block A",
        severity: 5,
        urgencyScore: 90,
        missingInfoFields: const [],
        verifiedInfoFields: const ["accessStatus", "headcount", "medicalNeed", "hazard"],
        status: RequestStatus.newReport,
        recommendedAction: "Dispatch",
        createdAt: DateTime(2026, 1, 2),
      );
      await repo.upsert(r);
      await repo.updateStatus("r2", RequestStatus.inReview);
      final list = await repo.list();
      expect(list.single.status, RequestStatus.inReview);
    });

    test("ReliefRequestRepository skips malformed rows safely", () async {
      SharedPreferences.setMockInitialValues({
        ReliefRequestRepository.key: '[{"id":"ok","title":"T","category":"C","locationLabel":"L","severity":1,"urgencyScore":1,"missingInfoFields":[],"verifiedInfoFields":[],"status":"newReport","recommendedAction":"a","createdAt":"2026-01-01T00:00:00.000"}, {"broken": true}]'
      });
      final repo = ReliefRequestRepository(StorageService());
      final list = await repo.list();
      expect(list.length, 1);
      expect(list.first.id, "ok");
    });

    test("ReadinessGuideRepository persists checklist completions", () async {
      final repo = ReadinessGuideRepository(StorageService());
      await repo.setItemDone("g-prep-1", "water", true);
      await repo.setItemDone("g-prep-1", "food", true);
      final map = await repo.loadCompletions();
      expect(map["g-prep-1"], containsAll(["water", "food"]));
      await repo.setItemDone("g-prep-1", "water", false);
      final map2 = await repo.loadCompletions();
      expect(map2["g-prep-1"], isNot(contains("water")));
    });

    test("TriageSessionRepository persists sessions, scores, timestamps", () async {
      final repo = TriageSessionRepository(StorageService());
      await repo.add(ActivityResult(
        scenarioId: "s1",
        choiceId: "c1",
        correct: true,
        score: 10,
        at: DateTime(2026, 1, 1, 10),
        note: "Good choice",
      ));
      await repo.add(ActivityResult(
        scenarioId: "s2",
        choiceId: "c2",
        correct: false,
        score: 0,
        at: DateTime(2026, 1, 1, 11),
        note: "Review access info",
      ));
      final list = await repo.list();
      expect(list, hasLength(2));
      expect(list.first.scenarioId, "s2"); // newest first
      expect(await repo.totalScore(), 10);
      expect(list.first.at, DateTime(2026, 1, 1, 11));
    });

    test("TriageSessionRepository handles malformed stored json", () async {
      SharedPreferences.setMockInitialValues({TriageSessionRepository.key: "not-json"});
      final repo = TriageSessionRepository(StorageService());
      expect(await repo.list(), isEmpty);
    });
  });
}
