# Next task after verified implementation

**Critical-path tasks (parallel tracks):** Track A P01-ART-001 — external character model sheets and owner-reviewed scale lineup; Track B P04-SHIRO-ENG-001 — native companion intelligence after the tested P05 engineering gate.

**P05 engineering gate tested (2026-12-13):** See docs/testing.md for 96 headless/98 rendered stress checks, preserved 21 focused rendered checks, bounded reload/memory stability, collision tests and 720p/1080p profile. Human gameplay feel, production art and final P05-PHYS-001 approval remain open.

**Track A status:** Blocked pending external artwork delivery. No model sheets, cutouts, animation frames or placeholder assets may be created in this phase. The nine references remain references only; import pipeline and review gates are ready.

**Track B status:** P03-WORLD-ENG-001 is tested. The main scene demonstrates a labeled connected lane, courtyard and shop interior with collision, navigation, depth ordering, switch gate, pushable fixture and enter/exit interaction. The movement is synthetic input in a rendered Godot run; human movement feel and physical gamepad review remain open. Use only visibly labeled engineering geometry/test actors. This work cannot pass production visual/environment/character approval.

**Technical design:** Track A: `docs/asset_requirements.md` and `docs/ANIMATION_PIPELINE.md`. Track B: `docs/PHYSICS_DESIGN.md`, `docs/WORLD_DESIGN.md`, and `docs/TECHNICAL_ARCHITECTURE.md`.

**Prerequisites:** P00-AUDIT-001 tested; P01-PIPE-002 tested (24 importer checks); P02-INPUT-002 implemented with automated/synthetic input checks. P01-ART-001 still requires external sources and owner review before idle integration. Character scale ratios remain provisional.

**Repository/dependency:** No runtime dependency for art delivery. G.U.I.D.E v0.14.0 (commit `14498eeb947b38a5f8e6cbd58d42b649a36e9346`) was inspected, recorded and not integrated; native InputMap remains in use.

**Art integration once assets arrive:** verify source hashes/provenance and manifest; import reviewed draft into preview only; conduct the model-sheet gate first. Promote production status only after owner approval. Then proceed to idle, walk, run, combat and special-action gates in order.

**Engineering order:** P05-PHYS-ENG-001 native push/throw/door/surface foundation; P04-SHIRO-ENG-001 companion behavior prototype using labeled fixtures; P06-COMBAT-ENG-001 data-driven combat loop. Each is decoupled from art only for engineering implementation/testing; paired final acceptance tasks retain the art and owner gates.

**Open verification:** human sustained keyboard feel and physical controller/deadzone/reconnect QA; production environment artwork/cultural review and production character fidelity/alpha/scale/animation; Shiro human movement review; combat, quest, save; performance/export and rights review.

**Evidence:** latest code results are recorded in `docs/testing.md` and `docs/progress.md`; no visual approval is claimed.
