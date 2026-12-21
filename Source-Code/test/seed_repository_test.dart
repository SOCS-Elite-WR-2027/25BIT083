import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:needora/data/storage_service.dart";
import "package:needora/data/repositories/relief_request_repository.dart";
import "package:needora/data/repositories/readiness_guide_repository.dart";
import "package:needora/data/repositories/triage_session_repository.dart";
import "package:needora/data/repositories/seed_repository.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group("SeedRepository", () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test("first launch hydrates data", () async {
      final storage = StorageService();
      final requests = ReliefRequestRepository(storage);
      final guides = ReadinessGuideRepository(storage);
      final triage = TriageSessionRepository(storage);
      final seed = SeedRepository(storage, requests, guides, triage);

      await seed.ensureSeeded();

      final list = await requests.list();
      expect(list.length, greaterThanOrEqualTo(5));
      expect(list.any((r) => r.id == "rr-vuln-001"), isTrue);
      // scoring applied
      expect(list.first.urgencyScore, greaterThan(0));

      final progress = await guides.loadCompletions();
      expect(progress.keys, contains("guide-prevent-1"));
      expect(await triage.list(), isEmpty);
    });

    test("does not duplicate on second run", () async {
      final storage = StorageService();
      final requests = ReliefRequestRepository(storage);
      final guides = ReadinessGuideRepository(storage);
      final triage = TriageSessionRepository(storage);
      final seed = SeedRepository(storage, requests, guides, triage);

      await seed.ensureSeeded();
      final count1 = (await requests.list()).length;
      await seed.ensureSeeded();
      final count2 = (await requests.list()).length;
      expect(count2, count1);
    });
  });
}
