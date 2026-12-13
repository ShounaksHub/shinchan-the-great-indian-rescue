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

Coverage: default keyboard/D-pad/left-stick/button InputMap installation and idempotence; synthetic gamepad analog/D-pad movement, action press/release and Start pause/resume; eight facing sectors and idle retention; normalized movement in all eight directions; sprint, release/rest; walls, diagonal slide, L-corner entry/escape, narrow corridor, world boundary; modal input suppression; pause/resume/focus-loss and keyboard focus; configured camera bounds/smoothing; comparable movement at 30/60/120 render caps; incomplete/unapproved art, frame dimensions, invalid anchors, zero FPS, missing loops/directions and visual hook playback. These are real Godot scene/physics checks. Synthetic art-contract texture is explicitly not artwork.

## Rendered capture

```powershell
& '.tools/godot/Godot_v4.6.3-stable_win64_console.exe' --path . --script res://tests/render_smoke.gd
```

Requires a real display. Automated rendered run injects held movement through Godot Input, checks travel, pauses, and captures the movement lab at 1280×720 and 1920×1080. It then starts the engineering route and drives the test marker through the switch gate, street, courtyard and shop entrance, capturing `evidence/route-prototype-start.png`, `route-prototype-traversal.png` and `route-prototype-shop.png`. This is scripted synthetic input, not a human playtest or visual approval. Headless invocation intentionally fails.

## Manual review checklist

Launch the project normally. Verify the route's engineering-only label, continuous lane/courtyard/shop traversal, switch-controlled collision gate, crate interaction, shop enter/exit, building collision and camera bounds. Use the separate `scenes/tests/movement_lab.tscn` to check the L-wall, narrow passage, sliding, sprint, pause and focus loss. Repeat at default 1280×720 and native 1920×1080. Record actual human movement feel and physical-controller observations when performed; scripted smoke does not satisfy these checks.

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

## Controlled implementation verification — 2026-12-12

`tools/check.ps1 -ProbeFailure` completed with exit code 0 after P01-PIPE-002 and the P02 native input prototype:

- Engine suite: **86 checks / 0 failures**, preserving the earlier 79 (including the original 75).
- Character manifest importer: **24 checks / 0 failures**, including deterministic report/resources across output directories, RGBA and SHA validation, safe paths, atlas bounds/non-overlap, required approved locomotion, invalid-input preservation, and directory-collision fail-closed behavior.
- Reference inventory: **2 tests pass**. Fresh editor import/headless startup and expected negative exit-code probe pass.
- Rendered smoke: exit 0 at `evidence/p02-render-smoke-final.log`; synthetic keyboard and left-stick movement both moved the player, pause/capture path ran, and 1280×720 / 1920×1080 preview captures were written. This is automated rendering, not manual gameplay or art review.
- Physical gamepad, reconnect, hardware deadzone, sustained movement feel, production art, chapter gameplay, performance and export remain unverified.

The P01 importer regression test first exposed a directory occupying the report output path: promotion replaced that path. The importer now rejects directory collisions before touching the bundle; the test confirms the collision remains and the previously generated frame resource is unchanged. The rendered smoke also returned exit 1 after reporting a successful capture because it manually freed children after freeing their owning scene; redundant frees were removed and the rerun exited 0.

G.U.I.D.E was inspected at tag v0.14.0 / commit `14498eeb947b38a5f8e6cbd58d42b649a36e9346` and is listed MIT. The tagged demo metadata advertises Godot 4.2. Its isolated Godot 4.6.3 run emitted `user://C:` write errors and resource-leak messages; its bundled GdUnit4 editor plugin separately failed to parse. G.U.I.D.E was not integrated. The tested native `InputBindings` adapter adds standard D-pad, left-stick and joypad button events to existing named InputMap actions. Only synthetic controller events were tested; hardware testing remains open.

## Track B route milestone — 2026-12-13

Final `powershell -NoProfile -ExecutionPolicy Bypass -File tools/check.ps1 -ProbeFailure` exited 0 on Godot 4.6.3:

- **96 engine checks / 0 failures**. All previous 86 remain; ten route checks cover engineering label, connected navigation, lane-to-interior path, start position, building collision, switch open/close, pushable response and interior entry/exit.
- **24 importer checks / 0 failures; 2 reference inventory tests pass.** This preserves the previous 112 combined checks and adds ten route checks (122 regular checks total).
- Fresh editor import and main-scene headless launch pass. Negative harness probe reports **97 checks / 1 intentional failure**, which the wrapper expects and accepts.
- Render smoke exits 0 on the Intel compatibility renderer. Its visible run sustains input to the switch, opens the gate, traverses the street, approaches the courtyard and enters the shop; earlier movement-lab, pause, keyboard/gamepad and resolution captures still run in the same smoke.
- Rendered route captures were reviewed at `evidence/route-prototype-start.png`, `evidence/route-prototype-traversal.png`, and `evidence/route-prototype-shop.png`. The player is an engineering marker and all environment geometry is explicitly labeled development-only. These images are local ignored evidence, not distributable art.

Defects found and fixed: an initial route launch omitted `InputBindings.install()`; the first nav query could run before Godot synchronized the new region, so `get_route_path()` now retries across at most eight physics frames; the crate initially blocked the main street and was moved to its edge; and the gate-close test now stops the teleported test actor before checking the interaction. The route test was run twice consecutively at 96/0 before the final wrapper, and the full wrapper passed after the final test adjustment. The visible smoke also passed after the route layout adjustment.

This validates the engineering traversal and interaction prototype only. There is no owner-approved North Kolkata visual, no character art, no human sustained-feel review or physical-controller playthrough, and no production environment/visual gate passed. The route is not represented as a geographic map.

## P05 engineering stress gate — 2026-12-13

Scope: native rigid props, carry/throw, impacts/breakage, gate obstruction, surface movement, interaction ordering, pause and route transition safety. Added reusable interaction rules and collision constants. Fixed repeated impulse accumulation (150 ms push cooldown plus 600-unit speed cap), pickup through walls, overlapping throw launches, orphaned carriers, retained transition momentum and duplicate crate rendering. Idle bodies now remain asleep; static route geometry redraws only on state changes. Surface modifiers retain double precision.

Evidence: physics_stress.gd passed 98 rendered checks (96 behavior checks + two captures), including 32 concurrent bodies against a 2-unit wall, twelve carry/throw cycles, same-tick priority, invalid/blocked pickups, launch overlap, pause/resume, sixteen route reloads and transitions. Travel under equal impulse was 70.375137 units at all three 30/60/120 render caps. After warmup, rendered allocator growth across reloads was 804 bytes; nodes returned to one after every unload. This is bounded stress evidence, not a long-session leak proof. The preserved focused suite passes all 21 rendered checks (17 behavior + four capture writes). Both headless physics suites now run in tools/check.ps1 alongside all prior checks.

Rendered evidence: evidence/p05-focused-final.log, p05-stress-render-final.log, p05-stress-0.png, p05-stress-1.png and existing carry/throw captures. Synthetic gameplay only; human feel/hardware controller review stays OPEN. A render-harness frame_post_draw wait stalled during reload captures; explicit force_draw plus watchdog replaced that wait. A dynamically typed test candidate array was corrected to Array[Dictionary]. No assertion was removed.

Profile: Windows, Intel Core Ultra 5 225H, Intel Graphics, Godot 4.6.3 compatibility renderer. Eight seconds sustained synthetic movement per resolution after two seconds warmup, cap 60 with VSync disabled in the measurement harness. 720p p50/p95/p99 = 16.666/16.841/17.040 ms, physics p95 0.519 ms. 1080p = 16.666/16.752/16.948 ms, physics p95 0.385 ms. Double limiting with VSync plus max_fps had produced approximately 30 FPS and was isolated as a harness configuration issue; runtime project settings were not changed. Short engineering benchmark meets provisional timing thresholds; production slice, resident-memory/VRAM budgets, OS/driver/RAM inventory and long-duration performance remain unverified. No visual or human acceptance is implied.

## External texture importer correction — 2026-12-13

The shared importer now produces immutable hash-named compressed binary Texture2D resources. SpriteFrames references them externally, and AtlasTexture regions share the page resource. ResourceLoader caching and a per-import dictionary avoid repeated page allocation. This uses standard Godot ImageTexture binary resources with ResourceSaver.FLAG_COMPRESS and needs no custom runtime loader. Original RGBA pixels and cell dimensions are retained. Existing schema, hash, approval, atlas and bundle rollback validation remain in place. Random text resource identifiers are canonicalized for byte-identical SpriteFrames output. Historical texture versions are retained to preserve old bundles and require eventual explicit cleanup.

Read the 160-frame v3_locomotion package from the separate art-production worktree without modifying or merging it. Final SpriteFrames size was 41,762 bytes. Cached import took 1,987 ms and subsequent load 663 ms in the rendered benchmark. A separate Windows process loaded and rendered all 160 frames from a PCK containing all 161 resource dependencies in 854 ms. PCK size was 15,554,304 bytes. Texture allocation delta was 503,315,200 bytes (about 480 MiB). This corrects text serialization size and load stalls but retains the source package's large uncompressed runtime texture cost. The owner's reported 1.16 GB/68-second failure is historical evidence, not rerun here. PCK validation used the pinned Windows engine executable. A standalone release executable export remains unverified.

All 24 prior importer checks pass with three added checks for external references, shared atlas pages and deterministic resource bytes. Benchmark tools are tests/import_benchmark.gd, tests/import_pack.gd and tests/import_pack_load.gd. Logs and generated package remain ignored under evidence/. Output for distribution must live under a normal project resource directory and include the textures directory. Human and production artwork approval remain open.

## P06 combat engineering � 2026-12-13

Implemented a data-driven native combat encounter in the labeled Kolkata shop fixture: attack wind-up/active/recovery, faction-filtered hit/hurt queries, one hit per activation, health/damage, dodge invulnerability, bounded collision-resolved knockback, local hitstop, hitstun, cooldowns, companion bark interruption and defeat/reset. Invalid incoming attack data fails closed. J activates the opponent, L dodges, K assists, E resets after defeat. No final character artwork was generated or integrated.

Verification: full `tools/check.ps1 -ProbeFailure` passed (96 engine, 27 importer, 17 physics props, 96 physics stress, 23 companion, 22 combat, two reference checks; expected negative probe exits 1). The first sandboxed wrapper run failed saving global editor settings; rerun with normal settings access passed. Rendered combat passed 24/24, companion 24/24, focused physics 21/21. A concurrent fixed-fps physics capture stalled and was stopped; standalone real-time `--disable-vsync --max-fps 60` retest passed. The hitstop test was corrected to inspect the impact event instead of sampling after its short window elapsed.

Evidence (local ignored directory): `evidence/final-combat-checks.log`, `combat-render.log`, `combat-companion-render.log`, `combat-physics-render-retest.log`, `combat-anticipation.png`, `combat-recovered.png`, and `combat.avi` (300 frames, five seconds, 1280�720). Recording encoding time is not a gameplay performance measurement. Screenshots were visually inspected; this is synthetic engineering validation, not human playtesting. Attack data uses 60 Hz physics ticks; alternative physics rates are not supported by this timing contract. Production attack animations, Action Kamen assist, bosses, full audiovisual feedback, checkpoint integration and final quality acceptance remain open. P06-COMBAT-ENG-001 is tested; P06-COMBAT-001 is still blocked. Art-production remains unmerged and untouched.
