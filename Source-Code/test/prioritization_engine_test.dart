import "package:flutter_test/flutter_test.dart";
import "package:needora/models/prioritization_engine.dart";
import "package:needora/models/priority_tier.dart";
import "package:needora/models/relief_request.dart";

void main() {
  group("PrioritizationEngine.evaluate", () {
    test("is deterministic for the same input", () {
      final a = PrioritizationEngine.evaluate(
        severity: 4,
        missingInfoFields: const ["medicalNeed", "hazard"],
        verifiedInfoFields: const ["accessStatus"],
        locationLabel: "Ward 7",
      );
      final b = PrioritizationEngine.evaluate(
        severity: 4,
        missingInfoFields: const ["medicalNeed", "hazard"],
        verifiedInfoFields: const ["accessStatus"],
        locationLabel: "Ward 7",
      );
      expect(a.urgencyScore, b.urgencyScore);
      expect(a.tier, b.tier);
      expect(a.missingCriticalInfo, b.missingCriticalInfo);
      expect(a.cautionFlags, b.cautionFlags);
      expect(a.recommendedAction, b.recommendedAction);
    });

    test("raises caution flags when critical data is missing", () {
      final r = PrioritizationEngine.evaluate(
        severity: 3,
        missingInfoFields: const ["accessStatus", "headcount", "medicalNeed", "hazard"],
        verifiedInfoFields: const [],
        locationLabel: "Shelter A",
      );
      expect(r.missingCriticalInfo, containsAll(["accessStatus", "headcount", "medicalNeed", "hazard"]));
      expect(r.cautionFlags.length, 4);
      expect(r.cautionFlags.any((f) => f.toLowerCase().contains("access")), isTrue);
      expect(r.cautionFlags.any((f) => f.toLowerCase().contains("headcount")), isTrue);
      expect(r.cautionFlags.any((f) => f.toLowerCase().contains("medical")), isTrue);
      expect(r.cautionFlags.any((f) => f.toLowerCase().contains("hazard")), isTrue);
    });

    test("does not flag critical fields that are verified", () {
      final r = PrioritizationEngine.evaluate(
        severity: 5,
        missingInfoFields: const ["accessStatus", "headcount"],
        verifiedInfoFields: const ["accessStatus"],
        locationLabel: "Sector 2",
      );
      expect(r.missingCriticalInfo, ["headcount"]);
      expect(r.cautionFlags.length, 1);
      expect(r.cautionFlags.single.toLowerCase().contains("headcount"), isTrue);
    });

    test("raises location caution when location is missing", () {
      final r = PrioritizationEngine.evaluate(
        severity: 5,
        missingInfoFields: const [],
        verifiedInfoFields: const ["accessStatus", "headcount", "medicalNeed", "hazard"],
        locationLabel: "",
      );
      expect(r.cautionFlags.any((f) => f.toLowerCase().contains("location")), isTrue);
      expect(r.recommendedAction.toLowerCase().contains("location"), isTrue);
    });

    test("computes higher score for higher severity and more gaps", () {
      final low = PrioritizationEngine.evaluate(
        severity: 1,
        missingInfoFields: const [],
        verifiedInfoFields: const ["accessStatus", "headcount", "medicalNeed", "hazard"],
        locationLabel: "Camp 1",
      );
      final high = PrioritizationEngine.evaluate(
        severity: 5,
        missingInfoFields: const ["accessStatus", "headcount", "medicalNeed", "hazard"],
        verifiedInfoFields: const [],
        locationLabel: "",
      );
      expect(high.urgencyScore, greaterThan(low.urgencyScore));
      expect(high.tier, PriorityTier.critical);
    });

    test("maps score to expected tier boundaries", () {
      expect(PriorityTierX.fromScore(75), PriorityTier.critical);
      expect(PriorityTierX.fromScore(50), PriorityTier.high);
      expect(PriorityTierX.fromScore(25), PriorityTier.moderate);
      expect(PriorityTierX.fromScore(10), PriorityTier.monitor);
    });

    test("recommends collecting missing critical info before dispatch", () {
      final r = PrioritizationEngine.evaluate(
        severity: 4,
        missingInfoFields: const ["medicalNeed"],
        verifiedInfoFields: const [],
        locationLabel: "Zone B",
      );
      expect(r.recommendedAction.toLowerCase().contains("missing critical info"), isTrue);
      expect(r.recommendedAction.contains("medicalNeed"), isTrue);
    });

    test("applyTo returns updated immutable copy", () {
      final request = ReliefRequest(
        id: "r1",
        title: "Flooded block",
        category: "Flood",
        locationLabel: "Block C",
        severity: 5,
        urgencyScore: 0,
        missingInfoFields: const ["hazard", "headcount"],
        verifiedInfoFields: const ["accessStatus"],
        status: RequestStatus.newReport,
        recommendedAction: "",
        createdAt: DateTime(2026, 1, 1),
      );
      final updated = PrioritizationEngine.applyTo(request);
      expect(updated.id, request.id);
      expect(updated.urgencyScore, greaterThan(0));
      expect(updated.recommendedAction.isNotEmpty, isTrue);
      expect(updated.tier, isA<PriorityTier>());
      // original unchanged
      expect(request.urgencyScore, 0);
    });
  });
}
