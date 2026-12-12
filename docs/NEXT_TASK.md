# Next task after planning approval

**Task:** P00-AUDIT-001 — produce a fresh reproducible baseline report without modifying gameplay.

**Status:** Ready after planning documents are reviewed; not started in this planning-only assignment.

**Prerequisites:** Planning document review; local Godot 4.6.3 executable available. Preserve user's working tree.

**Scope:** Run the project's existing `tools/check.ps1 -ProbeFailure`, confirm the 79 engine assertions, 9 importer assertions, 2 Python inventory tests, editor import/headless launch and expected negative probe; inspect current `.git` and document existing changes. Separately verify existing rendered evidence files and record which are present; do not claim a fresh rendered/manual run. Update `docs/progress.md` and `docs/testing.md` with date and exact outcomes only.

**Dependencies:** None beyond current project. No GitHub addon or code change.

**Tests/evidence:** exact wrapper logs, clean stderr for normal checks, test summary, file inventory. If any check fails, stop advancement and diagnose/fix within scope after approval.

**Acceptance:** all previously reported tests reproducibly pass or blockers are recorded; baseline documentation distinguishes fresh evidence from historical reports; no code/asset behavior changed.

**Fallback/rollback:** If engine unavailable or sandbox blocks process, record exact command/error and request required access; do not infer pass from old logs. Documentation-only change can be reverted without touching implementation.

After this task, next critical-path task is P01-ART-001 external artist model-sheet/scale-lineup commission and owner review. It is blocked on artwork delivery; work independent of art may audit importer requirements but must not fabricate imagery or claim a visual gate.
