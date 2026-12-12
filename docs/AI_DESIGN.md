# AI, companion, navigation and crowd plan

## Ownership split

LimboAI is a candidate for high-level behavior trees/HSM only. Native NavigationServer2D/NavigationAgent2D owns path calculation; project steering code owns local desired velocity/avoidance; CharacterBody2D owns collision response. Signals/typed events communicate perceptions and commands. Do not use an addon to define campaign truth. Runtime addon selection remains conditional on a Godot 4.6.3 Windows test/export.

## Shiro behavior

Decision modes: follow, wait, return, sniff, investigate, dig, fetch, distract, warn, rest and recovery. Data flow: command or world event → behavior selector → navigation target → steering intent (arrive/separation/avoidance) → CharacterBody2D → animation. Keep an authored comfortable-distance band and avoid standing on Shinchan's movement line. Navigation requests are throttled and invalidated on topology/target changes. If path unavailable, retry alternate nearby valid points; if persistently unreachable, recover offscreen to a safe reachable point with a visible/voice cue rather than routine teleport.

Acceptance: narrow alley, moving obstacle, tight turn, player reversing, wait/return, nav rebuild, target unreachable and area transition; no softlock, unbounded path queries or blocking. Scent clue must be discoverable without hidden telepathy and use a clear authored cue. Each special action has a cooldown, response and interruption policy.

## Enemy cognition

Perception uses distance, line of sight, optional noisy sound radius, last-known location and alert/search timer. States: idle/patrol → investigate → pursue → telegraph/attack → recover/reposition → search/retreat/defeat. The player can break LOS; enemies never query omniscient player position except explicit scripted boss moments. Boss HSM owns phase/cooldown and composes reusable tasks; authored attack tells and navigation/arena bounds are data. LimboAI compatibility/license/build must be rechecked before choosing GDExtension vs native local state machine.

## Civilians and traffic

Start with lightweight per-NPC state machines: schedule, work, conversation, startled, flee/shelter. Simulation tiers: on-screen full update, nearby reduced cadence, distant static schedule/route. Vehicles use authored lane/path movement and safe collision zones, not unconstrained crowds. Avoidance must not displace quest NPCs or obstruct all routes. No crowd/traffic feature is required before the first slice quality is established.

## Tests and performance

Test patrol repeatability, sight/LOS, sound alert boundaries, investigate timeout, pursuit loss, cooldown/telegraph, boss phase reset, Shiro navigation reachability/recovery, deterministic command priority, pause and save restoration. Benchmark agent counts and nav query cadence only after a representative scene exists; establish measurements before budgets.
