import "package:material_ui/material_ui.dart";

enum UrgencyLevel { critical, high, moderate, readyVerified, infoGap }

class UrgencyToken {
  final UrgencyLevel level;
  final String label;
  final IconData icon;
  final Color color;
  final Color onColor;
  final Color container;
  final Color onContainer;

  const UrgencyToken({
    required this.level,
    required this.label,
    required this.icon,
    required this.color,
    required this.onColor,
    required this.container,
    required this.onContainer,
  });

  static UrgencyToken of(UrgencyLevel level, ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    switch (level) {
      case UrgencyLevel.critical:
        return UrgencyToken(
          level: level,
          label: "Critical",
          icon: Icons.error_rounded,
          color: scheme.error,
          onColor: scheme.onError,
          container: scheme.errorContainer,
          onContainer: scheme.onErrorContainer,
        );
      case UrgencyLevel.high:
        return UrgencyToken(
          level: level,
          label: "High",
          icon: Icons.warning_rounded,
          color: isDark ? const Color(0xFFFFB960) : const Color(0xFFB26A00),
          onColor: isDark ? const Color(0xFF3A2000) : Colors.white,
          container: isDark ? const Color(0xFF5C3700) : const Color(0xFFFFDDB3),
          onContainer: isDark ? const Color(0xFFFFDDB3) : const Color(0xFF5C3700),
        );
      case UrgencyLevel.moderate:
        return UrgencyToken(
          level: level,
          label: "Moderate",
          icon: Icons.schedule_rounded,
          color: isDark ? const Color(0xFFE0D170) : const Color(0xFF7A6A00),
          onColor: isDark ? const Color(0xFF332C00) : Colors.white,
          container: isDark ? const Color(0xFF4D4300) : const Color(0xFFF0E6A6),
          onContainer: isDark ? const Color(0xFFF0E6A6) : const Color(0xFF4D4300),
        );
      case UrgencyLevel.readyVerified:
        return UrgencyToken(
          level: level,
          label: "Ready / Verified",
          icon: Icons.verified_rounded,
          color: isDark ? const Color(0xFF7DD6A8) : const Color(0xFF2E7D5B),
          onColor: isDark ? const Color(0xFF0A3322) : Colors.white,
          container: isDark ? const Color(0xFF1F4D38) : const Color(0xFFCFE9D9),
          onContainer: isDark ? const Color(0xFFCFE9D9) : const Color(0xFF0F3D2A),
        );
      case UrgencyLevel.infoGap:
        return UrgencyToken(
          level: level,
          label: "Info gap",
          icon: Icons.help_outline_rounded,
          color: scheme.tertiary,
          onColor: scheme.onTertiary,
          container: scheme.tertiaryContainer,
          onContainer: scheme.onTertiaryContainer,
        );
    }
  }

  static UrgencyLevel fromDueDate(DateTime dueAt, {DateTime? now, bool isDone = false}) {
    if (isDone) return UrgencyLevel.readyVerified;
    final n = now ?? DateTime.now();
    if (dueAt.isBefore(n)) return UrgencyLevel.critical;
    final diff = dueAt.difference(n);
    if (diff <= const Duration(hours: 24)) return UrgencyLevel.high;
    if (diff <= const Duration(days: 3)) return UrgencyLevel.moderate;
    return UrgencyLevel.infoGap;
  }
}
