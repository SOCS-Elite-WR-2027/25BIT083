import "../models/relief_request.dart";
import "../models/readiness_guide.dart";
import "../models/triage.dart";
import "../models/prioritization_engine.dart";

/// Offline seed data for first-launch hydration.
class SeedData {
  static final DateTime _now = DateTime(2026, 12, 20, 9, 0);

  static List<ReliefRequest> reliefRequests() {
    final items = <ReliefRequest>[
      ReliefRequest(
        id: "rr-med-001",
        title: "Insulin needed for diabetic elder",
        category: "Medical",
        locationLabel: "Riverside Shelter, Block B",
        severity: 5,
        urgencyScore: 0,
        missingInfoFields: const ["accessStatus", "headcount"],
        verifiedInfoFields: const ["medicalNeed", "hazard"],
        status: RequestStatus.newReport,
        recommendedAction: "",
        createdAt: _now.subtract(const Duration(hours: 2)),
      ),
      ReliefRequest(
        id: "rr-wash-001",
        title: "No clean drinking water for 12 families",
        category: "Water & Sanitation",
        locationLabel: "North Ward Community Hall",
        severity: 4,
        urgencyScore: 0,
        missingInfoFields: const ["medicalNeed", "hazard"],
        verifiedInfoFields: const ["accessStatus", "headcount"],
        status: RequestStatus.inReview,
        recommendedAction: "",
        createdAt: _now.subtract(const Duration(hours: 5)),
      ),
      ReliefRequest(
        id: "rr-shel-001",
        title: "Roof collapsed after storm, family displaced",
        category: "Shelter",
        locationLabel: "Hilltop Lane, House 14",
        severity: 4,
        urgencyScore: 0,
        missingInfoFields: const ["headcount", "medicalNeed"],
        verifiedInfoFields: const ["accessStatus", "hazard"],
        status: RequestStatus.newReport,
        recommendedAction: "",
        createdAt: _now.subtract(const Duration(hours: 1)),
      ),
      ReliefRequest(
        id: "rr-pwr-001",
        title: "Power line down blocking road access",
        category: "Power/Access",
        locationLabel: "Market Road crossing",
        severity: 5,
        urgencyScore: 0,
        missingInfoFields: const ["headcount"],
        verifiedInfoFields: const ["accessStatus", "hazard", "medicalNeed"],
        status: RequestStatus.inReview,
        recommendedAction: "",
        createdAt: _now.subtract(const Duration(minutes: 45)),
      ),
      ReliefRequest(
        id: "rr-vuln-001",
        title: "Wheelchair user stranded on 2nd floor",
        category: "Vulnerable Group",
        locationLabel: "",
        severity: 5,
        urgencyScore: 0,
        missingInfoFields: const ["accessStatus", "hazard", "medicalNeed"],
        verifiedInfoFields: const ["headcount"],
        status: RequestStatus.newReport,
        recommendedAction: "",
        createdAt: _now.subtract(const Duration(minutes: 30)),
      ),
      ReliefRequest(
        id: "rr-med-002",
        title: "Minor cuts reported, first aid requested",
        category: "Medical",
        locationLabel: "East School Gym",
        severity: 2,
        urgencyScore: 0,
        missingInfoFields: const [],
        verifiedInfoFields: const ["accessStatus", "headcount", "medicalNeed", "hazard"],
        status: RequestStatus.ready,
        recommendedAction: "",
        createdAt: _now.subtract(const Duration(days: 1)),
      ),
    ];
    return items.map(PrioritizationEngine.applyTo).toList();
  }

  static List<ReadinessGuide> readinessGuides() => const [
    ReadinessGuide(
      id: "guide-prevent-1",
      title: "Flood prevention before rains",
      kind: GuideKind.prevention,
      summary: "Reduce flood damage with simple checks before heavy rain.",
      items: [
        ChecklistItem(id: "p1", label: "Clear drains, gutters, and nearby debris"),
        ChecklistItem(id: "p2", label: "Move valuables and chemicals above floor level"),
        ChecklistItem(id: "p3", label: "Prepare sandbags or barriers for low entry points"),
        ChecklistItem(id: "p4", label: "Store emergency contacts offline"),
      ],
    ),
    ReadinessGuide(
      id: "guide-ready-1",
      title: "Household emergency readiness kit",
      kind: GuideKind.readiness,
      summary: "Pack essentials so you can act quickly and safely.",
      items: [
        ChecklistItem(id: "r1", label: "Water (3-day supply) and non-perishable food"),
        ChecklistItem(id: "r2", label: "First-aid kit and personal medications"),
        ChecklistItem(id: "r3", label: "Flashlight, batteries, and power bank"),
        ChecklistItem(id: "r4", label: "Copies of IDs and important documents"),
        ChecklistItem(id: "r5", label: "Whistle, mask, and basic hygiene items"),
      ],
    ),
    ReadinessGuide(
      id: "guide-action-1",
      title: "Safe action when reporting a hazard",
      kind: GuideKind.appropriateAction,
      summary: "Share accurate information without putting yourself at risk.",
      items: [
        ChecklistItem(id: "a1", label: "Move yourself to a safe location first"),
        ChecklistItem(id: "a2", label: "Call local emergency services for life-threatening danger"),
        ChecklistItem(id: "a3", label: "Report exact location, headcount, and access status"),
        ChecklistItem(id: "a4", label: "Note medical needs and visible hazards (fire/gas/flood)"),
        ChecklistItem(id: "a5", label: "Do not enter unsafe structures or floodwater"),
      ],
    ),
    ReadinessGuide(
      id: "guide-ready-2",
      title: "Support vulnerable neighbors",
      kind: GuideKind.readiness,
      summary: "Plan ahead for children, elders, and people with disabilities.",
      items: [
        ChecklistItem(id: "v1", label: "List neighbors who may need help evacuating"),
        ChecklistItem(id: "v2", label: "Keep mobility aids and assistive devices reachable"),
        ChecklistItem(id: "v3", label: "Prepare backup medication and care instructions"),
        ChecklistItem(id: "v4", label: "Agree on a check-in contact and meeting point"),
      ],
    ),
    ReadinessGuide(
      id: "playbook-verify-before-dispatch",
      title: "Verify before dispatch",
      kind: GuideKind.appropriateAction,
      summary: "Close information gaps before sending responders into uncertain conditions.",
      items: [
        ChecklistItem(id: "vb1", label: "Confirm exact location and landmark"),
        ChecklistItem(id: "vb2", label: "Verify headcount and vulnerable persons"),
        ChecklistItem(id: "vb3", label: "Ask about medical needs and injuries"),
        ChecklistItem(id: "vb4", label: "Confirm access route is safe/passable"),
        ChecklistItem(id: "vb5", label: "Record who verified the information"),
      ],
    ),
    ReadinessGuide(
      id: "playbook-high-risk-hazard-screening",
      title: "High-risk hazard screening",
      kind: GuideKind.prevention,
      summary: "Screen for hazards that make dispatch unsafe or change response priority.",
      items: [
        ChecklistItem(id: "hz1", label: "Check for fire, smoke, or gas smell"),
        ChecklistItem(id: "hz2", label: "Check for floodwater, current, or contamination"),
        ChecklistItem(id: "hz3", label: "Check for structural collapse or unstable debris"),
        ChecklistItem(id: "hz4", label: "Check for downed power lines or electrical risk"),
        ChecklistItem(id: "hz5", label: "Flag unknown hazards as caution - do not assume safe"),
      ],
    ),
    ReadinessGuide(
      id: "playbook-communication-fallback",
      title: "Communication fallback checklist",
      kind: GuideKind.readiness,
      summary: "Keep coordination moving when information is delayed or channels fail.",
      items: [
        ChecklistItem(id: "cf1", label: "Use a pre-agreed check-in contact and time"),
        ChecklistItem(id: "cf2", label: "Send location + headcount in one short message"),
        ChecklistItem(id: "cf3", label: "Switch channel (SMS/call/radio/in-person) if no response"),
        ChecklistItem(id: "cf4", label: "Log last-known status and timestamp"),
        ChecklistItem(id: "cf5", label: "Escalate when critical info remains missing"),
      ],
    ),
  ];

  static List<TriageScenario> triageScenarios() => const [
    TriageScenario(
      id: "scn-1",
      title: "Flooded street report",
      situation:
          "A caller reports water rising on a street. They mention two families but are unsure if anyone is injured and do not know if the road is passable.",
      choices: [
        TriageChoice(
          id: "c1",
          label: "Dispatch immediately without asking more questions",
          isAppropriate: false,
          feedback:
              "Unsafe assumption: missing access/medical/headcount info can send responders into danger or to the wrong need.",
        ),
        TriageChoice(
          id: "c2",
          label: "Confirm location, headcount, medical need, and access status, then prioritize",
          isAppropriate: true,
          feedback:
              "Appropriate: verifies critical fields before dispatch and reduces information-gap risk.",
        ),
        TriageChoice(
          id: "c3",
          label: "Mark as low priority because no injuries were mentioned",
          isAppropriate: false,
          feedback:
              "Unsafe assumption: 'not mentioned' is not 'none'. Medical need is unknown and must be checked.",
        ),
      ],
      recommendedAction: "Collect missing critical info (medical need, access status confirmation) before dispatch.",
    ),
    TriageScenario(
      id: "scn-2",
      title: "Power line down",
      situation:
          "A power line is down near a market. People are nearby. The caller confirms location and hazard but does not know if anyone is hurt or how many people are present.",
      choices: [
        TriageChoice(
          id: "c1",
          label: "Tell people to move the line so traffic can pass",
          isAppropriate: false,
          feedback:
              "Unsafe: live electrical hazards can kill. Never instruct untrained people to handle lines.",
        ),
        TriageChoice(
          id: "c2",
          label: "Treat as high hazard, keep people clear, confirm headcount/medical need, escalate to utility/emergency services",
          isAppropriate: true,
          feedback:
              "Appropriate: prioritizes life safety, preserves verified hazard info, and closes info gaps.",
        ),
        TriageChoice(
          id: "c3",
          label: "Wait for another report before acting",
          isAppropriate: false,
          feedback:
              "Unsafe delay: confirmed hazard with unknown medical impact should be escalated promptly.",
        ),
      ],
      recommendedAction: "Keep area clear and escalate immediately while collecting headcount and medical need.",
    ),
    TriageScenario(
      id: "scn-3",
      title: "Stranded vulnerable person",
      situation:
          "A wheelchair user is reported stranded on an upper floor during smoke smell. Exact location is unclear and access route is unknown.",
      choices: [
        TriageChoice(
          id: "c1",
          label: "Assume they can self-evacuate because no fire is confirmed",
          isAppropriate: false,
          feedback:
              "Unsafe assumption: smoke indicates hazard risk; mobility limits and unknown access increase urgency.",
        ),
        TriageChoice(
          id: "c2",
          label: "Get precise location/access status, flag hazard and medical need unknown, dispatch rescue support",
          isAppropriate: true,
          feedback:
              "Appropriate: treats unknown hazard/access as caution flags and prioritizes vulnerable-person rescue.",
        ),
        TriageChoice(
          id: "c3",
          label: "Collect only name and callback number",
          isAppropriate: false,
          feedback:
              "Insufficient: responders need precise location, access status, and hazard/medical info to act safely.",
        ),
      ],
      recommendedAction: "Confirm exact location and access path now; dispatch rescue with hazard caution.",
    ),
  ];
}
