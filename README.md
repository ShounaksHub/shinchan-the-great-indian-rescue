<div align="center">
  <img src="docs/readme/hero-banner.svg" alt="Shinchan: The Great Indian Rescue — Godot 4.6.3 Movement & Art-Pipeline Lab" width="100%" />
</div>

<br />

> **Real status check:** This repository is currently an **engineering movement & character-import lab** in **Godot 4.6.3** — not a finished chapter or playable RPG yet. Approved character sprites and layered Kolkata gameplay maps are still pending owner review (see [brain.md](brain.md) and [docs/progress.md](docs/progress.md)).

Shinchan, Shiro, and Action Kamen are heading into a hand-drawn 2D action-adventure set across India — starting in a weathered North Kolkata lane where a night-carnival **Golden Action Kamen Card** tears open dimensional gateways and scatters the family and Kasukabe friends. Right now, this repo builds the **physics, input, camera, character-manifest pipeline, and automated verification foundation** so the real art drops straight into a tested rig.

---

## Live Lab & Kolkata Concept Preview

<table>
  <tr>
    <td width="53%" align="center" valign="top">
      <img src="docs/readme/movement-lab.gif" alt="Animated Movement Lab simulation showing L-corner wall sliding and 50px corridor traversal" width="100%" />
      <br />
      <sub><b>Engineering Movement Lab</b> (<code>scenes/tests/movement_lab.tscn</code>) — 60 Hz <code>CharacterBody2D</code>, 8-sector facing, L-corner wall slide, and 50 px corridor clearance.</sub>
    </td>
    <td width="47%" align="center" valign="top">
      <img src="docs/readme/kolkata-preview.gif" alt="Animated pan across the North Kolkata lane concept art plate" width="100%" />
      <br />
      <sub><b>North Kolkata Concept Plate</b> (<code>assets/environments/kolkata_lane_bg.png</code>) — 1672×941 unapproved WIP concept showing tea stall, cycle rickshaw, and banyan canopy.</sub>
    </td>
  </tr>
</table>

---

## What Works Today vs. What's Next

| Area | Current Reality | Source of Truth |
| :--- | :--- | :--- |
| **Top-Down Movement** | Free 8-direction `CharacterBody2D` (`walk 240`, `sprint 360` px/s), `r=16` foot collider, L-corner wall sliding, 50 px passage clearance | [player_controller.gd](scripts/actors/player_controller.gd) |
| **Input & Pause** | Idempotent logical + physical `InputMap`, modal suppression, keyboard-navigable Pause menu, focus-loss auto-pause | [input_bindings.gd](scripts/core/input_bindings.gd) |
| **Camera Rig** | Physics-synced `Camera2D` with smoothing and `3200×1800` lab bounds (no init override warnings) | [player.tscn](scenes/actors/player.tscn) |
| **Character Importer** | Staged JSON manifest validator & CLI (`--preview-draft` vs. strict 24-clip production gate), pixel-exact `SpriteFrames` | [character_manifest_importer.gd](scripts/actors/character_manifest_importer.gd) |
| **Automated Gate** | **90 checks passing** (`79` engine physics/lab + `9` manifest importer + `2` Python reference checks) + negative exit-code probe | [tools/check.ps1](tools/check.ps1) |
| **Production Art** | **Blocked** — 9 owner reference stills verified; clean turnarounds & animation sheets still required | [docs/asset-register.md](docs/asset-register.md) |
| **Kolkata Vertical Slice** | Static unapproved concept plate integrated in preview scene; walkable layers, Shiro AI, combat & dialogue are upcoming | [docs/known-issues.md](docs/known-issues.md) |

---

## Engine & Character Art Pipeline

<div align="center">
  <img src="docs/readme/architecture-card.svg" alt="Engine and character art pipeline diagram" width="100%" />
</div>

Character sprites are intentionally decoupled from physics: [scenes/actors/player.tscn](scenes/actors/player.tscn) separates the `r=16` foot collider from an empty `Visual` anchor, while [tools/import_character_manifest.gd](tools/import_character_manifest.gd) validates frame dimensions, foot pivots, FPS, and approval status before generating `SpriteFrames`.

---

## Controls (Lab & Reserved Baseline)

| Keys | Action | Status |
| :--- | :--- | :--- |
| `W A S D` / `Arrow Keys` | 8-direction movement (normalized diagonals) | **Active in Lab** |
| `Shift` | Sprint (`360 px/s` vs `240 px/s` walk) | **Active in Lab** |
| `Esc` | Pause / Resume (also triggers on window focus loss) | **Active in Lab** |
| `J` / `K` / `L` | Primary attack / Special / Dodge | Bound, reserved |
| `E` / `Q` / `R` | Interact / Shiro command / Action Kamen assist | Bound, reserved |
| `Tab` / `M` | Journal / Chapter select | Bound, reserved |

---

## The 10-Chapter Rescue Arc

<div align="center">
  <img src="docs/readme/campaign-route.svg" alt="10-chapter story progression tickets from Kolkata to the Dimensional Fortress" width="100%" />
</div>

The vertical slice focuses on **Kolkata first** (Prologue & Chapter 1: rescuing Masao while establishing Shinchan's slapstick movement, Shiro's scent/dig companion loop, and Action Kamen card assists) before expanding into the full multi-city rescue campaign documented in [brain.md](brain.md).

---

## Running & Verifying Locally

**Requirements:** Windows x86_64 and **Godot 4.6.3 stable standard** (no `.NET` or export templates required). Download from the [Godot 4.6.3 archive](https://godotengine.org/download/archive/4.6.3-stable/) and extract under `.tools/godot/` (or pass `-Godot` to `tools/check.ps1`).

### Launch the Movement Lab

```powershell
& '.tools/godot/Godot_v4.6.3-stable_win64_console.exe' --headless --path . --editor --import
& '.tools/godot/Godot_v4.6.3-stable_win64.exe' --path .
```

### Run the Full Automated Verification Suite

```powershell
# Runs fresh import, 79 engine physics checks, 9 manifest importer checks,
# 2 Python reference-inventory tests, headless boot, and negative failure probe:
powershell -NoProfile -ExecutionPolicy Bypass -File tools/check.ps1 -ProbeFailure

# Or point to a separately installed Godot 4.6.3 console binary:
powershell -NoProfile -ExecutionPolicy Bypass -File tools/check.ps1 -Godot 'C:/path/to/Godot_v4.6.3-stable_win64_console.exe'
```

### Capture Rendered Display Smoke Screenshots

```powershell
# Requires a real display; writes 720p & 1080p captures to ignored evidence/
& '.tools/godot/Godot_v4.6.3-stable_win64_console.exe' --path . --script res://tests/render_smoke.gd
```

---

## Documentation Index

- **[brain.md](brain.md)** — Persistent project vision, story premise, character roster, and engineering rules
- **[docs/progress.md](docs/progress.md)** — Milestone log, rendered capture notes, and phase gates
- **[docs/testing.md](docs/testing.md)** — Automated checks, manual review checklist, and verified results
- **[docs/art-bible.md](docs/art-bible.md)** & **[docs/asset_requirements.md](docs/asset_requirements.md)** — Character style rules, frame sizing, and JSON manifest contract
- **[docs/asset-register.md](docs/asset-register.md)** & **[docs/known-issues.md](docs/known-issues.md)** — Asset provenance and open blockers

> **Note on restricted assets:** Owner-supplied character reference images belong in `reference/characters/` (excluded from Git and Godot imports via `.gitignore` and `.gdignore`). Engine caches, `.tools/`, and `evidence/` logs are likewise untracked.
