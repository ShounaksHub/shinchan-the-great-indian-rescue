# Physics and movement design

**Authority:** native Godot 4.6.3 2D physics. This plan preserves `PlayerController` and its measured regression checks. No physics feature is implemented by this document.

## Collision contract

Existing player body is a floating `CharacterBody2D` with 16-unit circular foot collider at actor origin; visual art anchors independently. Keep movement collision distinct from hurtbox, hitbox, interaction query and visual footprint. Collision bits 1–9 are documented in `TECHNICAL_ARCHITECTURE.md`; add body/hurtbox categories only with an explicit matrix test. All layer/mask changes require wall, narrow-path, corner and interaction regressions.

| Case | Approximation/body | Acceptance and failure cases |
|---|---|---|
| Walk/run/stop/reversal | CharacterBody2D, normalized intent, fixed physics tick, current acceleration model; tune after approved sprite scale | No diagonal bonus; stable at 30/60/120 rendering; manual held-key traversal; no wall sliding animation |
| Knockback | Bounded velocity impulse owned by KnockbackController, decays with gameplay curve; body remains CharacterBody2D | Does not push through walls; interruption/recovery tested; pause clears/holds as specified |
| Jump | Keep ground-plane body/collider; visual y-offset and shadow scale only, driven by authored curve | Interactions remain at ground position; no platform gravity; shadow and landing align |
| Pushables | RigidBody2D for a small authored set; sleep at rest; capped mass/impulse and activation range | Push from multiple directions; cannot wedge/block mandatory route; stable stack not required |
| Throwable items | RigidBody2D or deterministic kinematic arc for gameplay-critical aim; cap speed/range; return/reset policy | Consistent collision, no tunneling at selected speed, deterministic save behavior |
| Doors/gates | StaticBody2D collision toggled by authored state; Area2D interaction trigger | No opening while actor overlaps in invalid way; save/quest state restores |
| Breakables/falling debris | scripted state + particles; use rigid bodies only for a few visible pieces | route/nav updates; sleep/cleanup; no physics pile growth |
| Slippery/mud/water | surface metadata modifies acceleration/deceleration, not global engine friction for CharacterBody | same input safety; surface feedback and exit transition tested; avoid control loss |
| Vehicles/crowds | authored paths/kinematic agents initially; not general-purpose rigid simulation | cannot trap player; offscreen simulation throttled |
| Ropes | only if meaningful (Shiro leash/puzzle). Prefer authored motion; optional 2D Verlet implementation evaluated separately | bounded constraint error, stable endpoints, cut/reset/save behavior; 3D .NET rope repo is unsuitable for current GDScript 2D target without port |
| Slopes | top-down art/collision transitions with authored speed/occlusion tags; no platform floor normal | movement remains eight-way and non-grid |

For every future interaction record intended feel, node/body, layer/mask, masses/drag where applicable, impulse cap, activation trigger, animation/audio cue, CPU/body budget, failure recovery, automated test and manual acceptance.

## Rapier decision

Do not adopt now. Current official setup docs require Godot 4.7+; the project is 4.6.3. It replaces the physics server and adds native binaries/export matrices. If a measured native physics blocker appears after Phase 05, create an isolated benchmark scene and evaluate a tagged 4.6-compatible release (not inferred from current main), Windows exports and each target OS before any decision. Preserve native controller acceptance as control case; reject if behavior regressions or no material measured benefit.
