import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "../../app_scope.dart";
import "../../models/triage.dart";
import "../../theme/app_theme.dart";
import "../../theme/tokens.dart";

class ActivityScreen extends StatefulWidget {
  final ValueListenable<int>? refreshListenable;
  const ActivityScreen({super.key, this.refreshListenable});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  late Future<List<ActivityResult>> _historyFuture;
  String _scenarioId = "scn-1";
  bool _started = false;
  bool _finished = false;
  int _step = 0;
  int _score = 0;
  int _safetyPoints = 0;
  int _gapPoints = 0;
  final Map<String, String> _answers = {}; // scenarioId -> choiceId
  final List<_Attempt> _attempts = [];

  @override
  void initState() {
    super.initState();
    widget.refreshListenable?.addListener(_onRefreshSignal);
  }

  @override
  void didUpdateWidget(covariant ActivityScreen oldWidget) {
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
    if (mounted && !_started) _reloadHistory();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _historyFuture = AppScope.of(context).triage.list();
  }

  Future<void> _reloadHistory() async {
    setState(() {
      _historyFuture = AppScope.of(context).triage.list();
    });
    await _historyFuture;
  }

  void _start(List<TriageScenario> scenarios) {
    final idx = scenarios.indexWhere((s) => s.id == _scenarioId);
    setState(() {
      _started = true;
      _finished = false;
      _step = idx < 0 ? 0 : idx;
      _score = 0;
      _safetyPoints = 0;
      _gapPoints = 0;
      _answers.clear();
      _attempts.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final scenarios = scope.seed.scenarios();
    return FutureBuilder<List<ActivityResult>>(
      future: _historyFuture,
      builder: (context, snap) {
        final history = snap.data ?? const <ActivityResult>[];
        if (_started && _finished) {
          return _SummaryView(
            scenarios: scenarios,
            attempts: _attempts,
            score: _score,
            safetyPoints: _safetyPoints,
            gapPoints: _gapPoints,
            onDone: () {
              setState(() {
                _started = false;
                _finished = false;
              });
              _reloadHistory();
            },
          );
        }
        if (_started) {
          return _ScenarioFlow(
            scenarios: scenarios,
            step: _step,
            score: _score,
            safetyPoints: _safetyPoints,
            gapPoints: _gapPoints,
            onChoose: (scenario, choice) async {
              if (_answers.containsKey(scenario.id)) return;
              final correct = choice.isAppropriate;
              final gained = correct ? 10 : 0;
              final safety = correct ? 5 : 0;
              final gap = correct ? 5 : 0;
              final result = ActivityResult(
                scenarioId: scenario.id,
                choiceId: choice.id,
                correct: correct,
                score: gained,
                at: DateTime.now(),
                note: choice.feedback,
              );
              await scope.triage.add(result); // auto-save each attempt
              setState(() {
                _answers[scenario.id] = choice.id;
                _score += gained;
                _safetyPoints += safety;
                _gapPoints += gap;
                _attempts.add(_Attempt(scenario: scenario, choice: choice));
              });
            },
            onNext: () {
              if (_step < scenarios.length - 1) {
                setState(() => _step += 1);
              } else {
                setState(() => _finished = true);
              }
            },
            onExit: () {
              setState(() {
                _started = false;
                _finished = false;
              });
              _reloadHistory();
            },
            selectedChoiceId: _answers[scenarios[_step].id],
          );
        }

        final attempts = history.length;
        final totalScore = history.fold<int>(0, (s, r) => s + r.score);
        final correct = history.where((r) => r.correct).length;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text("Relief Triage Activity", style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    "Practice prioritizing relief requests with incomplete information. Identify the most important gap to clarify first, then choose the safest next action.",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text("Past attempt summary", style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.sm),
                        Row(children: [
                          _Stat(label: "Attempts", value: "$attempts"),
                          const SizedBox(width: AppSpacing.md),
                          _Stat(label: "Correct", value: "$correct"),
                          const SizedBox(width: AppSpacing.md),
                          _Stat(label: "Total score", value: "$totalScore"),
                        ]),
                      ]),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text("Choose a scenario", style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  DropdownButtonFormField<String>(
                    initialValue: _scenarioId,
                    decoration: const InputDecoration(labelText: "Scenario / difficulty focus"),
                    items: [
                      for (final s in scenarios)
                        DropdownMenuItem(value: s.id, child: Text(s.title)),
                    ],
                    onChanged: (v) => setState(() => _scenarioId = v ?? _scenarioId),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...scenarios.map((s) => Card(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ListTile(
                          leading: Icon(Icons.fact_check_outlined, color: Theme.of(context).colorScheme.primary),
                          title: Text(s.title),
                          subtitle: Text(s.situation, maxLines: 2, overflow: TextOverflow.ellipsis),
                          trailing: _scenarioId == s.id ? const Icon(Icons.check_circle_rounded) : null,
                          onTap: () => setState(() => _scenarioId = s.id),
                        ),
                      )),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    onPressed: () => _start(scenarios),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text("Start triage exercise"),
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

class _Attempt {
  final TriageScenario scenario;
  final TriageChoice choice;
  const _Attempt({required this.scenario, required this.choice});
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: AppRadius.card,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ]),
      ),
    );
  }
}

class _ScenarioFlow extends StatelessWidget {
  final List<TriageScenario> scenarios;
  final int step;
  final int score;
  final int safetyPoints;
  final int gapPoints;
  final String? selectedChoiceId;
  final Future<void> Function(TriageScenario scenario, TriageChoice choice) onChoose;
  final VoidCallback onNext;
  final VoidCallback onExit;
  const _ScenarioFlow({
    required this.scenarios,
    required this.step,
    required this.score,
    required this.safetyPoints,
    required this.gapPoints,
    required this.selectedChoiceId,
    required this.onChoose,
    required this.onNext,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final s = scenarios[step];
    final scheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final max = scenarios.length * 10;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Text("Scenario ${step + 1}/${scenarios.length}", style: Theme.of(context).textTheme.labelLarge),
                const Spacer(),
                Text("Score: $score/$max", style: Theme.of(context).textTheme.labelLarge),
                IconButton(onPressed: onExit, icon: const Icon(Icons.close)),
              ]),
              LinearProgressIndicator(value: (step + 1) / scenarios.length, minHeight: 8, borderRadius: BorderRadius.circular(8)),
              const SizedBox(height: AppSpacing.xs),
              Row(children: [
                _MiniMetric(label: "Safety", value: "$safetyPoints"),
                const SizedBox(width: AppSpacing.sm),
                _MiniMetric(label: "Gap detection", value: "$gapPoints"),
              ]),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.sm),
                    Text("Incoming relief card (partial/ambiguous)", style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: AppSpacing.xs),
                    Text(s.situation, style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: AppSpacing.sm),
                    const Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: [
                      _Pill(label: "Info may be missing"),
                      _Pill(label: "Verify before dispatch"),
                    ]),
                  ]),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text("Which action is safest and which gap must be clarified first?",
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              for (final c in s.choices)
                Card(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  color: selectedChoiceId == c.id
                      ? (c.isAppropriate ? AppTheme.successContainer(brightness) : scheme.errorContainer)
                      : null,
                  child: InkWell(
                    onTap: selectedChoiceId != null ? null : () => onChoose(s, c),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c.label, style: Theme.of(context).textTheme.bodyLarge),
                        if (selectedChoiceId != null && (selectedChoiceId == c.id || c.isAppropriate)) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Icon(c.isAppropriate ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                size: 18, color: c.isAppropriate ? AppTheme.success(brightness) : scheme.error),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(child: Text(c.feedback, style: Theme.of(context).textTheme.bodySmall)),
                          ]),
                        ],
                      ]),
                    ),
                  ),
                ),
              if (selectedChoiceId != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Card(
                  color: scheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text("Recommended action: ${s.recommendedAction}",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSecondaryContainer)),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: onNext,
                  child: Text(step < scenarios.length - 1 ? "Next scenario" : "See results"),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _SummaryView extends StatelessWidget {
  final List<TriageScenario> scenarios;
  final List<_Attempt> attempts;
  final int score;
  final int safetyPoints;
  final int gapPoints;
  final VoidCallback onDone;
  const _SummaryView({required this.scenarios, required this.attempts, required this.score, required this.safetyPoints, required this.gapPoints, required this.onDone});

  String _guideFor(TriageScenario s) {
    final t = (s.title + s.situation).toLowerCase();
    if (t.contains("power") || t.contains("hazard")) return "High-risk hazard screening";
    if (t.contains("location") || t.contains("stranded")) return "Communication fallback checklist";
    return "Verify before dispatch";
  }

  @override
  Widget build(BuildContext context) {
    final max = scenarios.length * 10;
    final pct = max == 0 ? 0 : ((score / max) * 100).round();
    final brightness = Theme.of(context).brightness;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text("Triage results", style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.xs),
              Text("Decision accuracy, safety awareness, and information-gap detection.", style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text("Overall score: $score / $max ($pct%)", style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: AppSpacing.sm),
                    _ScoreRow(label: "Decision accuracy", value: score, max: max),
                    _ScoreRow(label: "Safety awareness", value: safetyPoints, max: max ~/ 2),
                    _ScoreRow(label: "Gap detection", value: gapPoints, max: max ~/ 2),
                  ]),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text("Recommended triage order (safest first)", style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              ...scenarios.asMap().entries.map((e) => ListTile(
                    leading: CircleAvatar(child: Text("${e.key + 1}")),
                    title: Text(e.value.title),
                    subtitle: Text(e.value.recommendedAction),
                  )),
              const SizedBox(height: AppSpacing.md),
              Text("Decision feedback & rationale", style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              ...attempts.map((a) => Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Icon(a.choice.isAppropriate ? Icons.check_circle_rounded : Icons.error_rounded,
                              color: a.choice.isAppropriate ? AppTheme.success(brightness) : Theme.of(context).colorScheme.error),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(child: Text(a.scenario.title, style: Theme.of(context).textTheme.titleSmall)),
                        ]),
                        const SizedBox(height: AppSpacing.xs),
                        Text("Your choice: ${a.choice.label}", style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: AppSpacing.xs),
                        Text(a.choice.feedback, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: AppSpacing.xs),
                        Text("Why missing details mattered: ${a.scenario.recommendedAction}",
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: AppSpacing.xs),
                        Text("Readiness guide to review: ${_guideFor(a.scenario)}",
                            style: Theme.of(context).textTheme.labelMedium),
                      ]),
                    ),
                  )),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(onPressed: onDone, icon: const Icon(Icons.check_rounded), label: const Text("Done")),
            ]),
          ),
        ),
      ],
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String label;
  final int value;
  final int max;
  const _ScoreRow({required this.label, required this.value, required this.max});
  @override
  Widget build(BuildContext context) {
    final v = max == 0 ? 0.0 : value / max;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: Text(label)), Text("$value/$max")]),
        const SizedBox(height: 4),
        LinearProgressIndicator(value: v.clamp(0.0, 1.0), minHeight: 8, borderRadius: BorderRadius.circular(8)),
      ]),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  const _MiniMetric({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Chip(label: Text("$label: $value"));
  }
}

class _Pill extends StatelessWidget {
  final String label;
  const _Pill({required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}
