# brain.md — Shinchan: The Great Indian Rescue

> **Project brain / persistent engineering context**  
> Version: 0.9 | Status: importer hardening verified; native input implemented; engineering-only Kolkata route tested and committed locally; production artwork/review gates remain blocked | Platform: Windows first
> This file is the canonical starting brief for every coding agent working on this project. Keep it current as implementation progresses. It is not evidence that any feature has been implemented.

## 0. Read this first — instructions for the coding agent

We are developing a complete, enjoyable, story-driven Shinchan fan-game in stages. The owner wants a premium 2D game with recognizable, anime-accurate characters and detailed Indian environments, not a pixel-art demo, block-based prototype, generic AI-generated game or reskinned combat template. A 3D edition using proper models may follow later; do not start it now.

- Read this file, inspect the repository and determine the actual implementation status before changing anything.
- Treat the owner's character references, 2D direction, India setting, rescue premise, Shiro/Action Kamen partnership and incremental development process as core requirements.
- The title, plot details, campaign locations, control bindings, technology choices and numerical targets are the currently accepted design baseline, subject to practical testing and owner-approved revisions. Do not silently change the creative direction.
- Work on the next unfinished phase, not the entire campaign at once. Prefer a playable, tested vertical slice to a huge collection of unfinished systems.
- Make real code, scenes, assets, integrations and tests. Do not return only plans. Do not represent mocks, placeholders, simulated test output or missing assets as finished work.
- If an asset or engine dependency is unavailable, record the blocker, build the parts that can be built, and clearly label any temporary placeholder. A placeholder can support engineering but cannot pass visual acceptance.
- Use tools available in the actual environment; do not claim to run an editor, export, test or inspect an image if you have not done so. Never fabricate files, screenshots, citations, commits or performance results.
- Do not overwrite existing work or delete user assets without cause. Keep changes scoped and reviewable; use version control and small coherent commits if authorized.
- At each milestone: inspect → plan → implement → run → test → fix → retest → review → update project records. Stop at the agreed phase gate; report unresolved issues honestly. Do not run unbounded loops or make unrelated edits.
- Do not promise perfection, 100/100 quality, or release readiness without evidence. Escalate creative decisions that materially change the game and continue independent work where possible.

### 0.1 Requirement status legend

- **CORE:** explicitly stated by owner or central to the accepted plan.
- **BASELINE:** accepted planning direction, adjustable with evidence and owner agreement.
- **PROPOSED:** engineering/design defaults added for implementation; not independently approved.
- **VERIFY:** factual or canon detail requiring reliable source verification before production use.
- **NOT STARTED:** no implementation evidence was available when this file was created.

## 1. Product vision

| Item | Direction |
|---|---|
| Working title | Shinchan: The Great Indian Rescue |
| Genre | Story-driven action-adventure RPG, exploration, comedy and puzzles |
| Core fantasy | Play inside a new Shinchan movie set in India |
| Player | Shinchan, with Shiro as persistent companion and Action Kamen as a superhero ally |
| Goal | Rescue missing friends and family and defeat returning movie antagonists |
| Camera | Three-quarter top-down / oblique 2D, with free movement rather than grid steps |
| Combat | Real-time, readable, family-friendly slapstick combat; tactical companion abilities |
| Visual target | High-definition hand-drawn/cel-style characters against richly detailed Indian environments |
| Initial platform | Windows desktop, keyboard; controller support desirable |
| Later platforms | Android after desktop stability; separate future 3D edition |
| Full campaign ambition | 12–18 hours and potentially 30+ boss encounters, not a launch MVP commitment |
| First playable target | A polished 20–30 minute Kolkata vertical slice |
| Business model | No monetization in prototype; rights clearance required before distribution |
| Multiplayer | Out of initial scope |

Reference feeling: exploration accessibility of Pokémon FireRed, but without its pixel art, grid-locked movement or turn-based combat. Existing Shinchan adventure games, hand-painted adventure games and top-down action RPGs are inspiration only; do not copy their maps, assets, scripts, UI or music.

### 1.1 Design pillars

1. **Authentic characters:** recognizability matters more than exaggerated graphical realism. Shinchan must look like Shinchan.
2. **Believable India:** culturally grounded neighborhoods, streets, homes, markets, weather, landscapes and people, not a generic city with decorative Indian motifs.
3. **Comedy plus adventure:** humor, small everyday interactions, emotional rescues and memorable boss encounters.
4. **Companion teamwork:** Shiro and Action Kamen matter to the story and gameplay; they are not decorative followers.
5. **Meaningful progression:** rescues grant abilities or open new paths, and boss encounters test skills learned during exploration.
6. **Polish first:** responsive controls, coherent artwork, strong feedback, readable action and reliable saves before increasing content volume.

## 2. Art bible and supplied reference assets

### 2.1 Reference inventory

The owner supplied nine image files in the design conversation. These are reference images, not production sprite sheets. If they are not present in the repository, obtain them from the owner rather than inventing a new visual baseline. The original attachment names are preserved below to make matching easier. The coding agent should inspect the actual images rather than rely only on these descriptions.

| Original filename | Subject / reference purpose |
|---|---|
| `image(2).webp` | Shinchan, full-body, red shirt, yellow shorts, waving |
| `image(3).webp` | Misae/Mitsy, full-body pose, pink top and blue trousers |
| `image(5).webp` | Hiroshi/Harry, upper-body pose, blue top and stubble |
| `image(6).webp` | Shinchan and Shiro together, size relationship and leash |
| `image(7).webp` | Action Kamen and Shinchan, costume and scale contrast |
| `image(8).webp` | Himawari, orange curls, yellow outfit and bib |
| `image(9).webp` | Shinchan, Shiro and friends on amusement-park stairs, group proportions and rich background |
| `image(10).webp` | Family, friends and supporting adults in group portrait |
| `image(20261212-120341).webp` | Five Kasukabe friends together, outfit and silhouette reference |

Suggested location for owner-provided references: `reference/characters/`. Keep raw references separate from runtime assets. Record provenance and rights in `docs/asset-register.md`. Do not bundle these source images in a public build or assume they are licensed for redistribution.

### 2.2 Character style rules — CORE

- Preserve the anime silhouette, face geometry, relative body proportions, hairstyle, eyebrows, eyes, clothing and characteristic expressions of each reference. Do not turn them into realistic humans, generic chibi characters, 3D plastic dolls or pixelated sprites.
- Shinchan: oversized asymmetric cheek/head outline, black cropped hair, bold eyebrows, black circular eyes with white highlights, red shirt, yellow shorts, white socks, yellow shoes. Preserve his distinctive shape in profile and rear views.
- Shiro: white rounded dog, floppy ears, small black eyes and nose, short legs, blue collar where appropriate. Keep his scale consistent relative to Shinchan.
- Action Kamen: blue helmet and suit, yellow eye shapes, green torso armor, white shoulder details, red gloves/boots and recognizable belt. Maintain human/superhero height contrast.
- Misae: angular face and brown hair silhouette, pink/blue reference outfit. Hiroshi: tall, angular face, dark wavy hair, beard stubble. Himawari: curled orange hair, infant proportions and yellow reference outfit.
- Kazama, Nene, Masao, Bo-chan and the teachers/principal must remain individually recognizable in silhouette, color and personality. Confirm exact character turnarounds and outfits from approved references before production.
- Avoid changing a character's face or body scale between sprite frames, cutscenes and dialogue portraits. Use an approved model sheet and shared palette.
- Keep expressive poses, but do not exaggerate or introduce inappropriate content involving child characters. Combat is comedic and non-graphic.

### 2.3 Environment direction — CORE

Detailed, semi-realistic hand-painted 2D environments with an anime-compatible color palette and perspective. Use irregular building shapes, believable material textures, small architectural details, varied road edges, trees and layered props. Characters remain crisp and readable against the scenery.

- No visible grid, block-based terrain, flat geometric proxy characters, low-resolution pixel art, generic neon cyberpunk look or excessive bloom.
- Layer backgrounds, walkable surfaces, ground decals, interactive props, occluding foregrounds and effects. Use y-sorting and defined character foot anchors.
- Use grounded local architecture, realistic object scale, contact shadows, restrained ambient lighting and coherent light direction. Weather, moving vegetation, crowds, vehicles, puddle reflections, time-of-day and cloth motion are later features, not prerequisites for the first movement demo.
- Use readable silhouettes, natural saturation and restrained visual effects. Avoid visual clutter, inconsistent line weights, warped objects, arbitrary gradients and text rendered into art by generation tools.
- A modular tile/scene workflow is allowed internally for collision, map construction or performance; it must not produce a visibly blocky world.
- Target crisp 1080p presentation as a provisional baseline. Choose consistent world pixels-per-unit, camera zoom and sprite resolution after an in-engine scale test. Prefer transparent lossless PNGs or suitable vector source where useful; retain editable source art separately.

### 2.4 Character asset pipeline — PROPOSED

1. Establish one approved model sheet per priority character: front, back, left/right profile and three-quarter views, neutral expression and size comparison.
2. Select the world scale, pivot at ground contact, color palette, outline thickness and consistent lighting.
3. Build animation sheets or frame sequences for idle, walk, run, interact, hurt, dodge, attack, special, victory and story reactions as relevant. Shiro additionally needs follow, sniff, dig, bark, fetch and sit. Action Kamen needs beam, shield and arrival/departure animations.
4. Support eight-direction movement; four or eight drawn facing sets depending on quality and production budget. Only mirror frames if asymmetry and costume details remain correct. Use an explicit facing resolver and animation state priority.
5. Produce portraits and cutscene expressions using the same model sheet. Implement anchor points for effects, held items and collision offsets.
6. Validate alpha edges, frame alignment, feet contact, consistent size, loop transitions and silhouettes in-engine at normal gameplay zoom. No visible jitter, sliding feet or incorrect layer order.
7. Record asset IDs, source/license, dimensions, frames, pivot, animation FPS and approval status in an asset manifest. Do not invent finished assets or source credentials.

Minimum priority characters: **Shinchan, Shiro, Action Kamen**. Then the first chapter NPCs and boss, then remaining cast.

## 3. Story and campaign

### 3.1 Story premise — BASELINE (original fan-game plot, not film canon)

Shinchan, his family and the Kasukabe friends travel to India for an international cultural festival. The opening is a normal, funny holiday: exploring the neighborhood, eating Indian food, sightseeing and getting into trouble.

At a night carnival, Shinchan wins a mysterious golden Action Kamen card. The card is connected to dimensional gateways. Higure Rakshas discovers it and opens a gateway, returning multiple movie antagonists to the world. The villains split up across India, kidnap or trap Shinchan's family and friends, and drain most of Action Kamen's powers during the initial confrontation.

Shinchan wakes the following morning with only Shiro beside him. Action Kamen contacts him through the card. They follow clues, rescue the missing people, recover powers and learn how to close the gateways. Shinchan wins through improvisation, courage, jokes and teamwork, not by becoming an invincible superhero.

Finale: confront the villain alliance at a fictional dimensional fortress; close the gateway; reunite the family and friends. Epilogue: return to Kolkata, complete side quests and free-roam.

Narrative tone: playful, heartfelt, adventurous, age-appropriate. The India setting is not a caricature. Dialogue should sound natural and character-specific, with optional regional-language phrases reviewed for accuracy. No copied movie scripts, dialogue recordings or copyrighted music.

### 3.2 Campaign outline

| Chapter | Proposed setting | Main objective |
|---|---|---|
| Prologue | Kolkata neighborhood | Holiday introduction and tutorial |
| 1 | Kolkata carnival and nearby streets | Rescue Masao; establish Shiro and Action Kamen mechanics |
| 2 | Old Delhi | Rescue Kazama |
| 3 | Rajasthan desert palace / fictional town | Rescue Nene |
| 4 | Mumbai | Rescue Hiroshi |
| 5 | Kerala forest / village | Rescue Bo-chan |
| 6 | Hyderabad | Rescue Misae |
| 7 | Himalayan mountain town (exact location TBD) | Rescue Himawari |
| 8 | Assam / Brahmaputra valley | Restore Action Kamen's full powers |
| Finale | Fictional dimensional fortress | Resolve the villain alliance and dimensional crisis |
| Epilogue | Kolkata | Reunion, optional quests and free-roam |

Chapter order is narrative progression, not a claim about the shortest or geographically logical travel route. Travel can use story transitions, rail journeys or dimensional mechanisms as appropriate; do not imply adjacent locations are physically close. Each region needs distinct architecture, environmental hazards, NPCs, music, local details and gameplay. Do not add states/cities merely to increase quantity.

### 3.3 India map — OWNER CORRECTION / mandatory

**The earlier illustrated India map was incorrect and must not be reused, traced, or treated as a geographic reference.** No replacement geographic outline is supplied in this file.

- For the vertical slice, use a chapter list or a clearly fictional chapter-selection interface, not an invented India silhouette.
- For the full campaign, use accurate, appropriately licensed geographic data from authoritative sources. Verify the depiction against relevant official Indian mapping guidance and current applicable rules before release. Record source, date, license and projection. Do not assume open geographic datasets use the same boundary conventions.
- Verify the actual city coordinates, state/region labels, neighboring areas, and location of major geographic features. If showing real transport routes or distances, source those separately; never connect city pins with invented routes presented as real.
- Keep the fictional fortress in a separate dimension, not an invented political territory. Ensure map labels are readable, route information is accurate if shown, and geographic claims are distinguishable from fictional story navigation.
- Require owner review of the map before it is integrated into a release build. Use text-based chapter selection until this review passes.

## 4. Character roster and mechanics

| Character | Narrative role | Planned mechanic / ability |
|---|---|---|
| Shinchan | Primary player character | Slapstick butt attack, funny dance distraction, toy slingshot, dodge and interaction |
| Shiro | Persistent companion | Follow, track scents, sniff clues, dig, fetch, distract enemies |
| Action Kamen | Superhero ally; potentially playable in selected segments | Action Beam, shield, powerful limited attacks; powers restored through progression |
| Misae / Mitsy | Mother; rescue target | Comedic strong punch/defensive assistance |
| Hiroshi / Harry | Father; rescue target | Legendary smelly socks as non-lethal area distraction |
| Himawari | Baby sister; rescue target | Detect shiny objects, create distractions; no direct combat role |
| Kazama | Friend; strategist | Technology and logic puzzles |
| Nene | Friend | Rabbit doll gag attacks and puzzle assistance |
| Masao | Friend; first rescue target | Support, healing and moments of bravery |
| Bo-chan | Friend; explorer | Find unusual stones, identify hidden paths |
| Principal | Supporting adult | Rescue assistance and quests |
| Yoshinaga and Matsuzaka | Supporting teachers | Dialogue, missions and story assistance |

Names/aliases vary across dubs: choose one consistent player-facing naming convention later. Keep internal stable IDs independent of localized display names. Rescues unlock meaningful new options without making all characters mandatory combatants. Family and children are never subjected to graphic harm. Do not assign a combat role that contradicts the character solely for balance.

### 4.1 Companion design

Shiro should maintain a comfortable follow distance, navigate around obstacles, avoid blocking the player, catch up via offscreen recovery if truly stuck, and never softlock a quest. Suggested states: follow, wait, sniff, track, dig, fetch, distract, return, recovery. Use navigation with dynamic obstacle handling where practical, a command cooldown, clear visual/audio feedback and an explicit fallback for unreachable destinations. Keep companion actions deterministic enough to test.

Action Kamen initially communicates through the card and can offer limited assists. Restore powers through explicit story flags. An assist should have a visible meter/cooldown and telegraph its effect. It must not trivialize every boss. Full character switching is a later feature; implement only the first chapter assist initially.

## 5. Antagonist and boss design

The owner wants to fight the main villains from Shinchan movies. The following is the preliminary roster from the accepted plan, **not a verified exhaustive canon catalog**. Film titles, character romanizations, dub names, actual antagonist roles and later releases must be checked against reliable film sources before asset production. In particular, a possessed friend should be treated as a rescue encounter, not as an evil character. Boss mechanics and Indian locations are original game proposals.

| Candidate | Film association to verify | Proposed mechanics |
|---|---|---|
| Higure Rakshas (name/alias to verify) | Action Kamen vs. Leotard Devil / Masked Hero film | Portals, telegraphed energy attacks, final dimensional encounter |
| Anaconda | Buri Buri Kingdom | Transformation, arena traps and openings |
| Mr. Herb | Buri Buri Kingdom | Fast melee, readable counters |
| Makao and Joma | Henderland | Coordinated attacks, illusions, pattern puzzles |
| Snowman | Henderland | Ice hazards and freezing puzzles |
| Paradise King | Jungle adventure | Acrobatic combat and chase |
| Dr. Akamamire (romanization to verify) | Hot Spring Battle | Giant robot, weak points and environmental puzzles |
| Ken and Chako | Adult Empire | Memory puzzles and non-violent resolution rather than conventional damage-only combat |
| Sweet Boys' boss (identity to verify) | Glorious Yakiniku Road | Pursuit, escape and misdirection |
| Possessed Bo-chan | Spicy Kasukabe Dancers | Rhythm-based rescue; remove possession |

Before adding any boss: add an entry to `docs/villain-roster.md` with film title/year, canon name and aliases, role, credible source links, reference provenance, proposed setting, fight mechanics and status. Distinguish official film facts from original story. Do not assume every film has a conventional villain. Do not invent canon or claim an exhaustive roster before checking the films. Keep boss-to-chapter assignments open except the first chapter prototype antagonist role, which may use a verified movie villain or a clearly labeled original minion pending review.

### 5.1 Boss encounter requirements

Each major encounter needs a distinctive mechanic, a lesson or clue before the fight, readable wind-ups, dodge/counter opportunities, clear vulnerability windows, collision-consistent effects, difficulty tuning, safe arena boundaries, and a recovery/retry checkpoint. Use multiple phases only when they change the player's strategy. Provide non-damage or puzzle resolutions where appropriate. Never require frame-perfect inputs for story difficulty. Ensure player and companion cannot leave the arena in an inconsistent state. On victory, grant rewards and quest progress exactly once.

## 6. Gameplay specification

### 6.1 Core loop

Explore → talk to NPCs → investigate clues → use companion abilities → solve puzzles / fight enemies → rescue character → unlock ability / route → continue story.

Include small optional interactions (food stalls, games, funny dialogue, collectibles) so exploration is enjoyable without nonstop combat. Side quests must have a clear purpose and avoid excessive fetch loops. Story unlocks should be visible in a mission journal. Avoid grinding, paywalls and forced time-gated progression.

### 6.2 Movement, physics and camera

- Free eight-direction movement with normalized diagonal input; no grid snapping. Use consistent speed across frame rates, acceleration/deceleration and responsive input. Tune movement by playtest rather than hardcoding arbitrary feel claims.
- Use Godot `CharacterBody2D` and `move_and_slide()` for player/NPC movement in the fixed physics step. Use `StaticBody2D` or suitable static collision for walls, `Area2D` for triggers/hitboxes and `RigidBody2D` only for appropriate dynamic props. Never rely on visual sprite bounds alone for physical collision.
- Player collision should represent feet/body footprint in top-down space. Separate movement collider, hurtbox, attack hitbox and interaction area. Define collision layers/masks centrally (world, player, companions, enemies, player attack, enemy attack, interactable, trigger, props).
- Avoid tunneling on fast projectiles/dodges using appropriate swept queries or collision detection. Cap knockback velocities, avoid persistent overlap and avoid infinite push loops. Do not add platformer gravity to planar walking; use visual height/ground shadows for hops, with separate logic if needed.
- Dodge has bounded duration, cooldown/stamina cost and explicitly defined invulnerability windows. Prevent dodge through walls or quest barriers.
- Water, mud/slippery surfaces, throwable objects and destructible scenery are later mechanics with defined surface modifiers and reset behavior. Do not attempt a general-purpose fluid simulation.
- Smooth `Camera2D` follow, bounds, appropriate look-ahead, minimal optional shake, and no camera jitter. Ensure UI remains independent of camera transform. Camera perspective, character foot placement and environment scale must be consistent.

### 6.3 Combat and enemy AI

Use an explicit finite-state model for actors: idle/move, wind-up, active, recovery, dodge, hurt, defeated (and special states where needed). Define attacks in data with timings, hitbox geometry, damage/impact, knockback, cooldown, cost, cancel rules, sound and VFX. Default to non-lethal slapstick feedback and enemy defeat animations.

- One swing should not accidentally hit the same target every physics frame unless explicitly a multi-hit attack. Deduplicate using a unique attack instance and target ID.
- Telegraph enemy attacks with animation, sound and readable geometry. Hit windows should match visible animation, not arbitrary invisible timers.
- Enemies should perceive, approach, flank where appropriate, attack, recover, lose interest or return to their zone. Use controlled spawn budgets and avoid enemies stacking or attacking through walls. No unavoidable offscreen attacks.
- Stamina, health and special meters must clamp to valid ranges. Prevent simultaneous conflicting states, duplicate damage, death/reward races and input lock after cutscenes.
- Define default difficulty and an easier story mode; tune by testing. Do not claim balance from code inspection alone.

### 6.4 NPCs, puzzles, world interaction

Use proximity/facing-based interaction prompts with stable priority. Support conversations, quest state checks, local routines, obstacles, doors, clues and collectibles. NPC schedules are optional for later phases. Keep story-critical NPCs reachable during required quests and provide fallback if routines conflict. No quest may become impossible because a player enters an area in an unusual order.

### 6.5 Default input map (BASELINE)

| Input | Action |
|---|---|
| WASD / arrows | Move |
| J | Primary attack |
| K | Special ability |
| L | Dodge |
| E | Interact / confirm in world |
| Q | Shiro command |
| R | Action Kamen assist |
| Shift | Sprint |
| Tab | Inventory / journal |
| M | Map or chapter selection |
| Esc | Pause / back |

Implement through named Godot InputMap actions, not scattered hardcoded keys. Support rebinding eventually; menu navigation must work without a mouse. Provide input hints, pause, volume controls, reduced camera shake and readable subtitles. Add gamepad and touch profiles in later phases without rewriting game logic. Do not allow gameplay actions while a modal dialogue/menu owns input.

## 7. Technology and architecture

### 7.1 Stack — BASELINE

- Godot 4 stable, GDScript (typed where useful). Pin the exact engine version after inspecting local tools and official compatibility documentation. Do not assume a specific minor version.
- Desktop-first offline game, no backend, account system or external API required for the MVP.
- `AnimationPlayer` / `AnimatedSprite2D` / animation state logic; `NavigationRegion2D`/`NavigationAgent2D` as appropriate; native 2D lights and canvas layers when justified.
- Git version control, GUT or a compatible maintained Godot test framework, plus project-specific headless integration tests. Verify framework compatibility with the pinned engine before installation.
- Blender or equivalent for future 3D edition. Story IDs, localization, quest graphs, character stats, save semantics and gameplay rules should be reusable; 3D movement, assets, scenes and camera will require separate implementation. No premature cross-engine framework.

### 7.2 Proposed repository layout

Adapt to the existing repo; do not mechanically restructure working code.

```text
brain.md
README.md
project.godot
docs/
  architecture.md
  art-bible.md
  asset-register.md
  villain-roster.md
  story-bible.md
  decisions.md
  progress.md
  testing.md
  known-issues.md
reference/characters/          # owner references, distribution restricted
assets/
  characters/                 # sheets, portraits, approved runtime sprites
  environments/
  props/
  ui/
  audio/
  effects/
scenes/
  boot/
  ui/
  actors/
  companions/
  enemies/
  bosses/
  levels/kolkata/
  interactables/
  cutscenes/
scripts/
  core/
  actors/
  combat/
  ai/
  quests/
  dialogue/
  world/
  persistence/
  ui/
data/
  characters/
  abilities/
  encounters/
  quests/
  dialogue/
  items/
  localization/
tests/
  unit/
  integration/
  regression/
  fixtures/
tools/                         # asset validation, headless run scripts
```

Use `.gitignore` for Godot import/cache artifacts, local build exports, temporary test files and restricted raw references as appropriate. Avoid committing giant binary duplicates. Document clean setup and engine version. Only include dependencies with known licenses.

### 7.3 System boundaries

| System | Responsibility |
|---|---|
| Game/session state | Boot, title, new/continue, pause, transitions and active session lifecycle |
| Player controller | Input intent, movement, facing, animation state, interaction requests |
| Combat | Attack definitions, hit detection, damage/effects, cooldown and defeat events |
| Companion controller | Commands, navigation, recovery and quest-specific assistance |
| Enemy/boss controller | AI state, telegraphs, phase transitions and rewards |
| Quest service | Stable quest IDs, prerequisites, objectives, state transitions and journal |
| Dialogue/cutscenes | Localized lines, choices, triggers, skip and safe resume |
| World/level manager | Spawn points, checkpoints, scene loading and persistent world flags |
| Inventory/progression | Item IDs, ability unlocks, rewards, character availability |
| Save service | Serialization, schema versions, validation, recovery and migrations |
| UI/audio | Presentation, accessibility, feedback; never source of authoritative game state |

Use typed Resources or validated data files for reusable definitions; keep runtime mutable state separate. Signals can decouple systems, but avoid a global event bus for every trivial action. Autoload only stable cross-scene services. Avoid giant scripts, circular dependencies and deep singleton coupling. Give each entity stable IDs, not file-path/display-name identities.

### 7.4 Persistence and progression invariants

Save locally under `user://`, with versioned schema, chapter/quest/objective IDs, player checkpoint, inventory, unlocked abilities, boss/rescue flags and settings as appropriate. Use atomic replacement and backup/recovery; handle missing, truncated, incompatible and corrupted saves gracefully. Never overwrite a valid save on parse failure. Do not serialize live node references. Validate loaded data, clamp numeric values and migrate compatible older schemas.

Quest lifecycle: locked → available → active → completed; optional failed/retry state only where recovery is well-defined. Validate prerequisites and objective transitions. Boss defeat, rescue rewards and unlocks are idempotent. Cutscene skip and reload must produce the same resulting story state as normal completion. Checkpoints should not trap a player after defeat or mid-transition. Use deterministic test fixtures and seeded randomness when practical; no need to guarantee cross-platform bitwise determinism for the full physics engine.

## 8. Vertical slice — Chapter 1: The Missing Family

### 8.1 Scope and intended player experience

Build one compact interconnected Kolkata neighborhood with believable houses, tea stalls, sweet shops, rickshaws, playground and carnival. Make a few interiors accessible only if they serve a purpose. Use a fictional neighborhood inspired by Kolkata, not a claim of exact street geography. Prioritize dense meaningful content rather than a large empty map.

Proposed sequence (20–30 minutes including optional exploration, subject to playtest):

| Beat | Player action | Feature demonstrated |
|---|---|---|
| 1. Arrival | Wake up, talk to family, learn movement and interaction | Character art, animation, tutorial, dialogue |
| 2. Local holiday | Walk to shops and playground with Shiro; optional comic interaction | Exploration, NPCs, companion follow |
| 3. Carnival | Attend festival, receive the golden card | Quest progression, cutscene, item pickup |
| 4. Crisis | Gateway opens, family/friends vanish; Shinchan and Shiro regroup | Story transition, persistent world flags |
| 5. Investigation | Follow Shiro's scent trail, find a clue and contact Action Kamen | Tracking, journal, companion command |
| 6. First challenge | Learn attack/dodge and use environmental interaction against minions | Combat, AI, feedback, puzzle |
| 7. Boss encounter | Use learned mechanics and limited Action Kamen assist to overcome a distinct first boss | Boss state machine, telegraphs, checkpoints |
| 8. Rescue | Free Masao, unlock a support ability or story token, reveal next clue | Rescue reward, progression, save/load |
| 9. Chapter end | Recap, return to safe area, unlock chapter 2 marker | End screen, save, future content boundary |

First boss identity is not locked. Implement a small data-driven encounter, verify canon if using a film character, and approve its artwork before claiming final content. An original temporary minion is acceptable for engineering tests, explicitly marked as such. Do not implement thirty bosses before the core loop is fun.

### 8.2 Minimum playable acceptance gate

- Game launches from a clean setup, starts a new game, accepts movement, shows camera and collisions correctly, and exits without errors.
- Approved Shinchan and Shiro runtime sprites match references, with readable movement and interaction animation. Action Kamen appears consistently in the first chapter. Debug proxy art is not accepted as final art.
- A cohesive Kolkata environment has a navigable route, at least a small set of working NPCs/interactions, and a connected carnival or equivalent arena. No visible editor grids or placeholder blocks in the player-facing build.
- Player can follow the chapter from prologue to rescue with no console intervention, unreachable quest items, stuck companion, progression cheat or manual flag changes.
- Enemy combat is readable and reliable, Shiro performs at least one useful quest action, and Action Kamen assist participates in the encounter.
- Player can pause, resume, retry after defeat, save, quit and continue. Boss/rescue rewards cannot duplicate on retry or reload.
- Audio and UI are consistent, dialogue can be skipped safely, and basic accessibility settings work. No loud surprise effects by default.
- All critical tests pass; manual end-to-end evidence, visual review screenshots, performance measurements and remaining defects are documented. Time target is checked by actual playtest, not estimated from scene count.
- No next chapter marked complete until implemented and tested. A disabled chapter-2 preview must clearly indicate it is not yet playable.

## 9. UI, audio and experience quality

Menu: Continue (only if valid save exists), New Game, Settings, Exit; confirmation before destructive save overwrite. HUD: compact health/stamina, Shiro command readiness, Action Kamen charge, contextual objective, interaction prompt. Keep the screen mostly clear; do not mimic a mobile gacha UI. Dialogue portraits and expressive text boxes use consistent character art, skip/advance controls and readable typography. Quest journal shows actionable objective and relevant clue without exposing debug IDs. Inventory uses meaningful items, not dozens of filler categories.

Audio: original or properly licensed playful score, region-sensitive ambient sounds, footsteps by material, action telegraphs, interaction feedback and adjustable music/SFX/voice volumes. Avoid copying anime theme songs, film audio, performer voices or voice clones without permission. Use silence when no licensed asset exists and mark audio as pending.

Localization: start with English; structure dialogue data for later Hindi/Bengali and other languages, with Unicode-capable fonts, flexible text boxes, no hardcoded text embedded in backgrounds and sensible text expansion. Localized character names should be reviewed for consistency. Accessibility: scalable/readable UI, subtitles, remapping, optional reduced motion/shake/flashing, difficulty assistance and cues that are not solely color-based. Android touch controls and safe areas are later milestones.

## 10. Testing, QA and performance

### 10.1 Test strategy

Use automated tests for rules and regression, headless integration tests for scene/quest flows, and real rendered/manual tests for visual quality and feel. Do not use a mocked engine test as sole proof of actual gameplay. Pin dependencies and document exact commands in README. Where supported by the installed Godot version, a starting point for import validation is:

```sh
godot --headless --path . --editor --import
```

Configure the actual test runner and smoke-test entrypoint before documenting commands; confirm they return meaningful nonzero exit codes on failure. Use timeouts and proper teardown. Do not claim these tests have been run yet.

| Area | Required coverage |
|---|---|
| Build/import | Clean import, missing dependencies/assets, scene load, script parse errors, no invalid resource paths |
| Input | Movement in all directions, normalized diagonal speed, rebinding where implemented, focus, pause and modal input ownership |
| Movement/physics | Wall/corner collision, narrow passages, slopes/surfaces if relevant, dodge near walls, overlap recovery, camera bounds, consistent behavior at varied frame rates |
| Animation | State transitions, facing, attack timing, sprite alignment, feet contact, no stuck or missing frames |
| Combat | Hit/miss, active window, one-hit deduplication, cooldown, invulnerability, damage clamp, death/retry, projectile/wall interaction, no duplicate rewards |
| Enemy AI | Perception, pathing, attack telegraphs, recovery, return, unreachable targets and stable multi-enemy behavior |
| Shiro | Follow distance, blocked routes, command cooldown, scent/dig action, scene transition, recovery, no quest softlock |
| Action Kamen | Locked/unlocked behavior, limited charge, assist effect, duplicate activation prevention and persistence |
| Quest logic | Prerequisites, valid and invalid transitions, unusual ordering, repeat interaction, clue pickup, rescue and reward idempotence |
| Dialogue/cutscene | Advance, skip, pause/resume, repeated interaction, control restoration, state equivalence after skip |
| Save/load | Round trip, restart, older schema where supported, missing/corrupt/truncated files, backup recovery, invalid checkpoint and repeat boss rewards |
| UI/accessibility | Keyboard focus, resolution scaling, text overflow, pause, settings persistence, readable contrast, reduced effects |
| Asset QA | Correct referenced files, transparent edges, alpha/pivot consistency, missing animation frames, manifest/provenance and license status |
| End-to-end | Fresh game through Masao rescue; quit/reload before and after boss; retry after defeat; skip dialogue; replay with alternate movement order |
| Performance | Frame times, memory, loading, object/node counts, AI budget, repeated scene transitions and extended play |

### 10.2 Performance targets — PROPOSED, not measured

Aim for smooth 60 FPS at 1920×1080 on a documented representative desktop (hardware TBD); 16.7 ms is the frame-time budget, not a guaranteed result. Track median and 95th-percentile frame times, memory, stutters and load times in representative scenes. Preserve game speed and stable collision behavior under reduced rendering FPS. Profile before optimizing; use reasonable texture sizes, atlases where appropriate, culling, limited active NPC counts, and object pooling only where measured allocation pressure justifies it. Do not impose a minimum hardware spec until tested.

### 10.3 Visual acceptance checklist

- Compare actual in-engine screenshots against approved reference/model sheets, including front/side/rear views at normal gameplay zoom.
- Check character proportions, outfits, line quality, facial identity, color, relative scale and frame consistency.
- Check collision against feet/ground, shadows, y-sort, foreground occlusion, transitions, clipping and scene boundaries.
- Inspect Indian environment details for accuracy and avoid repetitive asset stamping, fake text, warped geometry or generic scenery.
- Verify that UI does not overlap characters, objectives or interaction prompts; inspect multiple window sizes.
- Record actual screenshots/videos and a dated reviewer decision. A rendered concept image is not a screenshot of a functioning game.

### 10.4 Definition of done for each phase

All scoped features implemented; relevant automated tests pass; at least one real smoke test performed; acceptance criteria reviewed; no unresolved critical progression, crash or save defects; documentation updated; all placeholders and remaining limitations listed. Do not skip manual gameplay because the unit suite is green. Treat failing or unrun checks as open, not passed.

Severity: P0 = crash/data loss/security/complete progression blocker; P1 = major gameplay/quest/visual functionality failure; P2 = noticeable quality issue; P3 = minor polish. Resolve P0/P1 within the scoped phase or explicitly block progression to the next gate. Never hide a defect by deleting its test or weakening its assertion without a documented design reason.

## 11. Development roadmap and phase gates

The full planning hierarchy is in [ROADMAP.md](ROADMAP.md), with architecture and subsystem plans under `docs/`. `docs/TASK_REGISTRY.json` is the machine-readable task authority and `docs/NEXT_TASK.md` names the next task after planning review. The phase structure expands the existing 10 gates below; this table remains the compact project-brain overview. Third-party dependencies are candidates only, not installed or approved until a version/license/export test passes.

| Phase | Deliverable | Gate to advance |
|---|---|---|
| 01 — Design baseline | This file, owner references, story/visual decisions, prioritized backlog | Owner-approved direction; outstanding decisions recorded |
| 02 — Character production | Model sheets, scale guide, initial Shinchan/Shiro/Action Kamen sprites and animation pipeline | Approved assets and in-engine visual check; engineering proxies explicitly marked |
| 03 — Core engine | Godot setup, player movement, camera, collisions, facing, input, basic test harness | Launch and movement/collision tests pass, no jitter or blocked controls |
| 04 — Kolkata neighborhood | Detailed walkable art, occlusion, NPCs, doors/interactions, safe spawn points | Environment review and traversal test pass |
| 05 — Combat/companions | Attack states, enemy AI, dodge, Shiro actions, Action Kamen assist, recovery | Combat and pathfinding regression tests pass; playable encounter |
| 06 — First playable chapter | Prologue, carnival, clues, boss, Masao rescue, save/load, HUD/audio | Complete vertical-slice gate in section 8.2 |
| 07 — Campaign expansion | One verified region and boss/quest group at a time, full story | Each chapter individually playable, tested and integrated before next |
| 08 — Polish and QA | Performance, accessibility, animation/audio, progression, compatibility, regression | Full game end-to-end playtest; no unresolved critical defects |
| 09 — Release readiness | Documented Windows build, install/run instructions, licenses and QA report | Rights clearance where needed, export validated on target device, owner approval |
| 10 — Future 3D edition | Separate modeling, rigs, animation, 3D world and camera/physics | Only after explicit decision; no interference with stable 2D edition |

Phases 02 and 03 can overlap narrowly to validate sprite scale and animation in-engine. Do not let asset work become an excuse to avoid testing, or let prototype rectangles become the production visual style.

## 12. Immediate coding-agent assignment

Current evidence (2026-12-13): a Godot **4.6.3.stable.official.7d41c59c4** engineering project exists. It has a movement/camera/collision lab, typed character import contract and deterministic JSON manifest importer, plus a clearly labeled engineering-only North Kolkata route scene. Latest full verification passes 96 real-engine assertions, 24 manifest-importer checks and two reference-inventory tests. Fresh import/headless startup and rendered 720p/1080p movement/input captures pass. The rendered route smoke sustains simulated keyboard movement through the street and courtyard entrance; human movement-feel review remains open. The owner supplied nine references whose inventory is recorded in `docs/reference-verification.json` and `docs/asset-register.md`. The Kolkata route uses development geometry and test fixtures; it is not approved environmental art, a character baseline or a production chapter. See `docs/progress.md` and `docs/testing.md` for actual evidence and limits.

**Current parallel work:** Track A continues external model-sheet/animation production and owner approval for Shinchan, Shiro and Action Kamen. The supplied references are not runtime sprites, and no character artwork or approval may be fabricated. Track B proceeds through the registry's art-independent engineering tasks: P03-WORLD-ENG-001 is tested; next is P05-PHYS-ENG-001 for push/throw/door/surface foundations, then P04-SHIRO-ENG-001 and P06-COMBAT-ENG-001 as prerequisites allow. Every fixture must remain visibly identified as engineering-only. Paired final art/environment gates are not waived. The engineering route is walkable under sustained synthetic keyboard input, but production movement feel, cultural/environmental art review, physical controller and human playtest remain open.

For the first agent session:

1. Read `brain.md` and inspect repo contents, git status, engine availability, existing assets and tests. Report actual baseline briefly. Do not erase an existing project.
2. Confirm the nine reference files are accessible and create an asset inventory. If missing, flag it and continue independent technical setup; do not regenerate substitute references without authorization.
3. Establish/document exact Godot version and initialize a minimal project if absent. Set up the project structure, InputMap, first test harness, clean ignore rules and run instructions. Create a simple sandbox scene for sprite scale, collision and movement testing only.
4. Start the character model-sheet/animation pipeline with Shinchan, Shiro and Action Kamen. Define frame naming, dimensions, anchors and facing rules. Use actual approved art if available. If the coding agent lacks art-generation capabilities, prepare the asset specifications and import hooks, not fake artwork.
5. Implement or verify the smallest movement/camera/collision loop needed to preview assets. Debug shapes must stay in the test scene or a debug mode, never be claimed as final graphics.
6. Run available tests and a real launch smoke check where the environment permits. Fix in-scope failures and rerun. Save exact commands and results. Identify any manual review still required.
7. Update `docs/progress.md`, `docs/decisions.md`, `docs/known-issues.md` and this file only where design/status has genuinely changed. End with changes, evidence, blockers, next milestone and what needs owner review.

Do not immediately generate all regions, bosses, cutscenes, Android export, full NPC simulation, a world map or the 3D edition. Build in a disciplined sequence. The first priority is a visually faithful character baseline and a robust core loop.

## 13. Agent reporting template

```md
## Milestone report — YYYY-MM-DD
- Phase / objective:
- Starting repository state and engine version:
- Implemented (with paths):
- Assets added/changed and provenance:
- Tests actually run (commands and results):
- Manual gameplay / visual evidence:
- Performance measurements and device (or not measured):
- Defects and blockers (severity):
- Decisions / deviations from brain.md:
- Phase gate: PASS / FAIL / NOT VERIFIED
- Next concrete work item:
- Owner approval needed:
```

Store evidence in project documentation or suitable ignored output paths. Avoid giant generated logs in Git. Do not report a phase as PASS when a mandatory criterion is unverified.

## 14. Rights, factual accuracy and open decisions

This is a fan-game concept using copyrighted Shinchan characters and movie references. The user supplying images does not establish a license to reproduce or redistribute the IP. Keep early development private, retain provenance, use original story and properly licensed/original audio and environment assets, and obtain necessary rights clearance before public distribution or commercialization. If clearance is not available, consider an original-IP adaptation before release; do not unilaterally replace the owner's characters during prototype development. Do not include copyrighted ROMs, ripped game sprites, film audio or unauthorized voice impersonations in the project.

Open decisions to resolve during development:

- Exact Godot minor version, available hardware and target minimum device specification.
- Approved character scale, camera angle, sprite resolution, animation frame count and production method.
- Exact first boss, complete verified film-by-film antagonist roster and individual boss/chapter mapping.
- Final name localization, language support, original music/voice strategy and license arrangements.
- Exact neighborhood layout and later Indian region details; real India map source and boundary review.
- Difficulty balance, full campaign size, Android feasibility and whether/when the separate 3D edition is justified.

These are not blockers for initial project setup. Record decisions in `docs/decisions.md` with reason, date and owner approval if relevant.

## 15. Current status / changelog

| Item | Status |
|---|---|
| Project vision and story outline | Design baseline recorded |
| Original image references | Nine archive members verified by name, decode, dimensions, hashes and visual inspection |
| Correct India map | Not supplied; erroneous prior map explicitly rejected |
| Character art / animation | Import contract and specifications implemented; actual character sprites/turnarounds/animation missing, unapproved |
| Kolkata environment | Connected engineering route with lane, courtyard, shop interior, collision, navigation, depth sorting, gate, crate interaction and entrances; no production art/cultural approval |
| Godot project and code | Godot 4.6.3 pinned; movement/input lab and engineering route tested; Track B route commit is local and not pushed |
| First playable chapter | Not started / not verified |
| Exhaustive movie villain roster | Pending source verification |
| Tests, performance and export | 96 engine assertions, 24 importer checks and 2 reference inventory tests pass (122 regular checks); rendered synthetic route traversal captured; human/controller review incomplete; performance/export unmeasured |
| Rights clearance | Not established |

**v0.1:** Transcribed the accepted game concept into an agent-oriented project brain; added proposed implementation rules, architecture, testing and phase gates. Removed the inaccurate India illustration rather than replacing it with another unverified map. All unimplemented features are explicitly distinguished from completed work.

**v0.2 — 2026-12-12:** Completed the independent technical portion of Section 12: project/InputMap, fixed-step movement and facing, foot collision fixtures, bounded camera, pause/focus handling, animation asset contract/import hook, test harness and project records. Verified engine archive against official SHA-512. Real-window testing exposed physical-only key matching rejecting Windows injected logical keys; changed defaults to logical keys and added raw-event regressions. No character/environment art generated, no creative baseline changed, no phase gate advanced. Missing references and unapproved art remain P1 blockers. Detailed test/fix/retest history and review limits are in project docs.

**v0.3 — 2026-12-12:** Verified all nine supplied WebP reference images by filename, decoder validation, dimensions, RGB format, SHA-256 and visual inspection. Added a high-resolution generated fictional North Kolkata background concept and a labeled preview scene. No character sprites were manufactured from static reference photos or invented through generation; suitable cutout/turnaround animation is not available from the provided images without professional art cleanup. Added Python reference inventory and Godot preview regression checks; full engine/render rerun pending. Phase 02 and Phase 04 gates remain open.

**v0.4 — 2026-12-12:** Preserved all original 75 engine assertions and added four reference/background assertions (79 total), plus two Python inventory tests. Final fresh import, headless run, negative harness probe and rendered Kolkata preview at 1280×720/1920×1080 pass. Corrected viewport scaling and render harness cleanup. Background remains one unapproved concept plate; no character assets are approved or complete. No Indian map was used. Phase 02 remains blocked and Phase 04 remains a preview only.

**v0.5 — 2026-12-12:** Corrected `docs/asset_requirements.md`: atlas pages are deterministically multi-page or individual RGBA PNG frames, with no resize/trim; pixel-to-world sizing now follows visible source pixel height × `world_scale`; character ratios stay provisional until lineup review; acceptance is staged from model sheet through special actions; preview drafts do not imply production approval. Added `scripts/actors/character_manifest_importer.gd`, CLI wrapper, and nine importer checks for standalone frames, atlas regions, ordering/timing, draft gating and malformed ordinals. Importer is technical pipeline only. No artwork generated; no visual gate passed. Existing 79 engine checks and two reference tests remain retained; combined verification recorded in progress/testing docs.

**v0.6 — 2026-12-12:** Added the planning-only production document set required by the owner: roadmap (19 phases), technical architecture, dependency registry/JSON, physics, combat, AI, animation pipeline, world, campaign, audio, performance, QA, quality scorecard, task registry, next task and risk register. Existing verified implementation and open gates are restated without claiming new gameplay. GitHub candidates are labeled with evidence status, version/license limits and fallback; no addons installed. The task registry makes P00-AUDIT-001 the next coding task after planning approval. This planning pass did not modify gameplay systems or art.

**v0.7 — 2026-12-12:** Completed P00-AUDIT-001 and tracked the previously missing `docs/TASK_REGISTRY.json` in local commit `621403e`. P01-PIPE-002 hardens JSON manifest import, deterministic resources/reports, RGBA/hash/path/atlas checks and output collision handling; 24 importer checks pass, including portable byte-identical reports across output directories. P02-INPUT-002 adds native D-pad, left-stick and joypad button defaults without changing action names; full suite now passes 86 engine checks, 24 importer checks and two reference tests. Rendered keyboard/synthetic-gamepad movement and preview capture pass. Audited G.U.I.D.E v0.14.0 at full SHA, but did not integrate it because clean Godot 4.6.3 editor compatibility is unverified. Physical gamepad/manual movement remain open. No artwork, owner approval, visual gate, playable chapter or campaign work is claimed. P01-ART-001 external artwork delivery remains blocked.

**v0.8 — 2026-12-13:** Pushed the two existing verified commits by fast-forward, preserved the 112 prior combined checks, and split Track A artwork/review from Track B art-independent engineering prerequisites. P03-WORLD-ENG-001 now provides an explicitly engineering-only connected lane/courtyard/shop route with native collision/navigation, switch gate, prop fixture, camera/depth layers and enter/exit interaction. The full suite passes 96 engine checks (10 added route checks), 24 importer checks and two reference tests; visible rendered smoke traverses the route and captures start/traversal/shop states. Upstream compatibility findings and pins are recorded in `docs/DEPENDENCY_REGISTRY.md` and `docs/dependencies.json`. No artwork, visual approval, production environment gate, human movement-feel gate or complete playable chapter is claimed. Next Track B task is P05-PHYS-ENG-001; Track A art remains independently blocked.

**v0.9 — 2026-12-13:** Completed and committed Track B milestone `1e2f5a07947e8006dca8aa5952b36ec57c60da66` (`feat: add traversable Kolkata engineering route`). Before implementation, verified the worktree and pushed the two already-verified commits to `origin/main` with a normal fast-forward; no force push was used. The new route commit remains local: `origin/main` is still `cf1f67efb79ed074746b0ac20a6bcf9b239de723`. The route is now the project main scene and presents a connected North Kolkata-inspired engineering test route: street lane, courtyard, shop interior, native collision and navigation, y-depth ordering/foreground occlusion, camera bounds, switch-controlled collision gate, interactive movable crate, and shop entrance/exit. All structures and the player marker are development geometry, visibly labeled as such; this is not approved environmental artwork, a real map, or a production character scene.

The implementation audit used the assigned official Godot demo repository at pinned 4.7 commit `6ad6167e0577fe3622c18546138f456b107ce93c`, inspecting `2d/kinematic_character/README.md`, `player/player.gd`, and `2d/navigation_mesh_chunks/README.md` plus `navmesh_chunks_demo_2d.gd`. No matching 4.6 sample release/tag was found; the 4.7 code was not copied into the Godot 4.6.3 project. Better Terrain was deferred because no release/pin or verified 4.6.3 editor integration and no authored tile set are available. LimboAI v1.6.0 is pinned to `91b22a187f7cd701e25eedd6dcff34179795e687` and steering-behaviors-godot-4 to `776964bfdbb57e58f468077b0dcf44f57c66cb32` as references only; addon/source integration remains conditional on required binary/license/API and compatibility review. Game Feel Lab states Godot 4.7+ and is concepts-only. Phantom Camera v0.11.0.4 is pinned to `d20277eb0f9f7f0068e7aed7d7fe777ab72a0f07`, but compatibility is unverified and native Camera2D remains in use. Details and limits are maintained in the dependency registries.

Final `tools/check.ps1 -ProbeFailure` passed with **96 engine checks / 0 failures**, **24 importer checks / 0 failures**, and **2 reference inventory tests**; the preceding 112 combined checks remain preserved, with ten route checks added. Fresh editor import, headless launch, and the expected negative-probe behavior passed. A visible Godot render-smoke run used scripted sustained keyboard input to traverse the gate/street/courtyard/shop and wrote ignored captures `evidence/route-prototype-start.png`, `evidence/route-prototype-traversal.png`, and `evidence/route-prototype-shop.png`; this is not a human playtest or owner visual approval. Fixes made after observing failures included installing input bindings at route startup, retrying navigation queries after server synchronization, moving the test crate out of the main lane, and resetting test-actor motion before gate-close assertions. Full results and evidence limitations are in `docs/testing.md` and `docs/progress.md`.

Next engineering task is P05-PHYS-ENG-001: deepen native push/throw/door/surface interactions. Track A external character production and owner review proceeds separately. P04 companion AI and P06 combat engineering may use labeled fixtures only; no art, cultural, final environmental, character, human-feel, hardware-gamepad or production visual gate has passed. The first polished playable chapter and campaign production remain unstarted.

**End of initial project brain.** Maintain this as the persistent source of design context; use linked project docs for detailed evolving implementation evidence.

### P05 implementation increment — 2026-12-13

The route now uses native rigid props for pushing, carrying and throwing, with visual height separate from ground collision, CCD, impact/break events, sleeping and mud/water movement modifiers. Gate closure rejects overlapping actors/props and paused interactions are suppressed. Focused rendered test `tests/physics_props_test.gd -- --render` passed 21 checks including four PNG writes. No production artwork or acceptance changed. P05-PHYS-ENG-001 remains in_progress with reusable door/surface/priority extraction, collision-matrix/stress/timing/transition tests, performance and human review outstanding; see docs/NEXT_TASK.md. Startup push reported Everything up-to-date: route commit 1e2f5a0 is already on origin/main, superseding the earlier local-only status above.

### P05 engineering stress gate — 2026-12-13
P05-PHYS-ENG-001 is tested for the engineering scope: 96 stress checks headless / 98 rendered, all original 122 checks and 21 focused rendered checks preserved. Added bounded impulses, safe pickup/throw launch, orphaned-carrier recovery, reusable interaction/gate/surface rules, stable scene transitions and redraw fixes. Sixteen reloads returned to the same node count; 30/60/120 prop travel matched. Fixed-limit rendered profiling meets provisional timing thresholds on Intel Core Ultra 5 225H / Intel Graphics at 720p and 1080p; see docs/testing.md for conditions and limitations. Human gameplay, production art, long-duration performance and final P05-PHYS-001 remain open. Next: P04-SHIRO-ENG-001. Antigravity art-production branch remains untouched.

## P04 companion engineering � 2026-12-13

After physics commit 4501c82, the engineering route gained a labeled companion with Q wait/return, separation, local collision avoidance, visible scent counts and bounded navigation requests. NavigationAgent2D follows a mesh baked from walls and refreshed on gate changes. The original single polygon assertion now checks a connected closed-gate detour against physical walls because baking produces multiple convex cells. A failed recovery case exposed sideways oscillation. Progress toward the leader now drives a timed lateral detour and retry. Rendered companion checks passed 24/24 including shop entry, unreachable target, reversal and gate reopening. Evidence is in evidence/dog-final.log and evidence/p04-companion-route.png. Human playtesting, controller feel, visual approval and final integration remain open. P06 combat engineering is next.

## Shared importer performance correction — 2026-12-13

Replaced per-frame inline pixel serialization with immutable SHA-named external binary texture resources, compressed losslessly and cached. Atlas regions share textures. Original 24 checks plus three external-reference/sharing/byte-determinism checks pass. Representative 160-frame SpriteFrames is 41,762 bytes, with 663 ms measured load and 854 ms in a separate Windows PCK process. Texture allocation remains about 480 MiB and needs art-side budgeting. Full measurements and Windows packaging limits are in docs/testing.md. Read art-production data without merging or modifying that branch. Normal push of 4501c82 and 264bb0f completed under explicit authorization.

## P06 combat engineering � 2026-12-13

Implemented a data-driven native combat encounter in the labeled Kolkata shop fixture: attack wind-up/active/recovery, faction-filtered hit/hurt queries, one hit per activation, health/damage, dodge invulnerability, bounded collision-resolved knockback, local hitstop, hitstun, cooldowns, companion bark interruption and defeat/reset. Invalid incoming attack data fails closed. J activates the opponent, L dodges, K assists, E resets after defeat. No final character artwork was generated or integrated.

Verification: full `tools/check.ps1 -ProbeFailure` passed (96 engine, 27 importer, 17 physics props, 96 physics stress, 23 companion, 22 combat, two reference checks; expected negative probe exits 1). The first sandboxed wrapper run failed saving global editor settings; rerun with normal settings access passed. Rendered combat passed 24/24, companion 24/24, focused physics 21/21. A concurrent fixed-fps physics capture stalled and was stopped; standalone real-time `--disable-vsync --max-fps 60` retest passed. The hitstop test was corrected to inspect the impact event instead of sampling after its short window elapsed.

Evidence (local ignored directory): `evidence/final-combat-checks.log`, `combat-render.log`, `combat-companion-render.log`, `combat-physics-render-retest.log`, `combat-anticipation.png`, `combat-recovered.png`, and `combat.avi` (300 frames, five seconds, 1280�720). Recording encoding time is not a gameplay performance measurement. Screenshots were visually inspected; this is synthetic engineering validation, not human playtesting. Attack data uses 60 Hz physics ticks; alternative physics rates are not supported by this timing contract. Production attack animations, Action Kamen assist, bosses, full audiovisual feedback, checkpoint integration and final quality acceptance remain open. P06-COMBAT-ENG-001 is tested; P06-COMBAT-001 is still blocked. Art-production remains unmerged and untouched.
