import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:needora/data/storage_service.dart";
import "package:needora/data/repositories/relief_request_repository.dart";
import "package:needora/models/relief_request.dart";
import "package:needora/models/prioritization_engine.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group("ReliefRequestRepository filtering/gap resolution support", () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test("persists gap resolution and reprioritizes", () async {
      final repo = ReliefRequestRepository(StorageService());
      final base = ReliefRequest(
        id: "r1",
        title: "Case",
        category: "Medical",
        locationLabel: "Camp",
        severity: 4,
        urgencyScore: 0,
        missingInfoFields: const ["accessStatus", "medicalNeed"],
        verifiedInfoFields: const [],
        status: RequestStatus.newReport,
        recommendedAction: "",
        createdAt: DateTime(2026, 1, 1),
      );
      final scored = PrioritizationEngine.applyTo(base);
      await repo.upsert(scored);
      final resolved = PrioritizationEngine.applyTo(scored.copyWith(
        missingInfoFields: const [],
        verifiedInfoFields: const ["accessStatus", "medicalNeed", "hazard", "headcount"],
        status: RequestStatus.ready,
      ));
      await repo.upsert(resolved);
      final list = await repo.list();
      expect(list.single.missingInfoFields, isEmpty);
      expect(list.single.status, RequestStatus.ready);
      expect(list.single.urgencyScore, greaterThan(0));
    });

    test("stores multiple requests for filter scenarios", () async {
      final repo = ReliefRequestRepository(StorageService());
      await repo.saveAll([
        ReliefRequest(id: "a", title: "Water", category: "Water & Sanitation", locationLabel: "North", severity: 3, urgencyScore: 30, missingInfoFields: const ["hazard"], verifiedInfoFields: const [], status: RequestStatus.newReport, recommendedAction: "", createdAt: DateTime(2026,1,1)),
        ReliefRequest(id: "b", title: "Power", category: "Power/Access", locationLabel: "East", severity: 5, urgencyScore: 80, missingInfoFields: const [], verifiedInfoFields: const ["hazard"], status: RequestStatus.ready, recommendedAction: "", createdAt: DateTime(2026,1,1)),
      ]);
      final list = await repo.list();
      expect(list.where((r) => r.hasInfoGaps).length, 1);
      expect(list.where((r) => r.category == "Power/Access").length, 1);
    });
  });
}
