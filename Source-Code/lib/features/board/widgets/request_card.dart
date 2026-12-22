import "package:material_ui/material_ui.dart";
import "../../../models/relief_request.dart";
import "../../../models/priority_tier.dart";
import "../../../theme/tokens.dart";
import "../../../theme/urgency_tokens.dart";
import "../../../theme/widgets/urgency_badge.dart";
import "../../../theme/widgets/urgency_card.dart";

class RequestCard extends StatelessWidget {
  final ReliefRequest request;
  final VoidCallback? onTap;
  const RequestCard({super.key, required this.request, this.onTap});

  UrgencyLevel _levelFor(PriorityTier tier) => switch (tier) {
        PriorityTier.critical => UrgencyLevel.critical,
        PriorityTier.high => UrgencyLevel.high,
        PriorityTier.moderate => UrgencyLevel.moderate,
        PriorityTier.monitor => UrgencyLevel.infoGap,
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final level = _levelFor(request.tier);
    return UrgencyCard(
      level: level,
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text(request.title, style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(width: AppSpacing.sm),
          UrgencyBadge(level: level, compact: true),
        ]),
        const SizedBox(height: AppSpacing.xs),
        Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: [
          _MetaChip(icon: Icons.category_outlined, label: request.category),
          _MetaChip(icon: Icons.place_outlined, label: request.locationLabel.isEmpty ? "Location unknown" : request.locationLabel),
          _MetaChip(icon: Icons.speed_rounded, label: "Score ${request.urgencyScore}"),
          _MetaChip(icon: Icons.flag_outlined, label: request.status.name),
        ]),
        if (request.missingInfoFields.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text("Missing info (delays safe decisions):", style: Theme.of(context).textTheme.labelMedium?.copyWith(color: scheme.error)),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final f in request.missingInfoFields)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 4),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: AppRadius.chip,
                    border: Border.all(color: scheme.error.withValues(alpha: 0.4)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.warning_amber_rounded, size: 14, color: scheme.onErrorContainer),
                    const SizedBox(width: 4),
                    Text(f, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onErrorContainer, fontWeight: FontWeight.w700)),
                  ]),
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Text(request.recommendedAction, style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 4),
      decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: AppRadius.chip),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: scheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ]),
    );
  }
}
