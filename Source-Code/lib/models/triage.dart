class TriageChoice {
  final String id;
  final String label;
  final bool isAppropriate;
  final String feedback;
  const TriageChoice({required this.id, required this.label, required this.isAppropriate, required this.feedback});
}

class TriageScenario {
  final String id;
  final String title;
  final String situation;
  final List<TriageChoice> choices;
  final String recommendedAction;
  const TriageScenario({
    required this.id,
    required this.title,
    required this.situation,
    required this.choices,
    required this.recommendedAction,
  });
}

class ActivityResult {
  final String scenarioId;
  final String choiceId;
  final bool correct;
  final int score;
  final DateTime at;
  final String note;
  const ActivityResult({
    required this.scenarioId,
    required this.choiceId,
    required this.correct,
    required this.score,
    required this.at,
    required this.note,
  });

  Map<String, dynamic> toMap() => {
        "scenarioId": scenarioId,
        "choiceId": choiceId,
        "correct": correct,
        "score": score,
        "at": at.toIso8601String(),
        "note": note,
      };

  factory ActivityResult.fromMap(Map<String, dynamic> m) => ActivityResult(
        scenarioId: m["scenarioId"] as String,
        choiceId: m["choiceId"] as String,
        correct: (m["correct"] as bool?) ?? false,
        score: (m["score"] as int?) ?? 0,
        at: DateTime.parse(m["at"] as String),
        note: (m["note"] as String?) ?? "",
      );
}
