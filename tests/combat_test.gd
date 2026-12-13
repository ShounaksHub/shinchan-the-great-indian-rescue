extends SceneTree
const Route := preload("res://scenes/world/kolkata_engineering_route.tscn")
var checks := 0
var failures := 0
var impact_frozen := false
func _initialize() -> void:
	create_timer(45, true).timeout.connect(func(): quit(2))
	call_deferred("run")
func check(ok: bool, label: String) -> void:
	checks += 1
	print("PASS: " if ok else "FAIL: ", label)
	if not ok: failures += 1
func ticks(n: int) -> void:
	for i in n: await physics_frame
func run() -> void:
	var route = Route.instantiate()
	root.add_child(route)
	route.player.input_enabled = false
	route.player.position = Vector2(2000, 1190)
	route.opponent.position = Vector2(2064, 1190)
	var a = route.player.combat
	var b = route.opponent.combat
	a.impact.connect(func(_target): impact_frozen = a.freeze_ticks > 0 and b.freeze_ticks > 0)
	await ticks(5)
	check(a.request_attack(Vector2.RIGHT), "attack starts")
	check(not a.request_attack(Vector2.RIGHT), "overlapping attack rejected")
	await ticks(10)
	check(b.health == 5 and a.phase == &"anticipation", "startup telegraphs without damage")
	if "--render" in OS.get_cmdline_user_args():
		RenderingServer.force_draw()
		check(root.get_texture().get_image().save_png("res://evidence/combat-anticipation.png") == OK, "capture telegraph")
	await ticks(5)
	check(b.health == 4, "active hit deals damage")
	check(impact_frozen, "impact freezes both combatants")
	var before: Vector2 = route.opponent.position
	await ticks(45)
	check(b.health == 4, "one hit per attack")
	check(route.opponent.position.x > before.x, "knockback moves through native collision")
	check(a.phase == &"idle" and a.cooldown == 0, "recovery returns to idle")
	check(a.request_dodge(Vector2.RIGHT), "dodge starts")
	check(not a.receive_hit(b.definition, Vector2.LEFT), "dodge invulnerability")
	check(not a.request_dodge(Vector2.RIGHT), "dodge cooldown")
	await ticks(20)
	check(a.receive_hit(b.definition, Vector2.LEFT), "damage accepted after invulnerability")
	check(a.stun_ticks > 0 and not a.request_attack(Vector2.RIGHT), "hitstun blocks attack")
	paused = true
	var frozen: int = a.freeze_ticks
	await create_timer(0.1, true).timeout
	check(a.freeze_ticks == frozen and not a.request_dodge(Vector2.RIGHT), "pause preserves combat clocks")
	paused = false
	await ticks(60)
	a.reset_combat()
	b.reset_combat()
	route.companion.position = route.opponent.position + Vector2(40, 0)
	check(a.companion_assist(route.companion) == 1 and b.stun_ticks == 45, "companion bark interrupts opponent")
	check(a.companion_assist(route.companion) == 0 and b.health == 5, "assist cooldown and non-damaging distraction")
	a.reset_combat()
	b.reset_combat()
	route.player.position = Vector2(1340, 680)
	route.opponent.position = Vector2(1385, 680)
	await ticks(5)
	a.request_attack(Vector2.RIGHT)
	await ticks(50)
	check(b.health == 5, "world gate blocks attack through wall")
	route.player.position = Vector2(2000, 1190)
	route.opponent.position = Vector2(2064, 1190)
	b.team = 0
	a.request_attack(Vector2.RIGHT)
	await ticks(50)
	check(b.health == 5, "friendly faction filtered")
	b.team = 1
	var fatal = b.definition.duplicate()
	fatal.damage = 100
	a.receive_hit(fatal, Vector2.ZERO)
	check(a.health == 0 and not a.request_attack(Vector2.RIGHT), "defeat clamps health and stops attacks")
	route.interact()
	check(a.health == 5 and b.health == 5 and not a.owns_movement(), "interaction restores encounter after defeat")

	var invalid = b.definition.duplicate()
	invalid.radius = -1
	check(not a.receive_hit(invalid, Vector2.RIGHT) and a.health == 5, "invalid damage payload rejected")
	route.player.position = Vector2(1340, 680)
	a.request_dodge(Vector2.RIGHT)
	await ticks(25)
	check(route.player.position.x < 1360, "dodge cannot tunnel through closed gate")
	a.reset_combat()
	route.player.position = Vector2(2000, 1190)
	await ticks(5)
	if "--render" in OS.get_cmdline_user_args():
		RenderingServer.force_draw()
		check(root.get_texture().get_image().save_png("res://evidence/combat-recovered.png") == OK, "capture restored encounter")
	route.queue_free()
	await process_frame
	print("COMBAT: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
