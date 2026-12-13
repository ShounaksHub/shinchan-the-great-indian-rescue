# Combat design plan

Combat is readable, comic, non-graphic and age-appropriate. A native engineering encounter is implemented; production animation and human acceptance remain open. Native nodes and project-owned gameplay rules remain authoritative; Game Feel Lab is a learning/reference project, not a dependency to import wholesale.

## Runtime ownership

- `CombatController`: accepts action request, checks control/state/cooldown and selects immutable `AttackDefinition`.
- `AttackDefinition`: ID, startup/active/recovery ticks, facing/shape/offset, damage/stagger/knockback caps, interruptibility, cooldown and VFX/SFX cues.
- `HitboxComponent`/`HurtboxComponent`: Area2D query and faction filtering. Hit-once-per-target per activation; clear on exit/cancel.
- `HealthComponent`/`DamageReceiver`: state and typed `damage_received` event; avoid coupling to UI or quest plugins.
- `KnockbackController`: bounded movement request consumed by actor controller; collision still resolves through CharacterBody2D.
- `CombatFeedbackService`: short bounded hitstop, trauma-based camera offset, optional impact flash, particles and audio. Camera follow remains separate owner. Provide reduced motion/flashing settings.

```mermaid
sequenceDiagram
 Player->>CombatController: request attack
 CombatController->>AttackDefinition: validate state and cooldown
 CombatController->>Animation: play authored attack
 Animation-->>CombatController: active window event
 CombatController->>Hitbox: enable for declared ticks
 Hitbox->>DamageReceiver: target + definition payload
 DamageReceiver-->>Events: typed damage event once
 Events->>Feedback: hitstop / sound / effect
 CombatController->>Player: recovery then return to locomotion
```

## Combat loop and cast

Every attack has anticipation, active and recovery. Animation events map to physics tick windows; tests assert first active tick, duration, cancellation and no duplicate hits. Shinchan slapstick, toy/projectile or dance-distraction actions remain proposals until approved art/gameplay review. Shiro uses bark/distraction, scent/command support or a paw feint; no humanoid melee. Action Kamen is a limited beam/shield/arrival assist with cooldown/resource rule and an obvious telegraph.

Enemy attacks telegraph shape, direction and timing. Dodge offers a short authored evasion/invulnerability interval, bounded cooldown and no arbitrary wall passing. Damage causes short non-graphic recoil and control recovery. Bosses use a small number of mechanically distinct phases with counter windows; do not inflate difficulty via health alone. Difficulty assist adjusts windows/health/recovery and never hides story.

## Tests and acceptance

Unit: phase clock, cooldown, cancel, hit-once, faction filter, invulnerability, knockback cap, pause. Integration: attack animation â†” active collision, wall-blocked knockback, Shiro/Action Kamen support, boss vulnerability, save/checkpoint reset. Manual: repeated attack/dodge at full and reduced effects, clear tells, visual clutter, low-frequency flashing, controller/keyboard, 60 FPS capture. Require recorded rendered encounter and defect retest. No current combat quality claim.

## Engineering implementation — 2026-12-13

`AttackDefinition` resources provide startup/active/recovery, cooldown, damage, hitstop/hitstun and bounded knockback. `CombatController` currently owns hurtbox metadata, shape queries, health and local feedback clocks together; signals isolate UI and future presentation. This small native adapter is the engineering implementation of the responsibilities above, not a wholesale upstream integration. Physics runs at the pinned 60 Hz; rendering frequency does not drive attack clocks. Hitstop pauses the two actors locally without changing Engine.time_scale. World geometry blocks attack rays and native CharacterBody2D resolves dodge/knockback collision. One hit per target per activation, faction filtering and invalid incoming attack rejection are tested.

The shop test opponent has a 36-tick wind-up and remains dormant until J. J attacks, L dodges, K triggers Shiro's non-damaging nearby bark interruption, E resets defeated combatants. All actors/effects are explicitly engineering geometry. Camera trauma, impact art/audio, animation event mapping, Action Kamen assists, boss behavior, accessibility settings and production checkpoint integration remain future gated work. No production combat quality or human playtest approval is claimed.
