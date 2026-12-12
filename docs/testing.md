# Testing

## Automated commands

Run from the project root with Godot 4.6.3 stable standard Windows x86_64:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/check.ps1 -ProbeFailure
```

The wrapper runs:

```text
Godot_v4.6.3-stable_win64_console.exe --headless --path <project> --editor --import
Godot_v4.6.3-stable_win64_console.exe --headless --path <project> --script res://tests/run_tests.gd
Godot_v4.6.3-stable_win64_console.exe --headless --path <project> --script res://tests/character_manifest_test.gd
Godot_v4.6.3-stable_win64_console.exe --headless --path <project> --quit-after 120
Godot_v4.6.3-stable_win64_console.exe --headless --path <project> --script res://tests/run_tests.gd -- --force-failure
```

Last command must exit 1; others must exit 0 without logged engine/assertion errors. Wrapper enforces 60 seconds per process; integration harness has a 40-second watchdog. Engine version mismatches are errors. Logs are retained in ignored evidence/. The deliberate failure is not a gameplay defect.

Coverage: default InputMap installation/idempotence; eight facing sectors and idle retention; normalized movement in all eight directions; sprint, release/rest; walls, diagonal slide, L-corner entry/escape, narrow corridor, world boundary; modal input suppression; pause/resume/focus-loss and keyboard focus; configured camera bounds/smoothing; comparable movement at 30/60/120 render caps; incomplete/unapproved art, frame dimensions, invalid anchors, zero FPS, missing loops/directions and visual hook playback. These are real Godot scene/physics checks. Synthetic art-contract texture is explicitly not artwork.

## Rendered capture

```powershell
& '.tools/godot/Godot_v4.6.3-stable_win64_console.exe' --path . --script res://tests/render_smoke.gd
```

Requires a real display. Injects movement through Godot Input, checks travel, pauses, captures evidence/lab-render.png and evidence/lab-paused.png at 1280×720, then resizes to 1920×1080 and saves evidence/lab-paused-1080.png before exiting. This is an automated rendered check, not a manual playtest. Headless invocation intentionally fails.

## Manual review checklist

Launch the project normally. Verify window opens and all instruction text is readable; press movement keys and Shift, traverse both sides of the L-wall and the 50px passage; inspect camera/footprint stability, world edge clamps and sliding behavior; pause with Esc and resume with keyboard; switch focus away/back and verify explicit resume is required; exit and inspect logs. Repeat at default 1280×720 and native 1920×1080. Record what actually occurred, not just the checklist.

Character likeness, alpha edges, animation gait, scaling, occlusion with production art and first-chapter end-to-end tests are blocked on assets/content. This lab does not measure representative game performance. Frame-rate invariance assertions are not a 60 FPS benchmark.

## Results

Verified baseline 2026-12-12 on Godot 4.6.3.stable.official.7d41c59c4:

| Check | Actual result |
|---|---|
| Official engine archive SHA-512 | Matches official checksum |
| PowerShell wrapper AST syntax | PASS |
| Fresh-cache headless editor import | Exit 0; no stderr errors |
| Real-engine integration suite | 79 checks, 0 failures, exit 0 (preserves original 75 and adds four reference/background checks) |
| Headless main-scene launch, 120 iterations | Exit 0; no stderr errors |
| Negative exit-code probe | 76 checks, exactly 1 intentional failure, engine exit 1; wrapper accepted expected failure |
| Combined wrapper | Exit 0, CHECKS PASSED |
| Manifest importer suite | 9 checks, 0 failures: standalone PNG, atlas region, deterministic order, timing/count, draft/production gating, repeated import, invalid index rejection |
| Combined current check | `tools/check.ps1 -ProbeFailure`: 79 regular engine checks, 9 importer checks, 2 Python reference tests, editor import/headless launch and expected negative probe all pass |
| Planning baseline rerun, 2026-12-12 | Same wrapper result: 79/79, 9/9, 2/2, fresh import/headless pass; expected negative probe accepted. No rendered/manual run repeated. |
| P00-AUDIT-001 revision match | Evidence logs timestamped 2026-12-12 23:27–23:28. Current code/test tree is unchanged from those runs; remote/main and HEAD are `a199f57b443f2af21b5fd721d667ca40cf480c98`, whose only committed changes over tested source were README visuals/text. Reused without rerunning identical tests. |
| Rendered movement/pause/capture | Exit 0; Kolkata background, player movement and pause rendered and captured at 1280×720 and 1920×1080; captures inspected |
| Desktop pause/resume/exit | Escape toggle and Return resume observed; Alt+F4 exit 0 |
| Sustained manual movement / jitter / feel | NOT VERIFIED; desktop tool taps do not provide sustained held-key traversal |
| Production art / chapter / performance / export | NOT IMPLEMENTED or NOT MEASURED; no pass claimed |

Raw keyboard regressions reproduce a correct logical D or Escape with an unrelated physical scan code: movement/release and pause/resume pass. Earlier physical-only defaults failed desktop injection and were corrected. Test timing correction and camera initialization warning are documented in decisions.md. No failing assertion was removed. Final evidence logs: import.log, import.stderr.log, tests.log, tests.stderr.log, launch-headless.log, launch-headless.stderr.log, harness-negative-probe.log, harness-negative-probe.stderr.log, render-smoke.log, manual-smoke.log under ignored evidence/.
