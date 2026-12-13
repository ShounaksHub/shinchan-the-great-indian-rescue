![Shinchan: The Great Indian Rescue](docs/readme/hero-banner.svg)

A 2D story-driven action-adventure game in **Godot 4.6.3**, following Shinchan, Shiro, and Action Kamen across India starting from a North Kolkata neighborhood. The current main scene is a clearly labeled **engineering-only Kolkata route prototype**: connected lane, courtyard and shop interior traversal with native collision/navigation and switch/door interactions. It contains no production character or environment art.

| Movement Lab (historical engineering capture) | Kolkata Lane Concept (`1672×941` unapproved plate) |
| :---: | :---: |
| ![Real Godot Movement Lab capture](docs/readme/movement-lab.gif) | ![North Kolkata lane concept pan](docs/readme/kolkata-preview.gif) |
| `scenes/tests/movement_lab.tscn`: L-corner slide, 50 px corridor, pause menu | `assets/environments/kolkata_lane_bg.png`: static unapproved concept plate |

## What's built vs. what's blocked

- **Movement & camera (`scripts/actors/player_controller.gd`, `scenes/actors/player.tscn`):** Free 8-direction `CharacterBody2D` (`walk 240`, `sprint 360` px/s), `r=16` ground foot collider, wall sliding, `3200×1800` camera bounds, and focus-loss auto-pause.
- **Character art importer (`scripts/actors/character_manifest_importer.gd`, `tools/import_character_manifest.gd`):** Imports exact-size RGBA8 frames or atlas regions into `SpriteFrames`, separating `--preview-draft` reviews from approved 24-clip production builds.
- **Automated suite (`tools/check.ps1`):** 96 Godot engine/physics checks, 24 manifest importer checks, 2 Python reference-inventory tests, headless boot, and the expected negative exit-code probe. The original 112 combined checks remain preserved; 10 route checks were added.
- **Route prototype (`scenes/world/kolkata_engineering_route.tscn`):** sustained input-driven street traversal, a switch-controlled collision gate, a pushable test fixture, navigation path query and shop interior entry/exit. All geometry and the actor marker are explicitly development fixtures; North Kolkata appearance, cultural detail and environmental art remain unreviewed.
- **Open blockers (`docs/known-issues.md`):** No approved character animation art, Shiro AI, production movement/feel acceptance, authored environment art, combat, or human playthrough. The nine owner references remain references only.

![Cast and Kolkata vertical slice motifs](docs/readme/squad-divider.svg)

## Controls

`WASD` / arrows move, `Shift` sprints, and `Esc` pauses/resumes. `J` (attack), `K` (special), `L` (dodge), `E` (interact), `Q` (Shiro), `R` (Action Kamen), `Tab` (journal), and `M` (chapters) are bound in `scripts/core/input_bindings.gd` and reserved for upcoming phases.

## Run & verify (Windows x86_64)

Download **Godot 4.6.3 stable standard** from the [official archive](https://godotengine.org/download/archive/4.6.3-stable/) and extract it into `.tools/godot/` (or pass `-Godot` to `tools/check.ps1`):

```powershell
# Import and launch the engineering route (project main scene)
& '.tools/godot/Godot_v4.6.3-stable_win64_console.exe' --headless --path . --editor --import
& '.tools/godot/Godot_v4.6.3-stable_win64.exe' --path .

# Run 122 regular checks + expected negative failure probe
powershell -NoProfile -ExecutionPolicy Bypass -File tools/check.ps1 -ProbeFailure

# Capture movement-lab and engineering-route screenshots into evidence/
& '.tools/godot/Godot_v4.6.3-stable_win64_console.exe' --path . --script res://tests/render_smoke.gd
```

## Docs & project files

Read [brain.md](brain.md) for the full design baseline (story arc, cast abilities, and chapter progression). Detailed engineering records live in [docs/progress.md](docs/progress.md), [docs/testing.md](docs/testing.md), [docs/art-bible.md](docs/art-bible.md), [docs/asset_requirements.md](docs/asset_requirements.md), [docs/asset-register.md](docs/asset-register.md), [docs/decisions.md](docs/decisions.md), and [docs/known-issues.md](docs/known-issues.md).

Restricted owner references (`reference/characters/`), `.tools/`, `.godot/`, and `evidence/` logs are excluded by `.gitignore`.
