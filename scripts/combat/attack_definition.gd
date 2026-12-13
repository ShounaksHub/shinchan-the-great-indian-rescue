extends Resource
@export var attack_id: StringName = &"slapstick_push"
@export_range(1, 120) var startup_ticks := 12
@export_range(1, 120) var active_ticks := 5
@export_range(1, 120) var recovery_ticks := 18
@export_range(1, 240) var cooldown_ticks := 40
@export_range(0, 100) var damage := 1
@export_range(0, 600) var knockback := 240.0
@export_range(0, 120) var hitstun_ticks := 20
@export_range(0, 12) var hitstop_ticks := 4
@export var reach := 64.0
@export var radius := 32.0

func valid() -> bool:
	return startup_ticks > 0 and active_ticks > 0 and recovery_ticks > 0 and cooldown_ticks > 0 and damage >= 0 and knockback >= 0 and knockback <= 600 and hitstun_ticks >= 0 and hitstop_ticks >= 0 and hitstop_ticks <= 12 and is_finite(reach) and reach > 0 and is_finite(radius) and radius > 0
