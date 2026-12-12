# Technical architecture plan

Status: proposed target architecture, not implemented. Preserve existing tested paths (`scripts/core`, `scripts/actors`, `scenes/actors`, `tests`) and add incrementally. Godot 4.6.3, GDScript, native 2D physics remain baseline.

## Boundaries

| Domain | Owner / source of truth | Inputs and outputs |
|---|---|---|
| Core/session | `GameSession` (planned) owns chapter/session lifecycle and typed event routing; no gameplay decisions | Scene transitions, pause, session events |
| Input | Existing `InputBindings` remains adapter and action-name owner; optional GUIDE behind adapter after parity test | Device input → intent/actions |
| Actor | PlayerController owns movement intent/velocity/facing; `CharacterVisual` owns presentation only; collider/hurtbox separate children | Intent → velocity; presentation signal → animation |
| World/physics | Level scene owns static collision/nav, interaction registry; native physics server owns queries/resolution | CharacterBody/RigidBody/Area contacts → gameplay events |
| Combat | Combat components own attack phase, damage and knockback; definitions are Resources | Animation markers / action request → hit queries → combat events |
| AI | AI brain owns decisions; NavigationAgent2D owns path request; steering owns local velocity shaping; body owns collision movement | Perception/events → target → velocity intent |
| Narrative | NarrativeState owns flags; dialogue integration may request typed commands but cannot directly save or mutate combat | Dialogue cues/choices → validated commands/events |
| Quests | Quest adapter owns objective lifecycle; CampaignState owns authoritative unlock rules | Typed gameplay events → objective progress |
| Persistence | SaveService owns versioned serialization and atomic writes; domain objects expose stable-ID data only | Snapshot data ↔ validated domain restore |
| Presentation | World presentation owns lighting/weather; CameraDirector owns cinematic camera request; feedback owns temporary shake/hitstop | World state/events → visual/audio channels |
| Audio | AudioService owns bus/routing; ambient emitters use native positional players; optional sound addon is an adapter | Gameplay/audio cues → buses/players |
| UI | Screens consume read-only view models and dispatch user commands | commands → domain; events → display |
| Tests/tools | Existing SceneTree suite stays authoritative; GUT may supplement, never replace | pure tests, scene tests, rendered/manual evidence |

## Scene and data flow

```mermaid
flowchart LR
 Input[InputMap / optional GUIDE] --> PC[PlayerController]
 PC --> Body[CharacterBody2D + foot collider]
 PC -- presentation_changed --> Visual[CharacterVisual / SpriteFrames]
 Body --> World[World physics + navigation]
 World --> Events[Typed gameplay events]
 Events --> Combat[Combat components]
 Events --> AI[AI decisions]
 Events --> Quest[Quest adapter]
 Events --> Narrative[Narrative state]
 Quest --> Save[SaveService]
 Narrative --> Save
 World --> Render[Lighting / weather / layers]
 Events --> Audio[AudioService]
 Events --> Camera[CameraDirector / feedback]
 Quest --> UI[HUD / journal]
```

Root scene should own `WorldRoot`, `Actors`, `Interactables`, `Effects`, `CameraRig`, `UI` and `SessionServices`. Player scene hierarchy proposal: `CharacterBody2D(Player)` → `CollisionShape2D(FootCollider)`, `AnimatedSprite2D(Visual)`, `Area2D(Hurtbox)`, `Area2D(InteractionProbe)`, `Camera2D` (current actor has camera and collider; actual art remains absent). Hitboxes are spawned/activated by attack data, never used as locomotion collision.

## Collision layers

Keep current bits 1–9 stable: World=1, Player=2, Companion=4, Enemy=8, PlayerAttack=16, EnemyAttack=32, Interactable=64, Trigger=128, Props=256. Proposed masks: actor body queries World|Props; attacks query opposing Hurtbox layers (add explicit player/enemy hurtbox layers when implemented rather than conflating bodies); interaction probes query Interactable; triggers query relevant actor layers. Before adding layers, write a matrix and assert it in tests. Area damage is filtered by faction/team ID too; bitmasks alone are not authorization.

## Typed data and communication

Use Resources for immutable definitions (`AttackDefinition`, `CharacterArt`, `QuestDefinition`, `ItemDefinition`, `EncounterDefinition`, `ChapterDefinition`). Runtime state lives in domain objects with stable IDs. Use direct typed methods for synchronous commands and signals for completed facts. Signals do not own state. Avoid NodePath as save identity. Validate resource IDs on load and return structured errors; fail safe to checkpoint/title screen, never partially apply invalid saves.

## Update ownership

Physics and collision-affecting player/companion/enemy movement run at fixed physics tick. Animation playback and cosmetic effects update visually; gameplay attack windows are driven by explicit tick/frame event data, not render delta. AI decisions may tick at bounded cadence; navigation updates only on target/path invalidation or deliberate cadence. UI and dialogue run on unpaused process mode as needed; gameplay audio pauses while UI remains active per pause policy.

## Folder growth plan

```text
scripts/{core,actors,world,interaction,combat,ai,companion,narrative,dialogue,quests,save,audio,presentation,ui,debug}
scenes/{actors,world,interactables,enemies,bosses,ui,chapters,tests}
resources/{characters,attacks,quests,items,chapters,encounters,audio}
assets/{characters,environment,props,vfx,audio,ui}
tests/{unit,integration,rendered,fixtures}
```

Do not create empty structures before a feature. Optional addons are accessed only through small project adapters. No addon is a source of campaign state, IDs or save format.
