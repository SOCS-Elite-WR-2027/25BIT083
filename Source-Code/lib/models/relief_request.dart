import "priority_tier.dart";

enum RequestStatus { newReport, inReview, ready, resolved }

class ReliefRequest {
  final String id;
  final String title;
  final String category;
  final String locationLabel;
  final int severity; // 1-5
  final int urgencyScore; // 0-100, computed
  final List<String> missingInfoFields;
  final List<String> verifiedInfoFields;
  final RequestStatus status;
  final String recommendedAction;
  final DateTime createdAt;

  const ReliefRequest({
    required this.id,
    required this.title,
    required this.category,
    required this.locationLabel,
    required this.severity,
    required this.urgencyScore,
    required this.missingInfoFields,
    required this.verifiedInfoFields,
    required this.status,
    required this.recommendedAction,
    required this.createdAt,
  });

  PriorityTier get tier => PriorityTierX.fromScore(urgencyScore);
  bool get hasInfoGaps => missingInfoFields.isNotEmpty;

  ReliefRequest copyWith({
    String? title,
    String? category,
    String? locationLabel,
    int? severity,
    int? urgencyScore,
    List<String>? missingInfoFields,
    List<String>? verifiedInfoFields,
    RequestStatus? status,
    String? recommendedAction,
    DateTime? createdAt,
  }) {
    return ReliefRequest(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      locationLabel: locationLabel ?? this.locationLabel,
      severity: severity ?? this.severity,
      urgencyScore: urgencyScore ?? this.urgencyScore,
      missingInfoFields: missingInfoFields ?? this.missingInfoFields,
      verifiedInfoFields: verifiedInfoFields ?? this.verifiedInfoFields,
      status: status ?? this.status,
      recommendedAction: recommendedAction ?? this.recommendedAction,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "title": title,
        "category": category,
        "locationLabel": locationLabel,
        "severity": severity,
        "urgencyScore": urgencyScore,
        "missingInfoFields": missingInfoFields,
        "verifiedInfoFields": verifiedInfoFields,
        "status": status.name,
        "recommendedAction": recommendedAction,
        "createdAt": createdAt.toIso8601String(),
      };

  factory ReliefRequest.fromMap(Map<String, dynamic> m) => ReliefRequest(
        id: m["id"] as String,
        title: m["title"] as String,
        category: (m["category"] as String?) ?? "General",
        locationLabel: (m["locationLabel"] as String?) ?? "",
        severity: (m["severity"] as int?) ?? 1,
        urgencyScore: (m["urgencyScore"] as int?) ?? 0,
        missingInfoFields: List<String>.from((m["missingInfoFields"] as List?) ?? const []),
        verifiedInfoFields: List<String>.from((m["verifiedInfoFields"] as List?) ?? const []),
        status: RequestStatus.values.firstWhere((e) => e.name == m["status"], orElse: () => RequestStatus.newReport),
        recommendedAction: (m["recommendedAction"] as String?) ?? "",
        createdAt: DateTime.parse(m["createdAt"] as String),
      );
}
