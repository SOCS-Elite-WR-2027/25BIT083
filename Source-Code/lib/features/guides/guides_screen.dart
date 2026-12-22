import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "../../app_scope.dart";
import "../../models/readiness_guide.dart";
import "../../theme/tokens.dart";

class GuidesScreen extends StatefulWidget {
  final ValueListenable<int>? refreshListenable;
  const GuidesScreen({super.key, this.refreshListenable});

  @override
  State<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends State<GuidesScreen> {
  late Future<Map<String, List<String>>> _progressFuture;
  late List<ReadinessGuide> _guides;

  @override
  void initState() {
    super.initState();
    widget.refreshListenable?.addListener(_onRefreshSignal);
  }

  @override
  void didUpdateWidget(covariant GuidesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshListenable != widget.refreshListenable) {
      oldWidget.refreshListenable?.removeListener(_onRefreshSignal);
      widget.refreshListenable?.addListener(_onRefreshSignal);
    }
  }

  @override
  void dispose() {
    widget.refreshListenable?.removeListener(_onRefreshSignal);
    super.dispose();
  }

  void _onRefreshSignal() {
    if (mounted) _reload();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = AppScope.of(context);
    _guides = scope.seed.guides();
    _progressFuture = scope.guides.loadCompletions();
  }

  Future<void> _reload() async {
    setState(() {
      _progressFuture = AppScope.of(context).guides.loadCompletions();
    });
    await _progressFuture;
  }

  Future<void> _toggle(String guideId, String itemId, bool done) async {
    await AppScope.of(context).guides.setItemDone(guideId, itemId, done);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, List<String>>>(
      future: _progressFuture,
      builder: (context, snap) {
        final progress = snap.data ?? const <String, List<String>>{};
        final totalItems = _guides.fold<int>(0, (s, g) => s + g.items.length);
        final doneItems = _guides.fold<int>(0, (s, g) {
          final done = progress[g.id] ?? const <String>[];
          return s + g.items.where((i) => done.contains(i.id)).length;
        });
        final pct = totalItems == 0 ? 0.0 : doneItems / totalItems;

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text("Prevention, Readiness & Safe Action", style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text("Actionable playbooks to avoid information-gap delays during relief coordination.",
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text("Overall readiness progress", style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.sm),
                        LinearProgressIndicator(value: pct, minHeight: 10, borderRadius: BorderRadius.circular(8)),
                        const SizedBox(height: AppSpacing.xs),
                        Text("$doneItems / $totalItems checklist items completed (${(pct * 100).round()}%)",
                            style: Theme.of(context).textTheme.bodySmall),
                      ]),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _Section(
                    title: "Prevention",
                    subtitle: "Reduce risk and screen hazards early.",
                    kind: GuideKind.prevention,
                    guides: _guides,
                    progress: progress,
                    onToggle: _toggle,
                  ),
                  _Section(
                    title: "Readiness",
                    subtitle: "Be prepared and keep communication resilient.",
                    kind: GuideKind.readiness,
                    guides: _guides,
                    progress: progress,
                    onToggle: _toggle,
                  ),
                  _Section(
                    title: "Appropriate action",
                    subtitle: "Verify facts and act safely during response.",
                    kind: GuideKind.appropriateAction,
                    guides: _guides,
                    progress: progress,
                    onToggle: _toggle,
                  ),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String subtitle;
  final GuideKind kind;
  final List<ReadinessGuide> guides;
  final Map<String, List<String>> progress;
  final Future<void> Function(String guideId, String itemId, bool done) onToggle;
  const _Section({required this.title, required this.subtitle, required this.kind, required this.guides, required this.progress, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final items = guides.where((g) => g.kind == kind).toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 2),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: AppSpacing.sm),
        for (final g in items) _GuideCard(guide: g, completed: progress[g.id] ?? const [], onToggle: onToggle),
      ]),
    );
  }
}

class _GuideCard extends StatelessWidget {
  final ReadinessGuide guide;
  final List<String> completed;
  final Future<void> Function(String guideId, String itemId, bool done) onToggle;
  const _GuideCard({required this.guide, required this.completed, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final doneCount = guide.items.where((i) => completed.contains(i.id)).length;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: CircleAvatar(
          radius: 18,
          child: Text("$doneCount/${guide.items.length}", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
        ),
        title: Text(guide.title),
        subtitle: Text(guide.summary),
        children: [
          for (final item in guide.items)
            CheckboxListTile(
              value: completed.contains(item.id),
              title: Text(item.label),
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (v) => onToggle(guide.id, item.id, v ?? false),
            ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}
