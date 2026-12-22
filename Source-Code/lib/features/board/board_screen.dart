import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "../../app_scope.dart";
import "../../models/relief_request.dart";
import "../../models/priority_tier.dart";
import "../../theme/app_theme.dart";
import "../../theme/tokens.dart";
import "widgets/request_card.dart";
import "request_detail_sheet.dart";
import "add_request_screen.dart";

class BoardScreen extends StatefulWidget {
  final ValueListenable<int>? refreshListenable;
  const BoardScreen({super.key, this.refreshListenable});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  late Future<List<ReliefRequest>> _future;
  String _query = "";
  String _category = "All";
  bool _gapsOnly = false;

  @override
  void initState() {
    super.initState();
    widget.refreshListenable?.addListener(_onRefreshSignal);
  }

  @override
  void didUpdateWidget(covariant BoardScreen oldWidget) {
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
    _future = AppScope.of(context).requests.list();
  }

  Future<void> _reload() async {
    setState(() {
      _future = AppScope.of(context).requests.list();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ReliefRequest>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = snap.data ?? const <ReliefRequest>[];
        final categories = ["All", ...{for (final r in all) r.category}];
        final filtered = _applyFilters(all);
        final critical = all.where((r) => r.tier == PriorityTier.critical).length;
        final gaps = all.where((r) => r.hasInfoGaps).length;
        final ready = all.where((r) => r.status == RequestStatus.ready).length;

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final created = await Navigator.of(context).push<ReliefRequest>(
                MaterialPageRoute(builder: (_) => const AddRequestScreen()),
              );
              if (created != null) await _reload();
            },
            icon: const Icon(Icons.add),
            label: const Text("Add request"),
          ),
          body: RefreshIndicator(
            onRefresh: _reload,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth > 900;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 96),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1100),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text("Relief Prioritization Board", style: Theme.of(context).textTheme.headlineSmall),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            "Sort by urgency, surface information gaps, and act safely.",
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _SummaryRow(critical: critical, gaps: gaps, ready: ready, wide: wide),
                          const SizedBox(height: AppSpacing.md),
                          TextField(
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.search),
                              hintText: "Search title, location, category...",
                              labelText: "Search requests",
                            ),
                            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Semantics(
                            label: "Category filters",
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final c in categories)
                                    Padding(
                                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                                      child: ChoiceChip(
                                        label: Text(c),
                                        selected: _category == c,
                                        onSelected: (_) => setState(() => _category = c),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          FilterChip(
                            avatar: const Icon(Icons.report_gmailerrorred_rounded, size: 18),
                            label: const Text("Information gaps only"),
                            selected: _gapsOnly,
                            onSelected: (v) => setState(() => _gapsOnly = v),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          if (filtered.isEmpty)
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Center(
                                  child: Text(
                                    all.isEmpty
                                        ? "No relief requests yet. Add one to begin triage."
                                        : "No requests match these filters. Clear search or filters to see all requests.",
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                              ),
                            )
                          else
                            ..._buildGrouped(filtered),
                        ]),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  List<ReliefRequest> _applyFilters(List<ReliefRequest> all) {
    final list = all.where((r) {
      final q = _query.isEmpty ||
          r.title.toLowerCase().contains(_query) ||
          r.locationLabel.toLowerCase().contains(_query) ||
          r.category.toLowerCase().contains(_query);
      final cat = _category == "All" || r.category == _category;
      final gap = !_gapsOnly || r.hasInfoGaps;
      return q && cat && gap;
    }).toList();
    list.sort((a, b) {
      final tierCmp = _tierRank(a.tier).compareTo(_tierRank(b.tier));
      if (tierCmp != 0) return tierCmp;
      return b.urgencyScore.compareTo(a.urgencyScore);
    });
    return list;
  }

  int _tierRank(PriorityTier t) => switch (t) {
        PriorityTier.critical => 0,
        PriorityTier.high => 1,
        PriorityTier.moderate => 2,
        PriorityTier.monitor => 3,
      };

  List<Widget> _buildGrouped(List<ReliefRequest> items) {
    final groups = <PriorityTier, List<ReliefRequest>>{};
    for (final r in items) {
      groups.putIfAbsent(r.tier, () => []).add(r);
    }
    final order = [PriorityTier.critical, PriorityTier.high, PriorityTier.moderate, PriorityTier.monitor];
    final widgets = <Widget>[];
    for (final tier in order) {
      final bucket = groups[tier];
      if (bucket == null || bucket.isEmpty) continue;
      widgets.add(Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs, top: AppSpacing.xs),
        child: Text(tier.label.toUpperCase(), style: Theme.of(context).textTheme.labelLarge),
      ));
      for (final r in bucket) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: RequestCard(
            request: r,
            onTap: () async {
              final updated = await showModalBottomSheet<ReliefRequest>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => RequestDetailSheet(request: r),
              );
              if (updated != null) {
                await _reload();
              }
            },
          ),
        ));
      }
    }
    return widgets;
  }
}

class _SummaryRow extends StatelessWidget {
  final int critical;
  final int gaps;
  final int ready;
  final bool wide;
  const _SummaryRow({required this.critical, required this.gaps, required this.ready, required this.wide});

  @override
  Widget build(BuildContext context) {
    final readyColor = AppTheme.success(Theme.of(context).brightness);
    final cards = [
      _SummaryCard(label: "Critical", value: "$critical", color: Theme.of(context).colorScheme.error),
      _SummaryCard(label: "Info gaps", value: "$gaps", color: Theme.of(context).colorScheme.tertiary),
      _SummaryCard(label: "Ready", value: "$ready", color: readyColor),
    ];
    if (wide) {
      return Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final c in cards) SizedBox(width: 220, child: c),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: cards[0]),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: cards[1]),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: cards[2]),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SummaryCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: "$label: $value",
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: AppRadius.card,
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ]),
      ),
    );
  }
}
