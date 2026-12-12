# Character production contract — 2026-12-12

brain.md section 2 is authoritative. All dimensions below are **engineering proposals pending actual references and owner review**, not approved character proportions.

## Delivery order

1. Verify all nine references and inspect the high-resolution originals; dimensions and hashes are in reference-verification.json.
2. Shinchan, Shiro, Action Kamen model sheets: front/rear, both profiles, both front/rear three-quarter views, neutral expressions and shared size lineup. Do not mirror asymmetric designs automatically.
3. Review identity, silhouette, palette, outline and relative height against references. Record owner approval and exact revision.
4. Produce idle/walk/run sequences, then review foot contact, identity consistency, alpha, silhouette and loop transitions in the lab.
5. Interaction and story/combat animation sets follow only after this gate.

## Initial import specifications

| Character ID | Proposed PNG frame | Proposed foot anchor | World scale | Status |
|---|---|---|---|---|
| shinchan | 512 × 512 | (256, 448) | 0.5 | Missing art / pending scale test |
| shiro | 512 × 512 | (256, 448) | 0.5 | Missing art / draw smaller within shared canvas |
| action_kamen | 512 × 768 | (256, 704) | 0.5 | Missing art / relative height unapproved |

Use lossless transparent RGBA PNG, fixed canvas and ground-contact pivot within each character. Preserve editable art separately. One world unit is one pixel at camera zoom 1; 1920 × 1080 logical viewport, default window 1280 × 720. Actual apparent height must come from the approved lineup, not canvas dimensions. Proposed idle: 4 frames at 6 FPS; walk: 8 at 12 FPS; run: 8 at 16 FPS. These counts/FPS require visual and movement tuning; the validator permits revisions.

Name sequences `<character>/<state>/<direction>/<character>_<state>_<direction>_<0001>.png`. Directions: n, ne, e, se, s, sw, w, nw; screen +Y is south. SpriteFrames animations: `idle_s`, `walk_ne`, etc. All 24 locomotion clips are required by the initial eight-facing contract. Any four-facing adaptation requires an explicit reviewed mapping; missing clips are errors, never silent mirroring.

## Godot import hook

Import PNGs with linear filtering and no lossy compression. Build a SpriteFrames resource using fixed-sized textures (AtlasTexture regions are supported); set FPS and looping. Create a Resource using `scripts/actors/character_art.gd`, fill character ID, source/provenance, dimensions, pivot, scale, SpriteFrames and approval status. Run `validate(false)` for drafts; `validate(true)` also requires approval status. Approval is a documented human decision, not something code can infer.

Attach `scripts/actors/character_visual.gd` to an AnimatedSprite2D under the actor's Visual node, assign the art Resource, and connect the controller's `presentation_changed` signal to `update_presentation`. Remove the lab marker only in the art-preview variant. `centered=false`, offset `-foot_anchor`, uniform world scale and no automatic flip preserve the feet origin. Do not attach debug markers to production scenes.

Tests use a synthetic 8 × 8 gradient texture solely to exercise the import contract. It is not saved as runtime character art. Validation checks completeness/dimensions/pivots/FPS/loop flags/provenance; visual alpha quality, likeness, gait, jitter and palette still require rendered review.

## Approval record

No model sheets, sprite frames, palette, scale lineup or character animation approved. The supplied priority images have white backgrounds and limited angles; Shiro appears mainly within a composite. No clean turnarounds are available. A rough cutout would risk damaging white character edges; automatic anime segmentation model `isnet-anime.onnx` is not present in the local rembg cache. Do not use the static references directly as sprites. Create a professional vector/painted redraw from inspected references with explicit design review, then animate; source/model-sheet fidelity requires human art QA. Image generation was used only for the Kolkata environment plate, not characters. Its output is not claimed to be character art.
