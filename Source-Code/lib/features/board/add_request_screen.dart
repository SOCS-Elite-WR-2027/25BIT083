import "package:material_ui/material_ui.dart";
import "../../app_scope.dart";
import "../../models/relief_request.dart";
import "../../models/priority_tier.dart";
import "../../models/prioritization_engine.dart";
import "../../theme/tokens.dart";
import "../../theme/urgency_tokens.dart";
import "../../theme/widgets/urgency_badge.dart";

class AddRequestScreen extends StatefulWidget {
  const AddRequestScreen({super.key});

  @override
  State<AddRequestScreen> createState() => _AddRequestScreenState();
}

class _AddRequestScreenState extends State<AddRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _location = TextEditingController();
  final _notes = TextEditingController();
  String _category = "Medical";
  int _severity = 3;

  // explicit checkboxes: checked = UNKNOWN / unverified (gap)
  bool _accessUnknown = true;
  bool _headcountUnknown = true;
  bool _medicalUnknown = true;
  bool _hazardUnknown = true;

  static const _categories = [
    "Medical",
    "Water & Sanitation",
    "Shelter",
    "Power/Access",
    "Vulnerable Group",
    "Food",
    "Other",
  ];

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  List<String> get _missing {
    final m = <String>[];
    if (_accessUnknown) m.add("accessStatus");
    if (_headcountUnknown) m.add("headcount");
    if (_medicalUnknown) m.add("medicalNeed");
    if (_hazardUnknown) m.add("hazard");
    return m;
  }

  List<String> get _verified {
    final v = <String>[];
    if (!_accessUnknown) v.add("accessStatus");
    if (!_headcountUnknown) v.add("headcount");
    if (!_medicalUnknown) v.add("medicalNeed");
    if (!_hazardUnknown) v.add("hazard");
    return v;
  }

  UrgencyLevel _levelFor(PriorityTier tier) => switch (tier) {
        PriorityTier.critical => UrgencyLevel.critical,
        PriorityTier.high => UrgencyLevel.high,
        PriorityTier.moderate => UrgencyLevel.moderate,
        PriorityTier.monitor => UrgencyLevel.infoGap,
      };

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final req = ReliefRequest(
      id: "rr-${now.millisecondsSinceEpoch}",
      title: _title.text.trim(),
      category: _category,
      locationLabel: _location.text.trim(),
      severity: _severity,
      urgencyScore: 0,
      missingInfoFields: _missing,
      verifiedInfoFields: _verified,
      status: RequestStatus.newReport,
      recommendedAction: "",
      createdAt: now,
    );
    final scored = PrioritizationEngine.applyTo(req);
    final verified = List<String>.from(scored.verifiedInfoFields);
    final note = _notes.text.trim();
    if (note.isNotEmpty) verified.add("note:${now.millisecondsSinceEpoch}:$note");
    final finalReq = scored.copyWith(verifiedInfoFields: verified);
    await AppScope.of(context).requests.upsert(finalReq);
    if (mounted) Navigator.of(context).pop(finalReq);
  }

  @override
  Widget build(BuildContext context) {
    final preview = PrioritizationEngine.evaluate(
      severity: _severity,
      missingInfoFields: _missing,
      verifiedInfoFields: _verified,
      locationLabel: _location.text.trim(),
    );
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text("Add relief request")),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: "Title *", hintText: "Short description of need"),
                validator: (v) => (v == null || v.trim().isEmpty) ? "Title is required" : null,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: "Category"),
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _location,
                decoration: const InputDecoration(labelText: "Location (known detail)", hintText: "Area / shelter / landmark"),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.md),
              Text("Severity: $_severity / 5", style: Theme.of(context).textTheme.titleSmall),
              Slider(
                value: _severity.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: "$_severity",
                onChanged: (v) => setState(() => _severity = v.round()),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _notes,
                decoration: const InputDecoration(labelText: "Known details / notes", hintText: "What is confirmed so far?"),
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text("Unknown / unverified fields (check if not confirmed)", style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text("Marking fields unknown raises caution so decisions stay safe.",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _accessUnknown,
                title: const Text("Access status unknown"),
                subtitle: const Text("Route/entry not confirmed"),
                onChanged: (v) => setState(() => _accessUnknown = v ?? true),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _headcountUnknown,
                title: const Text("Headcount unknown"),
                subtitle: const Text("People affected not confirmed"),
                onChanged: (v) => setState(() => _headcountUnknown = v ?? true),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _medicalUnknown,
                title: const Text("Medical need unknown"),
                subtitle: const Text("Injuries/urgent care not confirmed"),
                onChanged: (v) => setState(() => _medicalUnknown = v ?? true),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _hazardUnknown,
                title: const Text("Hazard unknown"),
                subtitle: const Text("Fire/flood/gas/structural risk not confirmed"),
                onChanged: (v) => setState(() => _hazardUnknown = v ?? true),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text("Live priority preview", style: Theme.of(context).textTheme.titleMedium),
                      const Spacer(),
                      UrgencyBadge(level: _levelFor(preview.tier)),
                    ]),
                    const SizedBox(height: AppSpacing.sm),
                    Text("Urgency score: ${preview.urgencyScore} / 100", style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text("Tier: ${preview.tier.label}", style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: AppSpacing.sm),
                    if (preview.cautionFlags.isEmpty)
                      Text("No information-gap cautions.", style: Theme.of(context).textTheme.bodySmall)
                    else ...[
                      Text("Information-gap warnings:", style: Theme.of(context).textTheme.labelLarge?.copyWith(color: scheme.error)),
                      const SizedBox(height: AppSpacing.xs),
                      for (final f in preview.cautionFlags)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Icon(Icons.warning_amber_rounded, size: 16, color: scheme.error),
                            const SizedBox(width: 6),
                            Expanded(child: Text(f, style: Theme.of(context).textTheme.bodySmall)),
                          ]),
                        ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Text("Recommended: ${preview.recommendedAction}", style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_rounded), label: const Text("Save request")),
            ],
          ),
        ),
      ),
    );
  }
}
