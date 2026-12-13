# Production roadmap

**Authority:** this document sequences production; `brain.md` owns creative direction and `docs/TASK_REGISTRY.json` is the task/status source. Snapshot: 2026-12-13. No planned system below is reported as implemented unless progress evidence says so.

## Parallel production tracks

- **Track A — character artwork and approval:** external model sheets and staged art gates remain owner-reviewed. Production character integration and final movement/visual acceptance cannot pass without approved artwork.
- **Track B — gameplay engineering and environments:** world topology, native physics, navigation, interactions, AI logic and data-driven combat may proceed in scenes explicitly labeled engineering-only, using non-character geometry/test actors. This unblocks implementation and rendered systems testing; it does not waive final character, environment art, cultural review or owner acceptance.

## Verified baseline and limits

Godot 4.6.3.stable.official.7d41c59c4; GDScript; compatibility renderer. Current main scene is a clearly labeled engineering route prototype; production characters and environment art are absent. The repository contains a CharacterBody2D controller, native input defaults, manifest importer, route collision/navigation/scene transition fixtures and regression tests. Latest verification: 96 engine checks, 24 importer checks, 2 reference-inventory tests; rendered smoke records sustained synthetic keyboard traversal through the route. Human feel and production visual acceptance remain open. Raw character references are reference-only. The inaccurate India map is never used. Do not equate engineering geometry with production environment art.

## Dependency graph and critical path

```mermaid
flowchart TD
  A[Audit + reference/provenance] --> B[External character model sheets - Track A]
  B --> C[Scale lineup approval]
  C --> D[Idle / walk / run production + import validation]
  D --> E[Final movement tuning]
  T[Art-independent engineering - Track B] --> F[Connected North Kolkata route]
  F --> G[Shiro behavior engineering]
  F --> H[Native physics interactions]
  G --> I[Data-driven combat engineering]
  H --> I
  D --> V[Production character integration and visual gates]
  E --> V
  F --> V
  I --> I2[Final art-aligned combat acceptance]
  V --> I2
  I --> J[Enemy/boss AI]
  F --> K[Dialogue / cinematic / audio]
  J --> L[Quest + persistent save]
  K --> L
  L --> M[20–30 minute vertical slice]
  M --> N[Production benchmark + end-to-end QA]
  N --> O[Campaign chapters]
```

Engineering route, interactions, companion decision logic and combat architecture now form Track B and can be developed with labeled test fixtures. Track A artwork production and owner approval continue independently. The vertical slice and all final character/environment/combat visual gates still require approved art and owner review; the engineering track changes implementation prerequisites only.

## Milestones

| Phase | Scope and exit gate | Prerequisites / dependencies | State |
|---|---|---|---|
| 00 Audit | Re-run suite, reconcile docs, record engine/settings/references, resolve open design and dependency questions. Gate: reproducible baseline and risk/rights log. | None | Planning completed from inspection; fresh tests not run for this assignment |
| 01 Art pipeline | Finalize external artist brief, approved model sheets/scale lineup for Shinchan and Shiro (Action Kamen sheet in parallel), staged idle/walk/run batches, import/preview evidence. Gate: owner-approved identity and reviewed locomotion on real rendered actors. | External artwork and owner review; existing importer needs hardening | Blocked on art |
| 02 Movement | Integrate approved locomotion, tune acceleration/reversal/deceleration/sprint/facing, keyboard and gamepad, footstep events. Gate: sustained manual playtest and objective response metrics pass. | 01 Shinchan locomotion | Not started |
| 03 Kolkata neighborhood | First build a labeled engineering route with connected exterior, interior transition, collision/depth/nav and interactables. Then integrate reviewed environmental art and pass cultural/visual review. | Engineering route: P00 baseline + native input; production environment gate also needs movement/art review | Engineering route tested; production art/review blocked |
| 04 Shiro | Develop follow/arrive/separation/avoid/wait/return/sniff/recovery behavior with a labeled engineering actor. Integrate Shiro only after approved art. | Engineering AI: route/nav prototype; production integration also Shiro idle/walk gates | Engineering prototype can proceed independently |
| 05 Physics interactions | Pushables/throwables/doors/switches/surfaces with native Godot physics. Final controller/art tuning remains later. | Engineering world + native physics; final acceptance includes production movement | Engineering implementation can proceed independently |
| 06 Combat | Build data-driven attacks/hitbox/hurtbox/health/cooldowns against labeled fixtures; validate final timings and readability with approved art later. Game Feel Lab is source reference only. | Engineering combat: interaction and AI foundations; production acceptance also combat art and owner review | Architecture may proceed independently; visual gate retained |
| 07 Enemy/boss AI | Perception, patrol/investigate/pursue/attack/recover, boss phases and telegraphs. Gate: fair behavior tests, no omniscience, encounter playtest. | 06; LimboAI evaluation | Not started |
| 08 Environment immersion | Light, rain/wetness, wind, particles, ambient NPC schedule; only effects justified for slice. Gate: quality/performance budgets measured on target PC. | 03; authored art | Not started |
| 09 Cinematics/story | Original intro, dialogue, expressions, camera director, skippable sequence and control restoration. Gate: coherent story beat, all interruption/skip paths pass. | 01/03; Dialogue Manager evaluation | Not started |
| 10 Quests/progression/save | Masao rescue lifecycle, objectives, rewards/flags, checkpoint/save migrations and recovery. Gate: save, reload, completion and corrupted-data recovery pass. | 06/07/09 | Not started |
| 11 Vertical slice | One polished 20–30 minute Kolkata chapter: animated intro, exploration, NPCs, Shiro, puzzle, combat, boss, Action Kamen intervention, Masao rescue, save/resume, resolution. Gate: full human playthrough, visual/audio/QA signoff and recorded evidence. | 01–10, authored content | Not started |
| 12 Campaign production | Expand chapter-by-chapter only after slice benchmark; each chapter gets objective, cast, location, unique mechanic, quests, boss, reward, audio/art/cinematic plan and completion checklist. Verify film antagonist appearances before use. | 11 and rights review | Not started |
| 13 Audio production | Original/licensed music and SFX, buses/mix, spatial ambience, adaptive transitions. Gate: full mix review and license register. Basic cues can overlap 02–11. | 02, 06, 09 | Not started |
| 14 UI/accessibility | Menus, settings, journal, prompts, remapping, subtitles, text scaling, reduced shake/flashing and assists. Gate: keyboard/gamepad and accessibility review. | input and progression contracts | Not started |
| 15 Optimization | Profile representative market/rain/combat/boss/long-session scenes; budget frame times, memory, loading, navigation and FX. Gate: measured target PC criteria. | 11 content benchmark | Not started |
| 16 Final QA/release | Full campaign playthroughs, exported Windows build, save migration/corruption, rights audit, licenses, crash and install checks. Gate: release checklist and owner approval. | complete campaign | Not started |
| 17 Android future | Touch UI, low-memory/effects tiers, thermal/battery/device matrix. No work before PC slice and explicit platform approval. | 11/15; approval | Deferred |
| 18 Separate 3D future | New feasibility study and separate model/rig/world/physics/camera plan; reuse narrative data only. No current 2D architecture migration. | 2D product decision | Deferred |

## Vertical-slice content baseline

The first slice is the fictional North Kolkata opening and first rescue, not a geographic map. Include original cinematic introduction, small connected street/interior route, local civilian interactions, Shiro clue/follow play, one environmental puzzle, a readable non-graphic combat encounter and distinct boss, Action Kamen limited intervention, Masao rescue, cinematic resolution, one save/checkpoint and reload. Exclude crowd simulation, multi-region travel and mass campaign asset production until the slice is accepted.

## Production workload estimate

Using current proposed eight-direction counts only as planning arithmetic: per Shinchan or Shiro, idle/walk/run + jump/attack/dodge/damage/victory = 8 × (4+8+8+6+6+6+4+8) = 400 frames; 16 adjacent turn transitions × 4 = 64; **464 each**. Two core characters = 928. Action Kamen's arrival/beam/shield/departure at 8/8/6/8 across eight directions = 240; **1,168 minimum first-playable frames** if those actions are directional, plus three model sheets and review revisions. If Action Kamen also needs full locomotion and turns, add 224 for 1,392 total. This estimate excludes interaction/expression variants, portraits, NPC/enemy/boss art, environment, VFX and revisions. Stage external delivery: (1) model sheets/lineup, (2) idle, (3) walk, (4) run, (5) combat, (6) specials. Art director/artist must quote actual person-days after style-frame approval; no reliable person-day estimate exists yet.

## Implementation task standard

Each task must have prerequisites, scoped local files, exact upstream assignment or “none”, test/manual/evidence plan, acceptance conditions, fallback, rollback, rights notes and status. `docs/TASK_REGISTRY.json` is canonical. `docs/NEXT_TASK.md` identifies the first unblocked coding task; art-dependent implementation remains blocked until visual approval.
