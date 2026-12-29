extends SceneTree
var failures := 0
func check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: " + label)
	else:
		failures += 1
		printerr("FAIL: " + label)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var packed = load("res://main.tscn")
	if packed == null:
		check(false, "main scene loads")
		quit(1)
		return
	var arena = packed.instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	var dt := 1.0 / 60.0
	check(arena.player == Vector2(80, 410), "initial spawn")
	Input.action_press("ui_right")
	for i in range(12):
		arena._physics_process(dt)
		await process_frame
	Input.action_release("ui_right")
	check(arena.player.x > 80, "right input moves character")
	Input.action_press("ui_up")
	arena._physics_process(dt)
	await process_frame
	Input.action_release("ui_up")
	check(arena.player.y < 410, "jump leaves ground")
	for i in range(120):
		arena._physics_process(dt)
		await process_frame
	check(is_equal_approx(arena.player.y, 410), "gravity returns player to ground")
	arena.player = Vector2(440, 410)
	arena._physics_process(dt)
	await process_frame
	check(arena.rules.health == 2, "spike overlap causes damage")
	arena._physics_process(dt)
	await process_frame
	check(arena.rules.health == 2, "continuous contact does not repeat damage")
	arena.player = Vector2(80, 410)
	arena._physics_process(dt)
	await process_frame
	arena.rules.dash()
	var before: float = arena.player.x
	arena._physics_process(dt)
	await process_frame
	check(arena.player.x > before + 8.0, "active dash changes displacement")
	arena.player = Vector2(440, 410)
	arena._physics_process(dt)
	await process_frame
	check(arena.rules.health == 2, "dash prevents actual spike damage")
	for i in range(15):
		arena.player = Vector2(440, 410)
		arena._physics_process(dt)
		await process_frame
	check(arena.rules.health == 1, "damage resumes after dash expires")
	arena.player = Vector2(80, 410)
	arena._physics_process(dt)
	await process_frame
	arena.player = Vector2(440, 410)
	arena._physics_process(dt)
	await process_frame
	check(arena.rules.health == 3 and arena.player == Vector2(80, 410), "death resets character")
	await create_timer(0.6).timeout
	arena.free()
	await process_frame
	print("SCENE_SUITE_COMPLETE")
	quit(1 if failures else 0)
