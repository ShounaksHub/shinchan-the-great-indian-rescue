# World and environment design plan

The setting is an original, culturally researched Indian adventure. Do not use the rejected inaccurate India map. The Kolkata image is one unapproved static concept plate, not level art. A separately labeled engineering-only route scene now provides connected lane/courtyard/shop navigation, collision and traversal fixtures. It is not an authored or culturally reviewed environment and does not pass the production environment gate.

## Kolkata vertical-slice layout

Design a fictional, compact North Kolkata neighborhood route, not a map claim: lane start → tea/snack frontage and small market interaction → courtyard/house interior or gated passage → clue/puzzle pocket → encounter space → rescue access. Provide at least two short loops/alternate paths only if they improve navigation. Establish clear landmarks, readable walkable ground, foot-based y-sorting and occluder boundaries. Real architectural details, signage, dress, food and local language require appropriate reference/review; avoid token motifs. No actual geographic location claim without verified source.

## Construction

Use a hybrid of large hand-painted art plates, reusable props and tile-backed hidden collision/navigation. Do not let terrain grid show. Separate art layers: distant backdrop, walkable surface, ground decals, interactive props, actors, foreground occluders, weather/FX. Split interiors as authored scenes with controlled transitions. Record world coordinates consistently and use polygons for collision independent of painted pixels. Navigation polygon must match physical walkable space and include narrow-path tests.

Better Terrain is only an editor/tool candidate for hidden structural tiles, not a visual art solution. Native TileMapLayer is fallback. Do not adopt before an artist builds a representative tile set and Godot 4.6.3 regression-scene import passes.

## Rendering/weather scope

Vertical slice first: coherent light direction, restrained ambient color, simple baked/contact shadows, authored rain state only if chapter calls for it. Avoid postprocess by default. Later effects: PointLight2D/LightOccluder2D, GPUParticles2D, shaders for puddle/rain/wind, native audio. The cited GDQuest shader repository separates MIT code from CC-BY-NC-SA artwork; only reuse code after file-level license and commercial intent review; do not include demo art in distributable build.

Weather reference repository currently requires Godot 4.7 in README, while project is 4.6.3. Plan is study only; no addon use unless a tagged 4.6 build is actually tested. Its full-screen shader and procedural stylization could conflict with painterly direction; evaluate only individual techniques.

## Chapter content production

Every region brief must identify cultural source/reviewer, architecture/material palette, walkable route, interiors, landmarks, props/interactables, hazards, lighting/weather, civilians, audio, collision/nav, performance target, rights and acceptance screenshots. Chapter expansion follows approved Kolkata benchmark. Rajasthan/Delhi/Mumbai/Kerala/Hyderabad/Himalaya/Assam are proposed settings, not factual map routes. Accurate geographic data/source and applicable Indian mapping/legal review required before any map UI.
