# Known issues — 2026-12-13

| ID | Severity | Status | Issue / next action |
|---|---|---|---|
| ART-001 | P1 phase blocker | Resolved | Supplied ZIP verifies all nine images by archive parity, decoder, dimensions, hash and visual inspection. |
| ART-002 | P1 phase blocker | Open | No clean turnarounds or animation frames; references are white-matted/composite stills. No character runtime sprites or animations produced. Requires high-quality redraw, cleanup and review. |
| ENV-002 | P1 phase blocker | Open | A static unapproved Kolkata concept plate and a separate labeled engineering route exist. The route uses simple geometry and test fixtures; authored environment art, cultural review, production occlusion and owner acceptance remain blocked. |
| ENV-001 | P1 verification blocker | Resolved | Engine download resumed, checksum verified; fresh import and engine checks pass with approved AppData access. |
| QA-001 | P2 gate blocker | Open | Rendered automated smoke sustains keyboard input across the engineering route and enters the shop; human feel/jitter review and physical gamepad traversal remain unverified. Desktop pause/resume/exit and 720p/1080p rendered UI are covered by the smoke. |
| PREVIEW-001 | P3 | Resolved | Resolution test initially changed window size without changing logical viewport; updated test to change both and regenerated final screenshots without letterbox. |
| TUNE-001 | P2 | Open | Frame sizes, pivots, speed and acceleration are engineering proposals; tune with approved art and playtest. |
| INPUT-001 | P1 | Resolved | Physical-only bindings rejected Windows-injected logical keys with unrelated scan codes. Logical defaults and raw-event regressions pass; Escape retested in real window. |
| CAM-001 | P3 | Resolved | Camera emitted initialization override warning. Set physics callback before enabling smoothing; final stderr empty. |
| HARNESS-001 | P2 | Resolved | PowerShell lost process exit code without retained handle; fixed and verified with negative probe. Corner escape test now allows documented reversal time while retaining clearance requirements. |

Not defects disguised as completed features: production Kolkata scenery, companions, combat, dialogue, save/load, sound, story progression, remapping and exports are unimplemented future scope. Current main scene explicitly identifies itself as an engineering test scene. No runtime character likeness or production visual quality is claimed. Rights and geography review remain future release gates in brain.md.
