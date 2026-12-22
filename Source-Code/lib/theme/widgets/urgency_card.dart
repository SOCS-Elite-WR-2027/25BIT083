import "package:material_ui/material_ui.dart";
import "../urgency_tokens.dart";
import "../tokens.dart";

/// Card wrapper that surfaces a consistent urgency/readiness accent.
class UrgencyCard extends StatelessWidget {
  final UrgencyLevel level;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  const UrgencyCard({
    super.key,
    required this.level,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
  });

  @override
  Widget build(BuildContext context) {
    final token = UrgencyToken.of(level, Theme.of(context).colorScheme);
    final card = Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: token.color, width: 4)),
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
    return Semantics(
      label: "${token.label} item",
      child: card,
    );
  }
}
