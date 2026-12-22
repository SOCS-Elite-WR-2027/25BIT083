import "package:material_ui/material_ui.dart";
import "../urgency_tokens.dart";

/// Filter/select chip styled by semantic urgency token.
class UrgencyChip extends StatelessWidget {
  final UrgencyLevel level;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  const UrgencyChip({super.key, required this.level, this.selected = false, this.onSelected});

  @override
  Widget build(BuildContext context) {
    final token = UrgencyToken.of(level, Theme.of(context).colorScheme);
    return FilterChip(
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
      avatar: Icon(token.icon, size: 16, color: selected ? token.onContainer : token.color),
      label: Text(token.label),
      labelStyle: TextStyle(
        color: selected ? token.onContainer : token.color,
        fontWeight: FontWeight.w600,
      ),
      backgroundColor: Theme.of(context).colorScheme.surface,
      selectedColor: token.container,
      side: BorderSide(color: token.color.withValues(alpha: 0.5)),
    );
  }
}
