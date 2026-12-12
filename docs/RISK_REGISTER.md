# Risk register

| ID | Risk | Likelihood / impact | Mitigation and trigger | Owner/status |
|---|---|---|---|---|
| R-01 | No redistribution rights for Shinchan IP/reference images | High / release blocker | Treat as private prototype; obtain written rights before public distribution/monetization; legal review | Owner; open |
| R-02 | Character art availability/consistency and large frame workload | High / schedule blocker | External artist/style frame, staged gates, revision allowance; no mass campaign before slice | Owner/art lead; blocked |
| R-03 | Scale/perspective decisions conflict with references | High / visual blocker | Review lineup before lock; ratios remain provisional | Owner; open |
| R-04 | Importer accepts malformed atlas/manifest edge cases | Medium / high | Harden overlap/alpha/hash/required clips/atomic output; fuzz/schema tests | Engineering; planned |
| R-05 | Godot addon minor-version drift | High / medium | Pin commits, test clean project on 4.6.3 and Windows export, adapters/fallback | Engineering; open |
| R-06 | GDExtension platform/export matrix burden (LimboAI/Rapier) | Medium / high | Prefer native GDScript or build proven Windows package; only add evidence-based need | Engineering; open |
| R-07 | Indian cultural/architectural inaccuracies | Medium / high | Research from licensed sources and qualified review for each region | Art/narrative; open |
| R-08 | Inaccurate India map/current boundary issues | Medium / high | Chapter list; verified authoritative dataset and applicable rules/legal review before map | Product; open |
| R-09 | Campaign/villain roster invents canon | Medium / high | Verify primary sources and exact film appearances; defer unverified villain | Narrative; open |
| R-10 | Save corruption or schema evolution loses progress | Medium / high | Stable IDs, version migration, atomic temp+backup, corruption recovery tests | Engineering; planned |
| R-11 | Feature scope and 12–18h / 30-boss ambition exceeds capacity | High / schedule | Prove 20–30m slice; chapter content estimates and owner go/no-go before expansion | Producer; open |
| R-12 | AI/navigation causes softlocks or excess CPU | Medium / medium | bounded cadence, stuck recovery, test maze, profile representative population | Engineering; planned |
| R-13 | Weather/shader stack conflicts with hand-painted art/performance | Medium / medium | effects optional, per-technique art review and low FX tier | Art/engineering; planned |
| R-14 | No manual feel or minimum-device evidence | High / high | sustained input playtest and named minimum hardware before completion claims | QA; open |
| R-15 | External asset licenses mix code and noncommercial art | Medium / release blocker | file-level attribution/asset audit; avoid NC assets if any commercial path is possible | Producer/legal; open |
| R-16 | Documentation status drifts from actual code | Medium / medium | update task registry/progress with each verified change; periodic audit | Producer; open |

No third-party dependency is authorized for installation by this plan. Rights and open-source licensing are separate gates.
