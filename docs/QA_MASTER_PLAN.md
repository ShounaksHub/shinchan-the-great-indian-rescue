# QA master plan

Initial planning baseline evidence is listed in `docs/testing.md`; at that point it recorded 79 engine + 9 importer + 2 Python inventory checks. The later controlled implementation run is recorded below the baseline table in `docs/testing.md`: 86 engine + 24 importer + 2 reference tests, with rendered synthetic keyboard/gamepad smoke. Neither result claims production art review, physical-controller QA or chapter acceptance.

## Test layers

1. Static/resource validation: project opens on pinned engine, no parse/import warnings, manifests/IDs/hashes/approval states valid.
2. Unit: pure movement math, facing, attack phases, perception filters, quest transition, save migration and settings.
3. Scene integration: collider masks, animation events/hit windows, navigation, companion recovery, dialogue commands, event-to-quest/save.
4. Regression: keep original 79 assertions and two reference tests; add focused test suites without weakening assertions. If GUT selected, supplement SceneTree harness and pin compatible version.
5. Rendered: real Godot window captures idle/walk/run at gameplay scale, movement+camera, alpha over light/dark, attacks/telegraphs, weather tiers and UI at 720/1080; compare only owner-approved revisions.
6. Manual: held movement traversal, controller, dialogue skip, pause/focus, boss readability, reduced motion, accessibility, crash/reload and long session.
7. End-to-end: full slice then campaign playthrough, checkpoints, repeated mission events, branch outcomes and saves.
8. Build: clean Windows export, launch on target machine, offline behavior, install/update/uninstall and license/rights notices.

## Defect workflow and evidence

Task must state environment, reproducible steps, expected/actual, severity and asset/revision. Fix scoped defect, add regression, rerun nearest suite plus full existing checks. Rendered feature requires screenshot/video plus engine logs; a screenshot alone does not prove interaction. Keep recordings/screenshots in evidence or indexed report with date, resolution and build. P0 crash/data loss blocks; P1 critical gate blocks; P2 quality issue; P3 polish. No gate passes with open P0/P1.

## Current QA gaps

No sustained physical/manual movement review, no production character visual gate, no walkable scene, gameplay combat/AI/save/campaign tests, performance profile, export, accessibility review or rights clearance. Maintain those as explicit not-started/open items.
