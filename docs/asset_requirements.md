# Priority character asset delivery specification

**Status:** external production contract; no artwork is included, reviewed, or approved by this document. Character size ratios and visual proportions remain provisional until the owner reviews and approves a shared lineup. The attached Shinchan turnaround image is a reference only.

## 1. Existing pipeline and scope

`CharacterArt` (`scripts/actors/character_art.gd`) stores stable character ID, approval status, provenance, fixed frame canvas size, ground-contact anchor, uniform `world_scale`, and `SpriteFrames`. Its validator requires eight facing directions of looping idle/walk/run, positive speed, and frame textures matching the declared canvas. `CharacterVisual` (`scripts/actors/character_visual.gd`) offsets the uncentered sprite by the negative anchor and applies uniform scale. Production mode requires `approval_status == "approved"`; preview mode may validate `draft_reviewed` content with `require_approval=false`. Preview eligibility does not change approval status or qualify as production acceptance.

The JSON importer is `scripts/actors/character_manifest_importer.gd`, invoked by `tools/import_character_manifest.gd`. It creates deterministic animation names/order and frame sequence from the manifest. The player controller currently drives idle/walk/run only. This importer does not assess likeness, foot contact quality, contour quality, or owner approval.

## 2. Source artwork and frame geometry

- Keep editable layered vector or high-resolution raster sources with the external artist. Runtime deliverables are lossless 8-bit RGBA PNG with straight alpha, sRGB, transparent background, no matte, baked shadow, glow, text, or premultiplied fringe.
- A logical frame is a fixed-size canvas. Do not resize, trim, rotate, or auto-crop a frame. Keep a consistent ground-contact anchor and canvas through each character's actions and facings. Jump pose height is drawn relative to this stable anchor; collision stays at ground level.
- Deliver either individual frame PNGs, atlas pages, or both. An atlas is any positive RGBA8 PNG page size; **4096×4096 is a recommended maximum page size, not a mandatory single-sheet size**. Split content across any number of deterministically numbered pages when needed. Never resize or trim source cells to fit a page.
- Atlas cells use declared integer `[x,y,width,height]` regions in original frame pixels. Cells on a common page must not overlap. Optional transparent gutters are at least 2 px when packing permits; gutters do not alter cell bounds. A standalone frame must exactly match `frame_width × frame_height`.
- For unambiguous delivery, each frame descriptor may name `file` or `atlas` plus `region`; when both are present, importer uses `file` as the canonical runtime source and the atlas is for review. No runtime importer repacking or implicit page selection occurs.

### Canonical pixel and world scale relationship

The declared frame dimensions describe the transparent canvas, **not the character's visible height**. At zoom 1, rendered dimensions are source pixel dimensions multiplied by `world_scale` (Godot 2D world units per source pixel). Thus:

```text
rendered_visible_height_world = visible_opaque_height_px × world_scale
rendered_canvas_height_world = frame_height_px × world_scale
sprite_origin_world = foot_anchor_px × world_scale
```

The opaque height depends on the approved drawing inside the canvas. Do not specify a visible pixel height independently of its rendered world height. The scale values below are starter import values only; **relative character height ratios and even final frame canvases are provisional until the owner approves a lineup**. Tune `world_scale` after that review without resampling the PNGs.

| Character | Starter frame canvas (px) | Starter anchor (px, x/y) | Starter `world_scale` | Relative visible height |
|---|---:|---:|---:|---|
| Shinchan | 768 × 768 | (384, 672) | 0.50 | provisional, owner review |
| Shiro | 512 × 512 | (256, 448) | 0.50 | provisional, owner review |
| Action Kamen | 768 × 1024 | (384, 928) | 0.50 | provisional, owner review |

Anchors are initial placement proposals, not character facts. The owner-approved scale lineup will set canvases, visible silhouette ratios and anchors. No table value establishes a passed visual gate.

## 3. Direction names and source ordering

All views are separately authored; do not mirror asymmetric faces, costume details, paws, emblems, hands, or directional actions. Screen-space directions are positive-Y south, in this canonical manifest order:

| Ordinal | Direction | View |
|---:|---|---|
| 1 | `e` | right profile |
| 2 | `se` | front-right three-quarter |
| 3 | `s` | front |
| 4 | `sw` | front-left three-quarter |
| 5 | `w` | left profile |
| 6 | `nw` | rear-left three-quarter |
| 7 | `n` | rear |
| 8 | `ne` | rear-right three-quarter |

Animation frames are numbered from one and listed in chronological order. Frame index `1` is the first pose; atlas placement is explicit and independent of filesystem sort. Clip identifiers are `<action>_<direction>`, e.g. `walk_se`. A sheet may be laid out as rows for facings and columns for time, but manifests must carry each actual cell region.

```text
             time →  0001  0002  0003 ...  0008
e  right profile     [  ]  [  ]  [  ]      [  ]
se front-right 3/4   [  ]  [  ]  [  ]      [  ]
s  front             [  ]  [  ]  [  ]      [  ]
sw front-left 3/4    [  ]  [  ]  [  ]      [  ]
w  left profile      [  ]  [  ]  [  ]      [  ]
nw rear-left 3/4     [  ]  [  ]  [  ]      [  ]
n  rear              [  ]  [  ]  [  ]      [  ]
ne rear-right 3/4    [  ]  [  ]  [  ]      [  ]
```

Example atlas page with original 768×768 cells, no gutters: 4 columns × 5 rows = 3072×3840 pixels. A longer action can use page 1 for frames 1–4 and page 2 for frames 5–8, with exact original cell dimensions and explicit regions. Per-frame PNG alternative: one 768×768 file per pose. Both layouts produce identical animation frames.

## 4. Mandatory first-playable clips and timing

These are staged delivery goals, not a requirement to finish all actions before preview integration. Eight facings apply to every listed clip unless a signed design change explicitly defines direction independence.

| Action | Frames per direction | FPS | Loop | Notes |
|---|---:|---:|---|---|
| Idle | 4 | 6 | yes | Frame 1 stable pose; subtle breathing/blink/ear/cloth; planted ground anchor. |
| Walk | 8 | 12 | yes | Frame 1 contact; frame 5 opposite contact; feet/paws maintain the baseline. |
| Run | 8 | 16 | yes | Clearly distinct stride; no scale drift; stable ground pivot. |
| Turn between adjacent 45° directions | 4 per transition | 12 | no | Both directions for each of eight adjacent pairs (16 clips); authored one-shot. |
| Jump | 6 | 12 | no | Anticipation, rise, apex, fall, landing; visual lift only. |
| Attack | 6 | 15 | no | Shinchan age-appropriate slapstick, Shiro bark/distraction or paw feint, Action Kamen readable superhero action. |
| Dodge | 6 | 18 | no | Clear anticipation, evade, recovery. |
| Damage | 4 | 12 | no | Brief non-graphic recoil and recovery. |
| Victory | 8 | 10 | no | Character-specific celebratory motion that settles at the anchor. |
| Action Kamen arrival / action beam / shield / departure | 8 / 8 / 6 / 8 | 12 / 15 / 12 / 12 | no | Assist action package; authored for directions used by gameplay. |

Shinchan and Shiro are the first playable characters. Shiro's attack is canine communication/distraction, never a humanoid strike. Action Kamen clips are required only as corresponding gameplay states/assist are brought online; a story portrait is not gameplay implementation. Gameplay state timing and transitions must be separately implemented and tested before runtime selects non-locomotion clips.

## 5. Optional future animations

These are not required for first playable and have no fixed frame count until the corresponding feature is approved: Shinchan interact, dance, slingshot aim/fire, sit, laugh, dialogue expressions; Shiro sniff, track, dig, fetch, wait, follow, bark variants, sit, lie down, shake water; Action Kamen beam variants, shield hold, landing, takeoff, pose, dialogue expressions, powered/unpowered sets. Record counts/FPS/loop and controller behavior in a manifest before commissioning.

## 6. Incremental visual acceptance gates

Each character and gate has its own status and exact revision. A later gate cannot be implied by an earlier one; review decisions belong to the owner. Reviewed draft assets can be used in a clearly labeled preview scene while retaining `approval_status: "draft_reviewed"`. Production scenes continue to require `approved`.

1. **Model sheet:** turnaround directions, face/body/costume details, palette, anchor/canvas and provisional lineup. Review likeness, silhouettes, proportions and scale proposal. No animation acceptance implied.
2. **Idle:** all eight facings, timing, transparency, outline stability, feet/paws and transitions between facing previews.
3. **Walk:** all eight views, contact placement, loop closure, cadence and responsive direction switches in rendered gameplay.
4. **Run:** distinct gait, contacts, acceleration/state transition, consistent scale and rendered movement.
5. **Combat:** attack, dodge, damage and recovery timing; character-specific intent, non-graphic action, gameplay hit timing and anchor/collision consistency.
6. **Special actions:** jump, victory, turns, companion/Action Kamen assists and other story actions that are in scope. Review each implemented action in its owning gameplay scene.

Record reviewer, review date, asset revision, gate, pass/revise decision and notes. Never set production approval from importer success or draft review. No gate is currently claimed complete by this document.

## 7. Naming and directory structure

```text
assets/characters/
  source/<character_id>/                     # editable source/provenance, not runtime imports
  production/<character_id>/
    manifest.json
    model_sheet_v1.0.png
    frames/<action>/<direction>/
      <character_id>_<action>_<direction>_0001.png
    atlases/<action>/
      <character_id>_<action>_p001.png
      <character_id>_<action>_p002.png
    <character_id>_frames.tres                 # generated SpriteFrames
    <character_id>_art.tres                    # generated CharacterArt
```

Use only stable lowercase IDs `shinchan`, `shiro`, `action_kamen`; ordinals are four-digit, one-based. Each frame descriptor references one relative path and either a standalone file or atlas page plus region. Production output goes under the character ID. Never import from `reference/characters/` or editable source directories.

## 8. Manifest schema and importer

UTF-8 JSON, schema `shinchan-character-art/v1`. Every animation has a unique name, action, direction, positive FPS, loop flag, declared count, and a contiguous list of one-based frame indexes. Frame descriptors are either `{ "index": 1, "file": "frames/walk/se/shinchan_walk_se_0001.png" }` or `{ "index": 1, "atlas": "atlases/walk/shinchan_walk_p001.png", "region": [0, 0, 768, 768] }`. Atlas pages can be split without bound; region coordinates are source pixels. PNG cells/pages retain original dimensions. Relative paths must not escape manifest directory.

Minimal manifest shape (values are examples of format only, not artwork or scale approval):

```json
{
  "schema": "shinchan-character-art/v1",
  "character_id": "shinchan",
  "revision": "draft-01",
  "approval_status": "draft_reviewed",
  "provenance": {"artist": "Artist or studio", "source_license": "recorded status"},
  "canvas": {"frame_width": 768, "frame_height": 768, "channels": "RGBA8 straight alpha"},
  "pivot": {"x": 384, "y": 672},
  "world_scale": 0.5,
"direction_order": ["e", "se", "s", "sw", "w", "nw", "n", "ne"],
  "animations": [{
    "name": "idle_s", "action": "idle", "direction": "s",
    "frame_count": 1, "fps": 6, "loop": true,
    "frames": [{"index": 1, "file": "frames/idle/s/shinchan_idle_s_0001.png"}]
  }]
}
```

Run from the project root:

```text
godot --headless --path . --script res://tools/import_character_manifest.gd -- <manifest.json> <output-dir>
godot --headless --path . --script res://tools/import_character_manifest.gd -- <manifest.json> <preview-output-dir> --preview-draft
```

`--preview-draft` accepts only `draft_reviewed` or `approved`; it creates resources whose status is preserved. Without that flag, only `approved` passes. Importer sorts animation names and frame indexes before generating `SpriteFrames`, so JSON ordering does not change output sequence. Both `.tres` resources and a JSON report are generated under `<output-dir>/<character_id>/`. Output is staged and promoted as a bundle with rollback on promotion failure. A successful import does not indicate visual acceptance.

## 9. Acceptance checks

**Automated:** supported schema/ID/status; provenance; valid dimensions and anchor; safe relative paths; lossless RGBA8 decode; exact standalone frame dimensions; in-bounds, non-overlapping atlas cells matching frame size; unique animation names; contiguous indexes; positive FPS; canonical directions; deterministic animation/frame ordering and report; required locomotion clips validated by `CharacterArt`. When a manifest supplies SHA-256 entries, every entry must be a lowercase 64-character digest for a declared asset and match the source file. Every runtime PNG in an approved manifest must have a digest. Draft preview manifests may omit hashes, but any supplied hash is checked.

**Human review:** likeness and silhouette against owner references; face, colors, hair, outfit and personality; Shiro's white outline on light/dark backgrounds; Action Kamen armor/emblem; transparent-edge quality at 100%; planted contacts and loop closure; no frame scale drift; transitions and responsiveness at gameplay zoom; lineup and world scale. Automation never substitutes for this review.

The current asset milestone remains **not verified**. No generated placeholder artwork is part of this pipeline.
