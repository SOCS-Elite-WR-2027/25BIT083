enum PriorityTier { critical, high, moderate, monitor }

extension PriorityTierX on PriorityTier {
  String get label {
    switch (this) {
      case PriorityTier.critical:
        return "Critical";
      case PriorityTier.high:
        return "High";
      case PriorityTier.moderate:
        return "Moderate";
      case PriorityTier.monitor:
        return "Monitor";
    }
  }

  static PriorityTier fromScore(int score) {
    if (score >= 75) return PriorityTier.critical;
    if (score >= 50) return PriorityTier.high;
    if (score >= 25) return PriorityTier.moderate;
    return PriorityTier.monitor;
  }
}
