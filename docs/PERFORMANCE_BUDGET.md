# Performance budget and profiling plan

No hardware minimum or production benchmark has been measured. Current recorded render system was Intel graphics/OpenGL 3.3, but CPU/RAM/device specification is unknown. Targets below are provisional gates, not achieved results.

## Provisional Windows target

- 1920×1080, 60 FPS, compatibility renderer: median frame ≤16.67 ms; p95 ≤20 ms and p99 ≤33.3 ms during representative slice (provisional tolerances require owner/engineering review).
- Physics 60 Hz; no input/control stall >100 ms; no frame hitch >100 ms during normal movement/scene transitions after warmup.
- Track peak resident memory, texture memory, scene load, save write and startup in each published benchmark; numeric ceilings stay TBD until named minimum hardware is procured.
- Report OS/build, CPU, GPU/driver, RAM, resolution, render mode, Godot hash, scene commit, warm/cold state, run length and capture tool.

## Budgets and stress scenes

| Subsystem | Measure / cap policy |
|---|---|
| Rendering | p50/p95/p99 frame ms, draw calls, CanvasItem/overdraw, shader pass; compare effects tiers |
| Physics | active bodies, query count, physics step ms, contact count; sleep distant props |
| AI/navigation | active agents, decision tick, path requests/sec, nav rebuild ms; throttle offscreen agents |
| Animation | visible animated sprites, frame texture count, atlas/page memory; no runtime resampling |
| Audio | simultaneous voices per bus, stream memory, mixer CPU; priority/steal low-priority loops |
| Textures | source dimensions, VRAM estimate, page count, import compression and peak residency |
| Loading | cold/warm startup, level transition p95, streaming stalls; prewarm critical scene assets |
| FX | particle count, fill rate proxy, shader cost; low-effects/reduced-motion mode |
| Persistence | serialized bytes, synchronous write duration, migration time; atomic temp-write + backup |

Benchmarks: busy market, rain at night, Shiro in obstacle maze, multi-enemy encounter, boss and effects, interior/exterior transition, 30-minute repeated area loop. Compare build and warm/cold runs. First profile baseline with native tools before optimization; don't pool or stream prematurely. Performance gate includes logs, profiler captures and reproducible scripts, not FPS anecdote.
