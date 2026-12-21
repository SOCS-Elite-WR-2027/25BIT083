import "../models/priority_tier.dart";
import "../models/relief_request.dart";

class ScoringResult {
  final int urgencyScore;
  final PriorityTier tier;
  final List<String> missingCriticalInfo;
  final List<String> cautionFlags;
  final String recommendedAction;

  const ScoringResult({
    required this.urgencyScore,
    required this.tier,
    required this.missingCriticalInfo,
    required this.cautionFlags,
    required this.recommendedAction,
  });
}

/// Deterministic prioritization and information-gap risk calculator.
/// Raises caution flags when critical data is missing (access status, headcount,
/// medical need, hazard). Pure function: same input => same output.
class PrioritizationEngine {
  static const List<String> criticalFields = [
    "accessStatus",
    "headcount",
    "medicalNeed",
    "hazard",
  ];

  static const Map<String, String> _flagMessages = {
    "accessStatus": "Access status unknown - verify safe entry/exit before dispatch.",
    "headcount": "Headcount missing - people affected may be undercounted.",
    "medicalNeed": "Medical need unknown - screen for injuries or urgent care.",
    "hazard": "Hazard status unknown - check for fire, flood, gas, or structural risk.",
  };

  static ScoringResult evaluate({
    required int severity,
    required List<String> missingInfoFields,
    required List<String> verifiedInfoFields,
    String locationLabel = "",
  }) {
    final sev = severity.clamp(1, 5);
    final missing = missingInfoFields.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();
    final verified = verifiedInfoFields.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();

    final missingCritical = criticalFields.where((f) => missing.contains(f) && !verified.contains(f)).toList();
    final cautionFlags = <String>[];
    for (final f in missingCritical) {
      cautionFlags.add(_flagMessages[f]!);
    }
    if (locationLabel.trim().isEmpty) {
      cautionFlags.add("Location missing - cannot route responders reliably.");
    }

    // Score: severity base + info-gap risk bump + location gap bump.
    var score = sev * 14; // 14..70
    score += missingCritical.length * 5; // +0..20 for unknown criticals (caution)
    if (locationLabel.trim().isEmpty) score += 5;
    if (missingCritical.isEmpty && locationLabel.trim().isNotEmpty) score += 10; // completeness confidence
    score = score.clamp(0, 100);

    final tier = PriorityTierX.fromScore(score);
    final recommendedAction = _recommend(tier, missingCritical, locationLabel.trim().isEmpty);

    return ScoringResult(
      urgencyScore: score,
      tier: tier,
      missingCriticalInfo: missingCritical,
      cautionFlags: cautionFlags,
      recommendedAction: recommendedAction,
    );
  }

  static String _recommend(PriorityTier tier, List<String> missingCritical, bool locationMissing) {
    if (locationMissing) return "Hold dispatch until location is confirmed; request precise location now.";
    if (missingCritical.isNotEmpty) {
      return "Collect missing critical info (${missingCritical.join(", ")}) before dispatch.";
    }
    switch (tier) {
      case PriorityTier.critical:
        return "Dispatch immediately with appropriate responders.";
      case PriorityTier.high:
        return "Prioritize next available response team.";
      case PriorityTier.moderate:
        return "Schedule response and continue monitoring.";
      case PriorityTier.monitor:
        return "Monitor and reassess if conditions change.";
    }
  }

  /// Applies scoring to a request, returning an updated immutable copy.
  static ReliefRequest applyTo(ReliefRequest request) {
    final result = evaluate(
      severity: request.severity,
      missingInfoFields: request.missingInfoFields,
      verifiedInfoFields: request.verifiedInfoFields,
      locationLabel: request.locationLabel,
    );
    return request.copyWith(
      urgencyScore: result.urgencyScore,
      recommendedAction: result.recommendedAction,
    );
  }
}
