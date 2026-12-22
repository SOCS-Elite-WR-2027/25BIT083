import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "../../app_scope.dart";
import "../../models/relief_request.dart";
import "../../models/priority_tier.dart";
import "../../models/readiness_guide.dart";
import "../../models/triage.dart";
import "../../theme/app_theme.dart";
import "../../theme/tokens.dart";

class ProgressScreen extends StatefulWidget {
  final ValueListenable<int>? refreshListenable;
  const ProgressScreen({super.key, this.refreshListenable});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late Future<_ProgressData> _future;

  @override
  void initState() {
    super.initState();
    widget.refreshListenable?.addListener(_onRefreshSignal);
  }

  @override
  void didUpdateWidget(covariant ProgressScreen oldWidget) {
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
    _future = _load();
  }

  Future<_ProgressData> _load() async {
    final scope = AppScope.of(context);
    final results = await scope.triage.list();
    final requests = await scope.requests.list();
    final progress = await scope.guides.loadCompletions();
    final guides = scope.seed.guides();
    final scenarios = scope.seed.scenarios();
    return _ProgressData(results: results, requests: requests, completions: progress, guides: guides, scenarios: scenarios);
  }

  Future<void> _reload() async {
    final next = _load();
    setState(() {
      _future = next;
    });
    await next;
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Reset local progress?"),
        content: const Text("This clears saved requests, checklist progress, and triage attempts on this device. This cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Reset")),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final scope = AppScope.of(context);
    for (final key in const [
      "relief_requests_v1",
      "readiness_checklist_v1",
      "triage_sessions_v1",
      "seed_v1_done",
    ]) {
      await scope.storage.remove(key);
    }
    await scope.seed.ensureSeeded();
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_ProgressData>(
      future: _future,
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final d = snap.data!;
        final best = d.results.isEmpty ? 0 : d.results.map((e) => e.score).reduce((a, b) => a > b ? a : b);
        final latest = d.results.isEmpty ? 0 : d.results.first.score;
        final triaged = d.requests.where((r) => r.status != RequestStatus.newReport).length;
        final gapsResolved = d.requests.where((r) => r.missingInfoFields.isEmpty).length;
        final activeCritical = d.requests.where((r) => r.tier == PriorityTier.critical && r.status != RequestStatus.resolved).length;

        final brightness = Theme.of(context).brightness;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Expanded(child: Text("Progress & Results", style: Theme.of(context).textTheme.headlineSmall)),
                    TextButton.icon(onPressed: _reset, icon: const Icon(Icons.restart_alt_rounded), label: const Text("Reset")),
                  ]),
                  const SizedBox(height: AppSpacing.sm),
                  Text("Triage activity", style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Row(children: [
                    Expanded(child: _MetricCard(label: "Latest score", value: "$latest")),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _MetricCard(label: "Best score", value: "$best")),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _MetricCard(label: "Attempts", value: "${d.results.length}")),
                  ]),
                  const SizedBox(height: AppSpacing.md),
                  Text("Board metrics", style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Row(children: [
                    Expanded(child: _MetricCard(label: "Requests triaged", value: "$triaged")),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _MetricCard(label: "Gaps resolved", value: "$gapsResolved")),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _MetricCard(label: "Active critical", value: "$activeCritical", highlight: activeCritical > 0)),
                  ]),
                  const SizedBox(height: AppSpacing.md),
                  Text("Readiness checklist completion", style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  ...[GuideKind.prevention, GuideKind.readiness, GuideKind.appropriateAction].map((kind) {
                    final g = d.guides.where((x) => x.kind == kind).toList();
                    final total = g.fold<int>(0, (s, x) => s + x.items.length);
                    final done = g.fold<int>(0, (s, x) {
                      final ids = d.completions[x.id] ?? const <String>[];
                      return s + x.items.where((i) => ids.contains(i.id)).length;
                    });
                    final pct = total == 0 ? 0.0 : done / total;
                    final label = switch (kind) {
                      GuideKind.prevention => "Prevention",
                      GuideKind.readiness => "Readiness",
                      GuideKind.appropriateAction => "Appropriate action",
                    };
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [Expanded(child: Text(label)), Text("${(pct * 100).round()}% ($done/$total)")]),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(value: pct, minHeight: 8, borderRadius: BorderRadius.circular(8)),
                      ]),
                    );
                  }),
                  const SizedBox(height: AppSpacing.md),
                  Text("Attempt history", style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  if (d.results.isEmpty)
                    const Padding(padding: EdgeInsets.all(AppSpacing.md), child: Text("No attempts yet. Complete a triage scenario to see results."))
                  else
                    ...d.results.map((r) {
                      final scenario = d.scenarios.where((s) => s.id == r.scenarioId).firstOrNull;
                      final title = scenario?.title ?? r.scenarioId;
                      return Card(
                        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: ListTile(
                          leading: Icon(r.correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                              color: r.correct ? AppTheme.success(brightness) : Theme.of(context).colorScheme.error),
                          title: Text(title),
                          subtitle: Text("${r.at.toLocal()}".split(".").first),
                          trailing: Text("+${r.score}", style: Theme.of(context).textTheme.titleMedium),
                          onTap: () => _showAttemptDetail(context, r, scenario),
                        ),
                      );
                    }),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAttemptDetail(BuildContext context, ActivityResult r, TriageScenario? scenario) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("Past attempt", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Text("Scenario: ${scenario?.title ?? r.scenarioId}"),
          Text("Correct: ${r.correct ? "Yes" : "No"}"),
          Text("Score: ${r.score}"),
          Text("Time: ${r.at.toLocal()}".split(".").first),
          const SizedBox(height: AppSpacing.sm),
          Text("Feedback / rationale:", style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(r.note.isEmpty ? (scenario?.recommendedAction ?? "No note") : r.note),
          if (scenario != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text("Recommended action: ${scenario.recommendedAction}", style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: AppSpacing.md),
        ]),
      ),
    );
  }
}

class _ProgressData {
  final List<ActivityResult> results;
  final List<ReliefRequest> requests;
  final Map<String, List<String>> completions;
  final List<ReadinessGuide> guides;
  final List<TriageScenario> scenarios;
  const _ProgressData({required this.results, required this.requests, required this.completions, required this.guides, required this.scenarios});
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  const _MetricCard({required this.label, required this.value, this.highlight = false});
  @override
  Widget build(BuildContext context) {
    final color = highlight ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: AppRadius.card,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w800)),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ]),
    );
  }
}
