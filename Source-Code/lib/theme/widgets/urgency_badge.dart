import "package:material_ui/material_ui.dart";
import "../urgency_tokens.dart";
import "../tokens.dart";

/// Compact severity/readiness badge (icon + label) using semantic urgency tokens.
class UrgencyBadge extends StatelessWidget {
  final UrgencyLevel level;
  final bool compact;
  const UrgencyBadge({super.key, required this.level, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final token = UrgencyToken.of(level, Theme.of(context).colorScheme);
    return Semantics(
      label: token.label,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpacing.xs : AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: token.container,
          borderRadius: AppRadius.chip,
          border: Border.all(color: token.color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(token.icon, size: compact ? 14 : 16, color: token.onContainer),
            const SizedBox(width: AppSpacing.xxs),
            Text(
              token.label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: token.onContainer,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
