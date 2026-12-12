# Next task after planning approval

**Task:** P01-PIPE-002 — harden deterministic character manifest validation and atomic resource generation.

**Status:** In progress. This is the next unblocked task after the baseline audit. External character art remains blocked; pipeline hardening is independent.

**Prerequisites:** P00-AUDIT-001 verified at source revision `a199f57b443f2af21b5fd721d667ca40cf480c98`; Godot 4.6.3 available. Preserve current passing suite.

**Technical design:** `docs/ANIMATION_PIPELINE.md` and `docs/asset_requirements.md`; task definition `P01-PIPE-002` in `docs/TASK_REGISTRY.json`.

**Repository/dependency:** None; project-owned JSON pipeline. Do not install an addon.

**Scope:** validate PNG-only inputs, RGBA format, optional/required SHA-256 rules, path safety, exact frame/cell dimensions, atlas bounds and non-overlap, manifest shape and locomotion requirements. Save both generated resources through temp files with rollback so validation/save failure cannot replace last good outputs. Emit a deterministic import report. Add negative and repeatability tests.

**Integration procedure:** inspect importer/validator/tests; implement validation before resource creation; write temporary outputs; promote with backup/rollback; wire tests into `tools/check.ps1`.

**Tests:** preserve 79 engine + 9 importer + 2 reference tests; add cases for SHA mismatch, atlas overlap, unsafe paths, non-RGBA PNG, missing approved locomotion and prior output preservation. Reimport same manifest and compare ordered resource structure/report.

**Acceptance/evidence:** all suites pass; malformed inputs fail before output changes; successful report/resource generation is deterministic; exact logs under ignored `evidence/`; no placeholder artwork or visual approval implied.

**Fallback/rollback:** retain prior importer/resources; if atomic promotion cannot be guaranteed by the available Godot APIs, fail closed and keep last known good resources. Revert only scoped importer/tests changes.

After this task, next critical-path task is P01-ART-001 external artist model-sheet/scale-lineup commission and owner review. It is blocked on artwork delivery; work independent of art may audit importer requirements but must not fabricate imagery or claim a visual gate.
