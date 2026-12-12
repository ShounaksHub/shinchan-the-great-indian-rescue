# Character animation and asset production plan

`docs/asset_requirements.md` is the detailed file/manifest specification. Preserve its corrected exact-size frames, explicit regions, unlimited numbered atlas pages, scale math and separate draft/production approval. P01-PIPE-002 hardening is verified; action-specific timing validation and all human art gates remain open. No artwork approved.

## External creation workflow

1. Artist receives the nine-reference inventory/provenance and character-specific brief; source rights are separately recorded. Never feed a reference still directly as a runtime sprite.
2. Produce clean model sheets for Shinchan, Shiro and Action Kamen; owner reviews identity, proportions and direction set. Resolve relative-height lineup before locking pixel canvas and `world_scale`.
3. Select drawing workflow with artist. Synfig is an optional external GPL-3.0 authoring application; it does not determine game output license. Importality is an optional MIT editor addon for documented Aseprite/Krita/Pencil2D/Piskel/Pixelorama sources and grid/packed atlases, not assumed compatible or necessary. Keep Godot JSON importer authoritative and compare any output against it.
4. Approve in stages per character: model sheet → idle → walk → run → combat → special actions. Each draft retains `draft_reviewed` and is visible only in a labeled preview; production needs explicit approval.
5. Deliver lossless RGBA8 straight-alpha frames/pages without resizing, trimming or rotation; canonical direction order `e,se,s,sw,w,nw,n,ne`; explicit frame order, timing, anchor, scale, source/provenance and page regions.
6. Import to preview, inspect at gameplay scale on light/dark backgrounds, check alpha/anchor/looping/facing and compare against sheet. The import's success is not art approval.
7. Promote a specific reviewed revision only after human signoff. Hash and license/provenance records follow the exact revision.

## Workload and batches

For eight directions, each Shinchan/Shiro gets 400 frames from idle/walk/run/jump/attack/dodge/damage/victory plus 64 transition frames (16 adjacent ordered turns × four) = 464 per character. Action Kamen assists alone add 240 (arrival 8, beam 8, shield 6, departure 8 × eight directions). Minimum planned batch is therefore 1,168 key poses/frames plus three model sheets, before revisions, portraits, NPCs, enemies, boss, VFX or environment. If Kamen also walks/runs/turns, add 224 = 1,392. Counts are contract arithmetic, not approved art/animation design; gate/action subsets can enter previews earlier.

## Tool evaluation

Godot native AnimatedSprite2D/SpriteFrames is current runtime path; AnimationPlayer can own synchronized non-cel tracks/events when needed. AnimationTree/Skeleton2D are conditional: use only if approved rig quality survives eight directions and manual face/contour correction; hand-drawn authored views are primary. Synfig output format and batch export must be tested with a style-frame before commitment. Importality's exact current release/API/4.6.3 compatibility and Krita workflow require clean-room test. Neither is runtime dependency.

## Automated and human gates

Automation: current importer validates PNG decode/RGBA8, exact standalone frame and atlas-cell dimensions, atlas bounds/nonoverlap, contiguous one-based indexes, positive timing, looping locomotion metadata, approved locomotion clip matrix, safe paths, supplied/required SHA-256, deterministic resource/report generation, staged output collision handling and approval gating. It does not judge animation quality, validate the planned action-specific frame/FPS tables, or replace owner gate review. Human review: likeness, contour/edge, foot contact, perspective, character personality, no scale drift, loop closure and actual gameplay readability. Store reviewer/date/revision/pass-or-revise per gate.
